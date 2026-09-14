import 'package:flutter_test/flutter_test.dart';
import 'package:voca/models/parsed_task_draft.dart';

/// "بعدها" — a time relative to the previous task, not to the clock.
///
/// Roughly a third of the time expressions in a real spoken brain-dump are
/// sequential: "أخلص الـ report قبل ٣، وبعدها أروح الدكتور". Resolving each
/// task in isolation returned null for all of them and left them unscheduled,
/// which is what the owner saw as "before/after not working".
void main() {
  final now = DateTime(2026, 9, 15, 14, 0); // Tue 15 Sep, 14:00

  ParsedTaskDraft d(String rawWhen, [String kind = 'start']) =>
      ParsedTaskDraft.fromJson(
          {'title': 't', 'rawWhen': rawWhen, 'whenKind': kind});

  test('بعدها chains off the task before it', () {
    final r = resolveDraftTimes([d('قبل ٣', 'deadline'), d('بعدها')], now: now);
    expect(r[0].dueDate, DateTime(2026, 9, 15, 15, 0));
    expect(r[1].scheduledStart, DateTime(2026, 9, 15, 16, 0));
  });

  test('a chain of three keeps stepping forward', () {
    final r = resolveDraftTimes(
        [d('الساعة ٣'), d('بعدها'), d('بعد كده')], now: now);
    expect(r[0].scheduledStart, DateTime(2026, 9, 15, 15, 0));
    expect(r[1].scheduledStart, DateTime(2026, 9, 15, 16, 0));
    expect(r[2].scheduledStart, DateTime(2026, 9, 15, 17, 0));
  });

  test('"بعد المحاضرة" chains too — the event is the previous task', () {
    final r = resolveDraftTimes([d('الساعة ٣'), d('بعد المحاضرة')], now: now);
    expect(r[1].scheduledStart, DateTime(2026, 9, 15, 16, 0));
  });

  test('a sequential phrase with nothing before it stays unscheduled', () {
    // Honest: we do not know what "that" was.
    final r = resolveDraftTimes([d('بعدها')], now: now);
    expect(r[0].scheduledStart, isNull);
  });

  test('an unscheduled task does not break the chain', () {
    final r = resolveDraftTimes(
        [d('الساعة ٣'), d('', 'none'), d('بعدها')], now: now);
    expect(r[1].scheduledStart, isNull);
    // Still anchored to 15:00, the last thing that had a time.
    expect(r[2].scheduledStart, DateTime(2026, 9, 15, 16, 0));
  });

  test('absolute "بعد" forms are NOT treated as sequential', () {
    final r = resolveDraftTimes(
        [d('الساعة ٣'), d('بعد بكرة'), d('بعد ساعتين')], now: now);
    expect(r[1].scheduledStart, DateTime(2026, 9, 17));      // day after tomorrow
    expect(r[2].scheduledStart, DateTime(2026, 9, 15, 16, 0)); // now + 2h
  });

  test('"بعد المغرب" means after maghrib, not at it', () {
    final r = resolveDraftTimes([d('بعد المغرب')], now: now);
    expect(r[0].scheduledStart, DateTime(2026, 9, 15, 19, 0));
  });

  test('English sequential markers work the same way', () {
    final r = resolveDraftTimes([d('at 3'), d('after that')], now: now);
    expect(r[1].scheduledStart, DateTime(2026, 9, 15, 16, 0));
  });
}
