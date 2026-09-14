import 'package:flutter_test/flutter_test.dart';
import 'package:voca/models/parsed_task_draft.dart';

/// Covers the seam between what the parser returns and what a `Task` stores.
///
/// The parser used to return an ISO timestamp it had calculated itself. It now
/// returns the words the user said plus a kind, and resolution happens here.
/// Both shapes have to work, because the backend is deployed by hand and the
/// app cannot assume which version it is talking to.
void main() {
  // Mon 14 Sep 2026, 20:48 — the moment of the device recording.
  final now = DateTime(2026, 9, 14, 20, 48);

  ParsedTaskDraft draft(Map<String, dynamic> json) =>
      ParsedTaskDraft.fromJson({'title': 'x', ...json});

  group('new parser — rawWhen', () {
    test('a start time goes to scheduledStart', () {
      final w = draft({'rawWhen': 'بكرة الصبح', 'whenKind': 'start'})
          .resolvedWhen(now: now);
      expect(w.scheduledStart, DateTime(2026, 9, 15, 8, 0));
      expect(w.dueDate, isNull);
    });

    test('a deadline goes to dueDate, not scheduledStart', () {
      // This is the case that was wrong on the device: "قبل ٥" was filed as a
      // start time because the schema had no deadline field at all.
      final w = draft({'rawWhen': 'قبل ٥', 'whenKind': 'deadline'})
          .resolvedWhen(now: now);
      expect(w.scheduledStart, isNull);
      expect(w.dueDate, DateTime(2026, 9, 15, 17, 0));
    });

    test('"الأسبوع الجاي" resolves a week out, not to today', () {
      // On the device this became 9:00 AM today.
      final w = draft({'rawWhen': 'الأسبوع الجاي', 'whenKind': 'start'})
          .resolvedWhen(now: now);
      expect(w.scheduledStart, DateTime(2026, 9, 21));
    });

    test('whenKind none leaves the task unscheduled', () {
      final w = draft({'rawWhen': '', 'whenKind': 'none'}).resolvedWhen(now: now);
      expect(w.scheduledStart, isNull);
      expect(w.dueDate, isNull);
    });

    test('an unparseable phrase leaves it unscheduled rather than guessing', () {
      // "بعد شوية" is not normalisable to an instant by anyone. An undated
      // task is correct; a fabricated time is not.
      final w = draft({'rawWhen': 'بعد شويه', 'whenKind': 'start'})
          .resolvedWhen(now: now);
      expect(w.scheduledStart, isNull);
      expect(w.dueDate, isNull);
    });

    test('a whole clause still resolves — the model is sloppy about verbatim', () {
      final w = draft({'rawWhen': 'أكلم ماما بالليل', 'whenKind': 'start'})
          .resolvedWhen(now: now);
      expect(w.scheduledStart, DateTime(2026, 9, 14, 20, 0));
    });
  });

  group('legacy parser — scheduledStart only', () {
    test('an ISO timestamp is still honoured', () {
      // A backend that has not been redeployed sends no rawWhen at all.
      final w = draft({'scheduledStart': '2026-09-15T18:00:00'})
          .resolvedWhen(now: now);
      expect(w.scheduledStart, DateTime(2026, 9, 15, 18, 0));
      expect(w.dueDate, isNull);
    });

    test('a missing whenKind is treated as a start time', () {
      expect(draft({'scheduledStart': '2026-09-15T18:00:00'}).kind,
          WhenKind.start);
    });

    test('no time at all yields nothing', () {
      final w = draft({}).resolvedWhen(now: now);
      expect(w.scheduledStart, isNull);
      expect(w.dueDate, isNull);
    });
  });

  group('precedence', () {
    test('rawWhen wins over a model-calculated timestamp', () {
      // If a backend sends both, trust the words over the arithmetic — the
      // arithmetic is the part that was measured wrong.
      final w = draft({
        'rawWhen': 'بكرة الصبح',
        'whenKind': 'start',
        'scheduledStart': '2030-01-01T03:00:00',
      }).resolvedWhen(now: now);
      expect(w.scheduledStart, DateTime(2026, 9, 15, 8, 0));
    });

    test('a hand-edited time clears rawWhen and is respected', () {
      // The Review screen sets rawWhen to null when the user picks a time, so
      // the resolver cannot overwrite their choice on the next rebuild.
      final w = draft({
        'whenKind': 'start',
        'scheduledStart': '2026-09-16T07:30:00',
      }).resolvedWhen(now: now);
      expect(w.scheduledStart, DateTime(2026, 9, 16, 7, 30));
    });
  });
}
