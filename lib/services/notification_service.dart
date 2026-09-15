import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
// `latest_10y` rather than `latest_all`: the full IANA database is ~590 zones
// decoded synchronously and held for the process lifetime, and we only ever
// schedule notifications days ahead.
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/task.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../firebase_options.dart';
import 'firestore_service.dart';

@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) async {
  if (response.actionId == null || response.payload == null) return;
  final action = response.actionId!;
  final taskId = response.payload!; // The payload will be just the task ID
  
  if (action == 'mark_done') {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      // Goes through FirestoreService rather than writing the document here,
      // because the hand-rolled write this replaces skipped the streak
      // transaction entirely — finishing a task from its reminder was the one
      // way to complete something without it counting towards the streak.
      await FirestoreService(FirebaseFirestore.instance)
          .setCompletedById(user.uid, taskId, true);
    }
  } else if (action == 'snooze_10m') {
    // Wait, snoozing means we need to schedule another notification 10m from now.
    // That requires re-initializing the plugin and timezone data.
    tzdata.initializeTimeZones();
    final info = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(info.identifier));
    
    final plugin = FlutterLocalNotificationsPlugin();
    final when = tz.TZDateTime.now(tz.local).add(const Duration(minutes: 10));
    
    // We don't have the task details (title, category) easily without reading Firestore.
    // Let's just create a generic snooze reminder, or better, read Firestore.
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final db = FirebaseFirestore.instance;
      final doc = await db.collection('users').doc(user.uid).collection('tasks').doc(taskId).get();
      final data = doc.data();
      if (data != null) {
        final title = data['title'] as String;
        await plugin.zonedSchedule(
          id: taskId.hashCode & 0x7fffffff,
          title: '⏰ $title',
          body: 'Snoozed task reminder',
          scheduledDate: when,
          notificationDetails: NotificationService.reminderDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: taskId,
        );
      }
    }
  }
}

/// Schedules local notifications for task reminders and the morning briefing.
class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;

  /// Called when the user taps a notification with a `route:<path>` payload.
  void Function(String route)? onSelectRoute;

  static const reminderDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'task_reminders',
      'Task reminders',
      channelDescription: 'Reminders before your scheduled tasks',
      importance: Importance.high,
      priority: Priority.high,
      actions: [
        AndroidNotificationAction('mark_done', 'Mark Done'),
        AndroidNotificationAction('snooze_10m', 'Snooze 10m'),
      ],
    ),
    iOS: DarwinNotificationDetails(),
  );

  static const _briefingDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'morning_briefing',
      'Morning briefing',
      channelDescription: 'Your daily plan summary',
    ),
    iOS: DarwinNotificationDetails(),
  );

  static const int _briefingId = 900001;

  Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      // Fall back to UTC if the platform timezone can't be resolved.
    }

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );
    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: _onResponse,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );
    _ready = true;
  }

  void _onResponse(NotificationResponse response) {
    if (response.actionId != null) {
      // If tapped in foreground
      notificationTapBackground(response);
      return;
    }
    final payload = response.payload;
    if (payload != null && payload.startsWith('route:')) {
      onSelectRoute?.call(payload.substring('route:'.length));
    }
  }

  /// Returns the deep-link route if the app was launched by tapping a
  /// notification with a `route:<path>` payload; otherwise null.
  Future<String?> initialRoute() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details?.didNotificationLaunchApp == true) {
      final payload = details!.notificationResponse?.payload;
      if (payload != null && payload.startsWith('route:')) {
        return payload.substring('route:'.length);
      }
    }
    return null;
  }

  Future<void> requestPermissions() async {
    await init();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();

    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    await ios?.requestPermissions(alert: true, badge: true, sound: true);
  }

  int _taskNotifId(String taskId) => taskId.hashCode & 0x7fffffff;

  /// Schedule a reminder [leadMinutes] before [task]'s scheduled start.
  Future<void> scheduleTaskReminder(Task task, int leadMinutes) async {
    await init();
    final start = task.scheduledStart;
    if (start == null || task.isDone) return;

    final when = tz.TZDateTime.from(
      start.subtract(Duration(minutes: leadMinutes)),
      tz.local,
    );
    if (when.isBefore(tz.TZDateTime.now(tz.local))) return;

    try {
      await _plugin.zonedSchedule(
        id: _taskNotifId(task.id),
        title: '⏰ ${task.title}',
        body: leadMinutes > 0
            ? 'Starts in $leadMinutes min — ${task.category}'
            : 'Starting now — ${task.category}',
        scheduledDate: when,
        notificationDetails: reminderDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: task.id,
      );
    } catch (e) {
      debugPrint('Failed to schedule reminder: $e');
    }
  }

  Future<void> cancelTaskReminder(String taskId) async {
    await init();
    await _plugin.cancel(id: _taskNotifId(taskId));
  }

  /// Reschedule reminders for an entire list of tasks.
  Future<void> rescheduleAll(List<Task> tasks, int leadMinutes) async {
    for (final t in tasks) {
      await cancelTaskReminder(t.id);
      await scheduleTaskReminder(t, leadMinutes);
    }
  }

  /// Daily repeating morning briefing at [hour]:[minute].
  Future<void> scheduleMorningBriefing({
    required int hour,
    required int minute,
    required String title,
    required String body,
    bool startRecording = true,
  }) async {
    await init();
    final when = _nextInstanceOf(hour, minute);
    try {
      await _plugin.zonedSchedule(
        id: _briefingId,
        title: title,
        body: body,
        scheduledDate: when,
        notificationDetails: _briefingDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        // The whole point of the app is that waking up and talking costs no
        // taps. `autostart` makes the briefing open the recorder rather than a
        // screen with a button on it.
        payload: startRecording ? 'route:/voice?autostart=true' : 'route:/voice',
      );
    } catch (e) {
      debugPrint('Failed to schedule briefing: $e');
    }
  }

  Future<void> cancelMorningBriefing() async {
    await init();
    await _plugin.cancel(id: _briefingId);
  }

  tz.TZDateTime _nextInstanceOf(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  static const int _weeklyReviewId = 900002;

  static const _reviewDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'weekly_review',
      'Weekly review',
      channelDescription: 'Your weekly progress summary',
    ),
    iOS: DarwinNotificationDetails(),
  );

  /// Schedule a weekly review notification on Sunday at 18:00 (6 PM).
  Future<void> scheduleWeeklyReview({required String title, required String body}) async {
    await init();
    final now = tz.TZDateTime.now(tz.local);
    var scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, 18, 0);

    // Adjust to next Sunday
    while (scheduled.weekday != DateTime.sunday) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    
    // If it's already past 6 PM on Sunday, move to next week
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 7));
    }

    try {
      await _plugin.zonedSchedule(
        id: _weeklyReviewId,
        title: title,
        body: body,
        scheduledDate: scheduled,
        notificationDetails: _reviewDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        payload: 'route:/review_weekly',
      );
    } catch (e) {
      debugPrint('Failed to schedule weekly review: $e');
    }
  }
}

final notificationServiceProvider =
    Provider<NotificationService>((ref) => NotificationService());
