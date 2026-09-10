import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_settings.dart';
import '../models/task.dart';
import '../models/recurrence_rule.dart';
import '../models/task_category.dart';
import '../models/user_profile.dart';
import '../services/firebase_providers.dart';
import '../services/firestore_service.dart';

/// Raw user document snapshot (profile fields + settings map).
final userDocProvider = StreamProvider<Map<String, dynamic>?>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(null);
  return ref.watch(firestoreServiceProvider).watchUserDoc(uid);
});

/// Parsed user profile (streaks, name, …).
final userProfileProvider = Provider<UserProfile?>((ref) {
  final uid = ref.watch(currentUidProvider);
  final data = ref.watch(userDocProvider).value;
  if (uid == null || data == null) return null;
  try {
    return UserProfile.fromJson(data).copyWith(uid: uid);
  } catch (_) {
    // A field of an unexpected type would otherwise put this provider into
    // an error state, and every screen that watches it throws while building
    // — the whole app, over one bad value in one document. A profile with
    // default streaks is a far better outcome than a blank screen.
    return UserProfile(uid: uid);
  }
});

/// Parsed settings, with sensible defaults before the doc loads.
final settingsProvider = Provider<AppSettings>((ref) {
  final data = ref.watch(userDocProvider).value;
  final raw = data?['settings'];
  if (raw is Map) {
    return AppSettings.fromJson(Map<String, dynamic>.from(raw));
  }
  return const AppSettings();
});

/// All tasks for the current user, ordered by [Task.order].
final tasksProvider = StreamProvider<List<Task>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(const []);
  return ref.watch(firestoreServiceProvider).watchTasks(uid);
});

/// Marks a task instance that exists only in memory — a future occurrence of a
/// recurring task, generated for display. These have no Firestore document, so
/// they must never reach a write path; use [realTaskId] before mutating.
bool isVirtualTaskId(String id) {
  final i = id.indexOf('_');
  return i > 0 && DateTime.tryParse(id.substring(i + 1)) != null;
}

/// The id of the underlying Firestore document for any task id, virtual or not.
String realTaskId(String id) {
  if (!isVirtualTaskId(id)) return id;
  return id.substring(0, id.indexOf('_'));
}

/// Hard ceiling on generated occurrences per rule, as a backstop against a
/// malformed recurrence producing an unbounded loop.
const _maxOccurrencesPerRule = 32;

/// All tasks, with recurring tasks lazily expanded for the next 14 days.
final expandedTasksProvider = Provider<List<Task>>(
    (ref) => expandRecurringTasks(ref.watch(tasksProvider).value ?? const []));

/// Materialises upcoming occurrences of recurring tasks, for display only.
///
/// Kept pure and `asOf`-injectable so the date arithmetic — the part that has
/// actually gone wrong before — can be tested directly, without standing up a
/// provider container or a fake Firestore.
List<Task> expandRecurringTasks(List<Task> tasks, {DateTime? asOf}) {
  final now = asOf ?? DateTime.now();
  final startOfToday = DateTime(now.year, now.month, now.day);
  final horizon = now.add(const Duration(days: 14));
  final result = <Task>[];

  for (final t in tasks) {
    result.add(t);
    if (t.recurrence != null && !t.isDone) {
      DateTime current = t.scheduledStart ?? now;
      // `scheduledStart` only advances when the task is completed, so a habit
      // the user skipped for a while can sit months in the past. Walking day
      // by day from there generated one throwaway Task per elapsed day — ~379
      // for a year-old daily habit, twice per Firestore write. Start from
      // today instead, keeping the original time of day.
      if (current.isBefore(startOfToday)) {
        current = DateTime(
            now.year, now.month, now.day, current.hour, current.minute);
      }
      var generated = 0;
      while (generated < _maxOccurrencesPerRule) {
        DateTime? next;
        if (t.recurrence!.frequency == RecurrenceFrequency.daily) {
          next = current.add(const Duration(days: 1));
        } else if (t.recurrence!.frequency == RecurrenceFrequency.weekly) {
          if (t.recurrence!.weekdays.isEmpty) {
            next = current.add(const Duration(days: 7));
          } else {
            for (int i = 1; i <= 7; i++) {
              final check = current.add(Duration(days: i));
              if (t.recurrence!.weekdays.contains(check.weekday)) {
                next = check;
                break;
              }
            }
          }
        }
        if (next == null || next.isAfter(horizon)) break;
        // Stop repeating past the rule's end date, if one is set.
        final end = t.recurrence!.endDate;
        if (end != null && next.isAfter(end)) break;
        result.add(t.copyWith(id: '${t.id}_$next', scheduledStart: next));
        current = next;
        generated++;
      }
    }
  }
  return result;
}

/// Tasks scheduled for (or due) today, sorted by priority then order.
final todayTasksProvider = Provider<List<Task>>((ref) {
  final tasks = ref.watch(expandedTasksProvider);
  final now = DateTime.now();
  bool isToday(DateTime? d) =>
      d != null && d.year == now.year && d.month == now.month && d.day == now.day;

  final today = tasks.where((t) {
    if (t.isDone && isToday(t.completedAt)) return true;
    if (isToday(t.scheduledStart) || isToday(t.dueDate)) return true;
    // Unscheduled, still-pending tasks also show on Today.
    return t.scheduledStart == null && t.dueDate == null && !t.isDone;
  }).toList()
    ..sort((a, b) {
      if (a.order != b.order) return a.order.compareTo(b.order);
      if (a.priority != b.priority) return a.priority.compareTo(b.priority);
      return a.createdAt.compareTo(b.createdAt);
    });
  return today;
});

/// Pending tasks left over from previous days (overdue / unfinished).
final carryoverTasksProvider = Provider<List<Task>>((ref) {
  final tasks = ref.watch(tasksProvider).value ?? const [];
  final now = DateTime.now();
  final startOfToday = DateTime(now.year, now.month, now.day);
  final list = tasks.where((t) {
    if (t.isDone) return false;
    final ref0 = t.scheduledStart ?? t.dueDate;
    if (ref0 == null) return false;
    return ref0.isBefore(startOfToday);
  }).toList()
    ..sort((a, b) {
      final da = a.scheduledStart ?? a.dueDate!;
      final db = b.scheduledStart ?? b.dueDate!;
      return da.compareTo(db);
    });
  return list;
});

/// Categories for the current user.
final categoriesProvider = StreamProvider<List<TaskCategory>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(const []);
  return ref.watch(firestoreServiceProvider).watchCategories(uid);
});

/// The single best task to do right now, from today's pending list.
///
/// Heuristic (free, offline, instant): prefer anything scheduled for now or
/// overdue; otherwise rank by priority, then earliest scheduled time, then
/// manual order. Returns null when nothing is pending.
final nextTaskProvider = Provider<Task?>((ref) {
  final pending =
      ref.watch(todayTasksProvider).where((t) => !t.isDone).toList();
  if (pending.isEmpty) return null;

  int cmp(Task a, Task b) {
    if (a.priority != b.priority) return a.priority.compareTo(b.priority);
    final as = a.scheduledStart;
    final bs = b.scheduledStart;
    if (as != null && bs != null) return as.compareTo(bs);
    if (as != null) return -1;
    if (bs != null) return 1;
    return a.order.compareTo(b.order);
  }

  final now = DateTime.now();
  final dueNow = pending
      .where((t) =>
          t.scheduledStart != null &&
          t.scheduledStart!.isBefore(now.add(const Duration(minutes: 15))))
      .toList()
    ..sort(cmp);
  if (dueNow.isNotEmpty) return dueNow.first;

  final rest = [...pending]..sort(cmp);
  return rest.first;
});

/// Today's completion ratio (0..1) for the progress ring.
final todayProgressProvider = Provider<({int done, int total})>((ref) {
  final today = ref.watch(todayTasksProvider);
  final done = today.where((t) => t.isDone).length;
  return (done: done, total: today.length);
});
