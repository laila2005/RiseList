import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:home_widget/home_widget.dart';
import 'package:quick_actions/quick_actions.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/routing/app_router.dart';
import 'models/app_settings.dart';
import 'firebase_options.dart';
import 'providers/app_providers.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Explicit offline persistence with an unlimited local cache — tasks stay
  // viewable and editable with no connection, and sync on reconnect.
  FirebaseFirestore.instance.settings = Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  final container = ProviderContainer();
  // Prepare local notifications + timezone data up front.
  final notif = container.read(notificationServiceProvider);
  await notif.init();

  // Wire the tap-while-running deep-link callback.
  notif.onSelectRoute = (route) => container.read(routerProvider).go(route);

  Future<void> scheduleBriefing(AppSettings settings) async {
    if (settings.morningBriefingEnabled) {
      final parts = settings.morningBriefingTime.split(':');
      final count = container.read(todayTasksProvider).length;
      final body = count > 0
          ? 'You have $count task(s) planned today — tap to plan your day.'
          : 'Tap to plan your day with your voice.';
      await notif.scheduleMorningBriefing(
        hour: int.tryParse(parts[0]) ?? 7,
        minute: int.tryParse(parts.length > 1 ? parts[1] : '30') ?? 30,
        body: body,
      );
    } else {
      await notif.cancelMorningBriefing();
    }
  }

  // Best-effort: reschedule the morning briefing with today's task count so
  // the notification body stays accurate after an app restart.
  final settings = container.read(settingsProvider);
  await scheduleBriefing(settings);

  // Reschedule if settings change
  container.listen(
    settingsProvider,
    (prev, next) {
      if (prev?.morningBriefingTime != next.morningBriefingTime ||
          prev?.morningBriefingEnabled != next.morningBriefingEnabled) {
        scheduleBriefing(next);
      }
    },
  );

  await notif.scheduleWeeklyReview();

  // Check if the app was cold-started from a notification tap.
  final startRoute = await notif.initialRoute();
  final widgetLaunch = await HomeWidget.initiallyLaunchedFromHomeWidget();
  final initialRoute = widgetLaunch?.path != null ? '/voice?autostart=true' : startRoute;

  // Setup Quick Actions
  const QuickActions quickActions = QuickActions();
  quickActions.initialize((String shortcutType) {
    if (shortcutType == 'action_record') {
      container.read(routerProvider).go('/voice?autostart=true');
    }
  });
  quickActions.setShortcutItems(<ShortcutItem>[
    const ShortcutItem(
      type: 'action_record',
      localizedTitle: 'Record Voice Note',
      icon: 'ic_launcher', // Usually the app icon
    ),
  ]);

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const VocaApp(),
    ),
  );

  // Navigate to the deep-link route after the first frame so the widget
  // tree (including GoRouter) is fully mounted.
  if (initialRoute != null) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      container.read(routerProvider).go(initialRoute);
    });
  }

  // Listen for widget clicks while app is running
  HomeWidget.widgetClicked.listen((Uri? uri) {
    if (uri?.host == 'route' && uri?.pathSegments.isNotEmpty == true) {
      if (uri!.pathSegments[0] == 'voice') {
        container.read(routerProvider).go('/voice?autostart=true');
      } else if (uri.pathSegments[0] == 'task' && uri.pathSegments.length > 1) {
        container.read(routerProvider).go('/task/${uri.pathSegments[1]}');
      }
    }
  });

  // Sync tasks to home widget
  container.listen(
    tasksProvider,
    (prev, next) async {
      final tasks = next.value ?? [];
      final prefs = await SharedPreferences.getInstance();
      final scope = prefs.getString('widget_task_scope') ?? 'today';
      
      final now = DateTime.now();
      final filteredTasks = tasks.where((t) {
        if (scope == 'all') return !t.isDone;
        if (t.isDone) return false;
        if (t.scheduledStart == null && t.dueDate == null) return false;
        final d = t.scheduledStart ?? t.dueDate!;
        return d.year == now.year && d.month == now.month && d.day == now.day;
      }).toList();

      // Serialize tasks manually to avoid complex JSON parsing in Kotlin
      final sb = StringBuffer();
      for (final t in filteredTasks) {
        sb.writeln('${t.id}|${t.title}|${t.category}|${t.priority}');
      }
      
      await HomeWidget.saveWidgetData<String>('widget_tasks', sb.toString());
      await HomeWidget.updateWidget(name: 'VocaListWidgetProvider');
    },
  );
}
