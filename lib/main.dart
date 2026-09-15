import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:home_widget/home_widget.dart';
import 'package:intl/intl.dart';
import 'package:quick_actions/quick_actions.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'l10n/app_localizations.dart';
import 'core/routing/app_router.dart';
import 'models/app_settings.dart';
import 'models/task.dart';
import 'firebase_options.dart';
import 'providers/app_providers.dart';
import 'services/notification_service.dart';
import 'services/widget_actions.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Poppins is bundled as an asset now rather than fetched by `google_fonts`,
  // which used to register this for us. The SIL Open Font License requires
  // the licence travel with the font, so it goes in the app's own licence
  // page (Settings -> About -> Licenses). The callback is lazy: the file is
  // only read if someone opens that page.
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
      const ['Poppins'],
      await rootBundle.loadString('assets/fonts/OFL.txt'),
    );
  });

  // Only Firebase has to be ready before the first frame — the router's auth
  // redirect depends on it. Everything else used to be awaited here too,
  // costing ~250-900 ms of blank screen for work nothing on screen needs.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Explicit offline persistence with an unlimited local cache — tasks stay
  // viewable and editable with no connection, and sync on reconnect.
  FirebaseFirestore.instance.settings = Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  // Route both Flutter framework errors and uncaught async errors to
  // Crashlytics. Google Play judges the app on crash and ANR rates and will
  // quietly derank it for exceeding them — without this we would only find
  // out from the Play Console, well after the damage.
  if (!kDebugMode) {
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  final container = ProviderContainer();

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const VocaApp(),
    ),
  );

  WidgetsBinding.instance.addPostFrameCallback((_) {
    unawaited(_startBackgroundServices(container));
  });
}

/// Notifications, deep links, shortcuts and home-widget sync.
///
/// All deferred until after the first frame: none of it affects what the user
/// sees on launch, and together it was the bulk of the pre-`runApp` cost.
Future<void> _startBackgroundServices(ProviderContainer container) async {
  final notif = container.read(notificationServiceProvider);
  await notif.init();

  notif.onSelectRoute = (route) => container.read(routerProvider).go(route);

  _wireMorningBriefing(container, notif);
  {
    final l = lookupL(Locale(_widgetLocale(container)));
    unawaited(notif.scheduleWeeklyReview(
      title: l.notifWeeklyReview,
      body: l.notifWeeklyReviewBody,
    ));
  }

  // Cold start: a notification tap or a home-widget tap can each ask for a
  // specific route. A widget launch wins because it is the more explicit
  // intent — the user tapped a specific control, not a reminder.
  final startRoute = await notif.initialRoute();
  final widgetLaunch = await HomeWidget.initiallyLaunchedFromHomeWidget();
  final initialRoute =
      widgetLaunch?.path != null ? '/voice?autostart=true' : startRoute;
  if (initialRoute != null) {
    container.read(routerProvider).go(initialRoute);
  }

  const quickActions = QuickActions();
  quickActions.initialize((shortcutType) {
    if (shortcutType == 'action_record') {
      container.read(routerProvider).go('/voice?autostart=true');
    }
  });
  unawaited(quickActions.setShortcutItems(const <ShortcutItem>[
    ShortcutItem(
      type: 'action_record',
      localizedTitle: 'Record Voice Note',
      icon: 'ic_launcher',
    ),
  ]));

  // Lets the widget's checkboxes run in a headless isolate. Registered once
  // per launch; the handle it stores is what the receiver looks up later, so
  // it must survive an app that is no longer running.
  unawaited(HomeWidget.registerInteractivityCallback(widgetBackgroundCallback));

  HomeWidget.widgetClicked.listen((uri) {
    if (uri?.host != 'route' || uri!.pathSegments.isEmpty) return;
    final segment = uri.pathSegments.first;
    if (segment == 'voice') {
      container.read(routerProvider).go('/voice?autostart=true');
    } else if (segment == 'task' && uri.pathSegments.length > 1) {
      container.read(routerProvider).go('/task/${uri.pathSegments[1]}');
    }
  });

  _wireHomeWidgetSync(container);
}

/// Keeps the daily briefing in step with the user's saved preferences.
///
/// This used to read `settingsProvider` and `todayTasksProvider` synchronously
/// during `main()` — before auth had emitted, so it *always* saw
/// `const AppSettings()` defaults and a task count of zero. The visible
/// consequence: anyone who turned the morning briefing off had it silently
/// re-enabled on every cold start. Listening to the user document instead
/// means we act on real settings, once they exist.
void _wireMorningBriefing(
  ProviderContainer container,
  NotificationService notif,
) {
  Future<void> apply(AppSettings settings) async {
    if (!settings.morningBriefingEnabled) {
      await notif.cancelMorningBriefing();
      return;
    }
    final parts = settings.morningBriefingTime.split(':');
    final count = container.read(todayTasksProvider).length;
    // Localised, and it opens the recorder rather than a screen with a button
    // on it — which is the entire premise of the app.
    final l = lookupL(Locale(_widgetLocale(container)));
    await notif.scheduleMorningBriefing(
      hour: int.tryParse(parts[0]) ?? 7,
      minute: int.tryParse(parts.length > 1 ? parts[1] : '30') ?? 30,
      title: l.notifGoodMorning,
      body: count > 0 ? l.briefingBodyWithTasks(count) : l.briefingBody,
      startRecording: settings.autoStartRecording,
    );
  }

  AppSettings? last;
  container.listen<AsyncValue<Map<String, dynamic>?>>(
    userDocProvider,
    (_, next) {
      if (!next.hasValue) return;
      final settings = container.read(settingsProvider);
      if (last != null &&
          last!.morningBriefingEnabled == settings.morningBriefingEnabled &&
          last!.morningBriefingTime == settings.morningBriefingTime) {
        return;
      }
      last = settings;
      unawaited(apply(settings));
    },
    fireImmediately: true,
  );
}

/// Mirrors the task list into the Android home-screen widget.
///
/// Debounced and de-duplicated: Firestore emits twice per write with offline
/// persistence on, and this does disk I/O plus two platform channels each
/// time. Ticking one checkbox previously triggered two full serialisations,
/// two preference writes and two system widget refreshes.
void _wireHomeWidgetSync(ProviderContainer container) {
  Timer? debounce;
  String? lastPayload;

  Future<void> sync(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final scope = prefs.getString('widget_task_scope') ?? 'today';
    final now = DateTime.now();

    final visible = tasks.where((t) {
      // Completed tasks belong on the widget when the scope is today — the
      // notebook design ticks them off in place, and seeing the morning's
      // work struck through is most of what makes it feel like a page you
      // are working down. Under 'all' they are still excluded: that scope
      // has no date bound, so every task ever finished would pile up in it.
      if (scope == 'all') return !t.isDone;
      final d = t.scheduledStart ?? t.dueDate;
      if (d == null) return false;
      return d.year == now.year && d.month == now.month && d.day == now.day;
    });

    // A home-screen widget shows a handful of rows; serialising hundreds is
    // pure waste. The Kotlin side splits on \n and |, so strip both from
    // titles rather than letting one corrupt every field after it.
    final sb = StringBuffer();
    for (final t in visible.take(20)) {
      final title = t.title.replaceAll(RegExp(r'[|\n\r]'), ' ');
      sb.writeln(
          '${t.id}|$title|${t.category}|${t.priority}|${t.isDone ? 1 : 0}');
    }
    // The language is part of what the widget renders, so it belongs in the
    // dedupe key. Without it, switching to Arabic changed nothing until the
    // next task edit — the payload was identical, so the sync returned early.
    final code = _widgetLocale(container);
    final payload = '$code\n${sb.toString()}';
    if (payload == lastPayload) return; // nothing the widget would render differently
    lastPayload = payload;

    await HomeWidget.saveWidgetData<String>('widget_tasks', sb.toString());

    // The widget's own chrome lives in Android string resources, which follow
    // the *device* locale — so someone with an English phone who set the app
    // to Arabic saw an Arabic app and an English widget. Send the app's own
    // strings across and let the provider prefer them. `lookupL` needs no
    // BuildContext, which is what makes this reachable from here.
    final l = lookupL(Locale(code));
    await HomeWidget.saveWidgetData<String>('widget_title', l.widgetMyTasks);
    await HomeWidget.saveWidgetData<String>('widget_empty', l.widgetEmpty);
    await HomeWidget.saveWidgetData<String>(
        'widget_tap_to_plan', l.widgetTapToPlan);
    await HomeWidget.saveWidgetData<String>(
        'widget_capture_title', l.widgetCaptureTitle);
    await HomeWidget.saveWidgetData<String>(
        'widget_tap_to_begin', l.widgetTapToBegin);
    // Formatted here rather than in Kotlin: `DateFormat` follows the app's
    // own language, while a Java `Locale.getDefault()` on the widget side
    // would follow the device and print "Sep 15" on an Arabic widget.
    // Guarded because `DateFormat` throws when `intl` has no symbol data for
    // the locale, and this runs in an unawaited future where the throw would
    // simply stop the widget updating with nothing to show for it.
    String date;
    try {
      date = DateFormat.MMMd(code).format(now);
    } catch (_) {
      date = DateFormat.MMMd('en').format(now);
    }
    await HomeWidget.saveWidgetData<String>('widget_date', date);

    await HomeWidget.updateWidget(name: 'VocaListWidgetProvider');
    await HomeWidget.updateWidget(name: 'VocaWidgetProvider');
  }

  container.listen<AsyncValue<List<Task>>>(tasksProvider, (_, next) {
    debounce?.cancel();
    debounce = Timer(const Duration(milliseconds: 600), () {
      unawaited(sync(next.value ?? const []));
    });
  });

  // Changing the language changes the widget's text, and nothing else would
  // have told it: the sync only ran on task changes, so the widget stayed in
  // the old language until the user next edited a task.
  container.listen<String?>(
    settingsProvider.select((s) => s.languageCode),
    (_, _) => unawaited(
        sync(container.read(tasksProvider).value ?? const [])),
  );
}

/// The language the widget should render in: the user's explicit choice,
/// falling back to the device locale, and to English for anything we do not
/// translate.
String _widgetLocale(ProviderContainer container) =>
    switch (container.read(settingsProvider).languageCode) {
      'ar' => 'ar',
      'en' => 'en',
      _ => PlatformDispatcher.instance.locale.languageCode == 'ar' ? 'ar' : 'en',
    };
