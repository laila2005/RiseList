import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/task.dart';
import '../models/task_category.dart';
import 'firebase_providers.dart';

/// The result of advancing a streak: what to write back.
class StreakUpdate {
  const StreakUpdate({required this.current, required this.longest});
  final int current;
  final int longest;

  @override
  bool operator ==(Object other) =>
      other is StreakUpdate &&
      other.current == current &&
      other.longest == longest;

  @override
  int get hashCode => Object.hash(current, longest);

  @override
  String toString() => 'StreakUpdate(current: $current, longest: $longest)';
}

/// Decides the new streak when a task is completed, or null to write nothing.
///
/// Pulled out of the Firestore transaction so it can be tested: the rules
/// here are the ones that decide whether a user keeps a 60-day streak, and
/// they were previously only reachable through a live database.
///
/// [last] and [today] must already be date-only (local midnight).
StreakUpdate? nextStreak({
  required int current,
  required int longest,
  required DateTime? last,
  required DateTime today,
}) {
  int streak;
  if (last == null) {
    streak = 1;
  } else {
    final diff = today.difference(last).inDays;
    if (diff == 0) {
      return null; // already counted today
    } else if (diff == 1) {
      streak = current + 1;
    } else if (diff < 0) {
      // The stored date is in the future, which real time cannot produce —
      // it means the device clock moved forward and back. Falling through to
      // the reset branch would wipe a long streak because of a clock quirk,
      // so hold instead: the streak stops growing until the calendar catches
      // up, which is self-limiting and cannot be exploited upward.
      return null;
    } else {
      streak = 1; // missed a day, reset
    }
  }
  return StreakUpdate(
    current: streak,
    longest: streak > longest ? streak : longest,
  );
}

/// All Firestore reads/writes for tasks, categories, profile, and streaks.
class FirestoreService {
  FirestoreService(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _userRef(String uid) =>
      _db.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> _tasksRef(String uid) =>
      _userRef(uid).collection('tasks');

  CollectionReference<Map<String, dynamic>> _categoriesRef(String uid) =>
      _userRef(uid).collection('categories');

  // ---- Tasks ----

  Stream<List<Task>> watchTasks(String uid) {
    return _tasksRef(uid)
        .orderBy('order')
        .snapshots()
        .map((snap) => snap.docs.map(_taskFromDoc).toList());
  }

  Task _taskFromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
      Task.fromJson(doc.data()).copyWith(id: doc.id);

  /// Sends a write without waiting for the server.
  ///
  /// Firestore applies a write to the local cache immediately and every
  /// listener sees it at once — but the Future it returns does **not** complete
  /// until the *server* acknowledges. Awaiting one therefore blocks the UI on
  /// the network, and with offline persistence on it never completes at all
  /// while offline.
  ///
  /// Observed on a real device (OPPO CPH2505, Wi-Fi, 14 Sep 2026): confirming 7
  /// parsed tasks sat on "Saving…" for over two minutes. The tasks were already
  /// in the local cache the whole time; only the spinner was waiting.
  ///
  /// So writes are fire-and-forget and the local cache is what the UI reads.
  /// Failures are reported rather than swallowed — Firestore retries on its own
  /// and persists the queue across restarts, so a failure here means something
  /// worse than a dropped connection.
  void _write(Future<void> op, String what) {
    op.catchError((Object e, StackTrace s) {
      if (kDebugMode) {
        debugPrint('firestore write failed ($what): $e');
      } else {
        FirebaseCrashlytics.instance
            .recordError(e, s, reason: 'firestore write: $what');
      }
    });
  }

  /// Returns the new id. The id is generated client-side, so it is valid
  /// immediately and does not depend on the write reaching the server.
  Future<String> addTask(String uid, Task task) async {
    final ref = _tasksRef(uid).doc();
    _write(ref.set(task.toJson()), 'addTask');
    return ref.id;
  }

  /// Writes a batch of tasks (used after voice parsing). Returns the new ids.
  Future<List<String>> addTasks(String uid, List<Task> tasks) async {
    final batch = _db.batch();
    final ids = <String>[];
    for (final task in tasks) {
      final ref = _tasksRef(uid).doc();
      ids.add(ref.id);
      batch.set(ref, task.toJson());
    }
    _write(batch.commit(), 'addTasks(${tasks.length})');
    return ids;
  }

  Future<void> updateTasksBatch(String uid, List<Task> tasks) async {
    final batch = _db.batch();
    for (final task in tasks) {
      final ref = _tasksRef(uid).doc(task.id);
      batch.update(ref, task.toJson());
    }
    _write(batch.commit(), 'updateTasksBatch(${tasks.length})');
  }

  Future<void> updateTask(String uid, Task task) =>
      _tasksRef(uid).doc(task.id).update(task.toJson());

  Future<void> deleteTask(String uid, String taskId) =>
      _tasksRef(uid).doc(taskId).delete();

  /// Toggle completion. On completion, also advances the streak.
  Future<void> setCompleted(String uid, Task task, bool done) async {
    _write(
      _tasksRef(uid).doc(task.id).update({
        'status': done ? 'done' : 'pending',
        'completedAt': done ? FieldValue.serverTimestamp() : null,
      }),
      'setCompleted',
    );
    // Ticking a checkbox is the most frequent action in the app; it must never
    // wait on a round trip. The streak runs in a transaction, and Firestore
    // transactions are *not* persisted offline — so this one is best-effort by
    // nature. Offline the tick still lands locally and the streak catches up on
    // the next completion with a connection.
    if (done) _write(_advanceStreak(uid), 'advanceStreak');
  }

  /// Completes a task by id and **waits** for the write to be queued.
  ///
  /// [setCompleted] is the UI path: fire-and-forget, because ticking a
  /// checkbox must never wait on a round trip. This one is for callers with no
  /// UI and a short life — the widget's background isolate and the
  /// notification action — where returning early means the isolate is torn
  /// down before the write leaves.
  ///
  /// It also advances the streak, which the notification's own hand-rolled
  /// Firestore write did not: completing a task from a reminder used to be the
  /// one way to finish something without it counting.
  Future<void> setCompletedById(String uid, String taskId, bool done) async {
    await _tasksRef(uid).doc(taskId).update({
      'status': done ? 'done' : 'pending',
      'completedAt': done ? FieldValue.serverTimestamp() : null,
    });
    if (done) await _advanceStreak(uid);
  }

  Future<void> _advanceStreak(String uid) async {
    final ref = _userRef(uid);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final data = snap.data() ?? {};
      final today = _dateOnly(DateTime.now());
      final lastTs = data['lastCompletedDate'] as Timestamp?;

      final next = nextStreak(
        current: (data['currentStreak'] as int?) ?? 0,
        longest: (data['longestStreak'] as int?) ?? 0,
        last: lastTs == null ? null : _dateOnly(lastTs.toDate()),
        today: today,
      );
      if (next == null) return; // already counted today

      tx.update(ref, {
        'currentStreak': next.current,
        'longestStreak': next.longest,
        'lastCompletedDate': Timestamp.fromDate(today),
      });
    });
  }

  // ---- Categories ----

  Stream<List<TaskCategory>> watchCategories(String uid) {
    return _categoriesRef(uid).snapshots().map(
          (snap) => snap.docs
              .map((d) => TaskCategory.fromJson(d.data()).copyWith(id: d.id))
              .toList(),
        );
  }

  Future<void> addCategory(String uid, TaskCategory category) =>
      _categoriesRef(uid).add(category.toJson());

  Future<void> deleteCategory(String uid, String categoryId) =>
      _categoriesRef(uid).doc(categoryId).delete();

  // ---- User document (profile + settings) ----

  Stream<Map<String, dynamic>?> watchUserDoc(String uid) =>
      _userRef(uid).snapshots().map((d) => d.data());

  Future<void> updateSettings(String uid, Map<String, dynamic> settings) =>
      _userRef(uid).update({'settings': settings});

  Future<void> updateProfileName(String uid, String name) =>
      _userRef(uid).update({'name': name});

  /// Permanently deletes ALL of a user's data (tasks, categories, profile).
  /// Used by account deletion (Google Play data-deletion requirement).
  /// Firestore caps a WriteBatch at 500 operations. A single batch therefore
  /// failed outright for anyone with 500+ documents — and a recurring habit
  /// writes one completion record a day, so engaged users hit that within a
  /// year. That made account deletion impossible for exactly the users most
  /// likely to request it, which the privacy policy promises within 30 days.
  static const _maxBatchOps = 450; // headroom under Firestore's 500

  Future<void> deleteAllUserData(String uid) async {
    final refs = <DocumentReference<Map<String, dynamic>>>[
      ...(await _tasksRef(uid).get()).docs.map((d) => d.reference),
      ...(await _categoriesRef(uid).get()).docs.map((d) => d.reference),
    ];

    for (var i = 0; i < refs.length; i += _maxBatchOps) {
      final batch = _db.batch();
      for (final ref in refs.skip(i).take(_maxBatchOps)) {
        batch.delete(ref);
      }
      await batch.commit();
    }

    // The profile document goes last, so an interrupted deletion leaves an
    // account that can sign in and retry rather than an orphaned data tree.
    await _userRef(uid).delete();
  }

  static DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);
}

final firestoreServiceProvider = Provider<FirestoreService>(
  (ref) => FirestoreService(ref.watch(firestoreProvider)),
);
