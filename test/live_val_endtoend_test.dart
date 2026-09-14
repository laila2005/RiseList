import 'package:flutter_test/flutter_test.dart';
import 'package:voca/models/parsed_task_draft.dart';

/// End-to-end over the *live* val's actual output, captured 15 Sept 2026.
///
/// These rawWhen strings are exactly what the deployed parser returned for the
/// transcript recorded on the device. This is the last link in the chain: the
/// model returns words, and these assertions are what those words become.
void main() {
  // Tue 15 Sep 2026, 09:00.
  final now = DateTime(2026, 9, 15, 9, 0);

  ({DateTime? scheduledStart, DateTime? dueDate}) resolve(
          String rawWhen, String kind) =>
      ParsedTaskDraft.fromJson({
        'title': 'x',
        'rawWhen': rawWhen,
        'whenKind': kind,
      }).resolvedWhen(now: now);

  test('lecture — بكرة الصبح الساعة ٩ → tomorrow 09:00', () {
    expect(resolve('بكرة الصبح الساعة ٩', 'start').scheduledStart,
        DateTime(2026, 9, 16, 9, 0));
  });

  test('assignment — قبل ٥ becomes a 17:00 DEADLINE, not a start', () {
    final r = resolve('قبل ٥', 'deadline');
    expect(r.scheduledStart, isNull);
    expect(r.dueDate, DateTime(2026, 9, 15, 17, 0));
  });

  test('call mom — بالليل → 20:00 today', () {
    expect(resolve('بالليل', 'start').scheduledStart,
        DateTime(2026, 9, 15, 20, 0));
  });

  test('milk — no time stays unscheduled', () {
    final r = resolve('', 'none');
    expect(r.scheduledStart, isNull);
    expect(r.dueDate, isNull);
  });

  test('electricity — الأسبوع الجاي → a week out', () {
    expect(resolve('الأسبوع الجاي', 'deadline').dueDate,
        DateTime(2026, 9, 22));
  });

  test('gym — bare الساعة ٦ reads as 18:00, the way it is meant', () {
    // People do not speak in 24-hour time. A bare 1-7 is the evening; someone
    // who means dawn says "الصبح".
    expect(resolve('الساعة ٦', 'start').scheduledStart,
        DateTime(2026, 9, 15, 18, 0));
  });

  test('...but 8-11 stay morning, which is when lectures start', () {
    expect(resolve('الساعة ٩', 'start').scheduledStart?.hour, 9);
    expect(resolve('الساعة ١٠', 'start').scheduledStart?.hour, 10);
  });

  test('an explicit part of day always wins over the heuristic', () {
    expect(resolve('الساعة ٦ الصبح', 'start').scheduledStart?.hour, 6);
  });
}
