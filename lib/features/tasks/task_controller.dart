import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/enums.dart';
import '../../models/task.dart';
import '../../models/recurrence_rule.dart';
import '../../providers/app_providers.dart';
import '../../services/firebase_providers.dart';
import '../../services/firestore_service.dart';
import '../../services/notification_service.dart';

/// Central place for task mutations so Firestore writes and local
/// notifications stay in sync.
class TaskController {
  TaskController(this.ref);
  final Ref ref;

  String? get _uid => ref.read(currentUidProvider);
  FirestoreService get _fs => ref.read(firestoreServiceProvider);
  NotificationService get _notif => ref.read(notificationServiceProvider);
  int get _lead => ref.read(settingsProvider).reminderLeadMinutes;
  bool get _remindersOn => ref.read(settingsProvider).remindersEnabled;

  Future<void> create(Task task) async {
    final uid = _uid;
    if (uid == null) return;
    final id = await _fs.addTask(uid, task);
    if (_remindersOn) {
      await _notif.scheduleTaskReminder(task.copyWith(id: id), _lead);
    }
  }

  Future<List<String>> createMany(List<Task> tasks) async {
    final uid = _uid;
    if (uid == null) return const [];
    // The batch write is the only thing the user needs to wait for.
    final ids = await _fs.addTasks(uid, tasks);
    if (_remindersOn) {
      // Schedule reminders concurrently in the background so saving many
      // tasks stays instant instead of blocking on N sequential alarm calls.
      final notif = _notif;
      final lead = _lead;
      unawaited(Future.wait([
        for (var i = 0; i < tasks.length; i++)
          notif.scheduleTaskReminder(tasks[i].copyWith(id: ids[i]), lead),
      ]));
    }
    return ids;
  }

  Future<void> reschedulePending(List<Task> originalTasks, List<Task> updatedTasks) async {
    final uid = _uid;
    if (uid == null) return;
    
    // First, map updated tasks by ID to find changes
    final updatedMap = {for (var t in updatedTasks) t.id: t};
    
    final finalTasks = <Task>[];
    for (var orig in originalTasks) {
      if (updatedMap.containsKey(orig.id)) {
        final patch = updatedMap[orig.id]!;
        final merged = orig.copyWith(
          scheduledStart: patch.scheduledStart,
          order: patch.order,
        );
        finalTasks.add(merged);
      }
    }

    if (finalTasks.isEmpty) return;

    await _fs.updateTasksBatch(uid, finalTasks);

    if (_remindersOn) {
      for (final t in finalTasks) {
        await _notif.cancelTaskReminder(t.id);
        await _notif.scheduleTaskReminder(t, _lead);
      }
    }
  }

  Future<void> reorderTasks(List<Task> updatedTasks) async {
    final uid = _uid;
    if (uid == null || updatedTasks.isEmpty) return;
    await _fs.updateTasksBatch(uid, updatedTasks);
  }

  Future<void> update(Task task) async {
    final uid = _uid;
    if (uid == null) return;
    await _fs.updateTask(uid, task);
    await _notif.cancelTaskReminder(task.id);
    if (_remindersOn) await _notif.scheduleTaskReminder(task, _lead);
  }

  Future<void> delete(String taskId) async {
    final uid = _uid;
    if (uid == null) return;
    await _fs.deleteTask(uid, taskId);
    await _notif.cancelTaskReminder(taskId);
  }

  Future<void> toggle(Task task) async {
    final uid = _uid;
    if (uid == null) return;
    final done = !task.isDone;

    if (done && task.recurrence != null) {
      // It's a recurring task being marked done.
      // Create a concrete completed instance for history.
      final completedInstance = task.copyWith(
        recurrence: null,
        status: TaskStatus.done,
        completedAt: DateTime.now(),
      );
      await _fs.addTask(uid, completedInstance);

      // Advance the parent task to the next occurrence.
      final next = _computeNextOccurrence(task.scheduledStart ?? DateTime.now(), task.recurrence!);
      if (next != null) {
        await _fs.updateTask(uid, task.copyWith(scheduledStart: next));
        if (_remindersOn) {
          await _notif.scheduleTaskReminder(task.copyWith(scheduledStart: next), _lead);
        }
      } else {
        // No more occurrences (e.g. if we add end dates later).
        await _fs.setCompleted(uid, task, true);
        await _notif.cancelTaskReminder(task.id);
      }
    } else {
      await _fs.setCompleted(uid, task, done);
      if (done) await _notif.cancelTaskReminder(task.id);
    }
  }

  DateTime? _computeNextOccurrence(DateTime current, RecurrenceRule rule) {
    if (rule.frequency == RecurrenceFrequency.daily) {
      return current.add(const Duration(days: 1));
    } else if (rule.frequency == RecurrenceFrequency.weekly) {
      if (rule.weekdays.isEmpty) return current.add(const Duration(days: 7));
      for (int i = 1; i <= 7; i++) {
        final nextDay = current.add(Duration(days: i));
        if (rule.weekdays.contains(nextDay.weekday)) {
          return nextDay;
        }
      }
    }
    return null;
  }
}

final taskControllerProvider =
    Provider<TaskController>((ref) => TaskController(ref));
