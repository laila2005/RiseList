import 'package:flutter_test/flutter_test.dart';
import 'package:voca/models/enums.dart';
import 'package:voca/models/recurrence_rule.dart';
import 'package:voca/models/task.dart';
import 'package:voca/providers/app_providers.dart';


Task _task({
  required String id,
  required DateTime scheduledStart,
  RecurrenceRule? recurrence,
  TaskStatus status = TaskStatus.pending,
}) =>
    Task(
      id: id,
      title: 'Habit $id',
      scheduledStart: scheduledStart,
      recurrence: recurrence,
      status: status,
      createdAt: DateTime(2026, 1, 1),
    );

void main() {
  group('virtual task ids', () {
    test('recognises a generated occurrence id', () {
      expect(isVirtualTaskId('abc123_2026-09-05 08:00:00.000'), isTrue);
    });

    test('a plain Firestore id is not virtual', () {
      expect(isVirtualTaskId('K3nQ8xLm2pR7wZ'), isFalse);
    });

    test('an underscore alone is not enough — the suffix must be a date', () {
      expect(isVirtualTaskId('my_task'), isFalse);
    });

    test('resolves back to the parent document id', () {
      expect(realTaskId('abc123_2026-09-05 08:00:00.000'), 'abc123');
    });

    test('leaves a real id untouched', () {
      expect(realTaskId('K3nQ8xLm2pR7wZ'), 'K3nQ8xLm2pR7wZ');
    });
  });

  group('expandedTasksProvider', () {
    test('a stale daily habit does not backfill from its old start date', () {
      // scheduledStart only advances on completion, so a habit the user
      // skipped for a year sits a year in the past. The expansion used to walk
      // forward one day at a time from there, generating ~379 throwaway Task
      // objects on every rebuild — twice per Firestore write.
      final yearAgo = DateTime.now().subtract(const Duration(days: 365));
      final expandedAll = expandRecurringTasks([
        _task(
          id: 'stale',
          scheduledStart: yearAgo,
          recurrence: const RecurrenceRule(frequency: RecurrenceFrequency.daily),
        ),
      ]);
      final expanded = expandedAll;

      // The parent plus at most a 14-day horizon of occurrences.
      expect(expanded.length, lessThanOrEqualTo(16));
      expect(expanded.length, greaterThan(1), reason: 'should still expand');
    });

    test('generated occurrences keep the original time of day', () {
      final staleAt7am = DateTime.now()
          .subtract(const Duration(days: 40))
          .copyWith(hour: 7, minute: 30, second: 0, millisecond: 0, microsecond: 0);
      final expandedAll = expandRecurringTasks([
        _task(
          id: 'gym',
          scheduledStart: staleAt7am,
          recurrence: const RecurrenceRule(frequency: RecurrenceFrequency.daily),
        ),
      ]);

      final generated =
          expandedAll.where((t) => t.id != 'gym').toList();

      expect(generated, isNotEmpty);
      for (final t in generated) {
        expect(t.scheduledStart!.hour, 7);
        expect(t.scheduledStart!.minute, 30);
      }
    });

    test('every generated occurrence is in the future', () {
      final startOfToday = DateTime.now().copyWith(
          hour: 0, minute: 0, second: 0, millisecond: 0, microsecond: 0);
      final expandedAll = expandRecurringTasks([
        _task(
          id: 'stale',
          scheduledStart: DateTime.now().subtract(const Duration(days: 200)),
          recurrence: const RecurrenceRule(frequency: RecurrenceFrequency.daily),
        ),
      ]);

      final generated =
          expandedAll.where((t) => t.id != 'stale');

      for (final t in generated) {
        expect(t.scheduledStart!.isBefore(startOfToday), isFalse,
            reason: 'no occurrence should be dated before today');
      }
    });

    test('stops generating past the rule end date', () {
      final expandedAll = expandRecurringTasks([
        _task(
          id: 'ends-soon',
          scheduledStart: DateTime.now(),
          recurrence: RecurrenceRule(
            frequency: RecurrenceFrequency.daily,
            endDate: DateTime.now().add(const Duration(days: 3)),
          ),
        ),
      ]);

      final generated =
          expandedAll.where((t) => t.id != 'ends-soon');

      expect(generated.length, lessThanOrEqualTo(3));
    });

    test('non-recurring tasks are passed through untouched', () {
      final expandedAll = expandRecurringTasks([
        _task(id: 'one-off', scheduledStart: DateTime.now()),
      ]);
      expect(expandedAll.length, 1);
    });

    test('a completed recurring task generates nothing', () {
      final expandedAll = expandRecurringTasks([
        _task(
          id: 'done',
          scheduledStart: DateTime.now(),
          status: TaskStatus.done,
          recurrence: const RecurrenceRule(frequency: RecurrenceFrequency.daily),
        ),
      ]);
      expect(expandedAll.length, 1);
    });

    test('weekly rules only land on the chosen weekdays', () {
      final expandedAll = expandRecurringTasks([
        _task(
          id: 'weekly',
          scheduledStart: DateTime.now(),
          recurrence: const RecurrenceRule(
            frequency: RecurrenceFrequency.weekly,
            weekdays: [DateTime.monday, DateTime.thursday],
          ),
        ),
      ]);

      final generated =
          expandedAll.where((t) => t.id != 'weekly');

      expect(generated, isNotEmpty);
      for (final t in generated) {
        expect([DateTime.monday, DateTime.thursday],
            contains(t.scheduledStart!.weekday));
      }
    });
  });
}
