import 'package:flutter_test/flutter_test.dart';
import 'package:voca/features/paywall/paywall.dart';
import 'package:voca/models/parsed_task_draft.dart';
import 'package:voca/services/ai_quota_service.dart';
import 'package:voca/services/ai_service.dart';

void main() {
  group('AiException sentinels', () {
    // voice_screen decides whether to queue a recording offline by matching
    // `NETWORK_ERROR` in the exception's string form. If toString() ever stops
    // emitting these, offline capture breaks silently — the user loses the
    // recording and sees a generic error instead. These tests exist to make
    // that a failing build rather than a field report.
    test('network failures still say NETWORK_ERROR', () {
      const e = AiException(AiErrorCode.network, message: 'socket closed');
      expect(e.toString(), contains('NETWORK_ERROR'));
    });

    test('a spent service budget still says RATE_LIMIT_EXCEEDED', () {
      const e = AiException(AiErrorCode.serviceBudget);
      expect(e.toString(), contains('RATE_LIMIT_EXCEEDED'));
    });

    test('only network failures are queueable', () {
      expect(const AiException(AiErrorCode.network).isQueueable, isTrue);
      // A refused quota must NOT queue: the retry would be refused too, and
      // the queue would fill with recordings that can never drain.
      expect(const AiException(AiErrorCode.quotaExceeded).isQueueable, isFalse);
      expect(const AiException(AiErrorCode.authRequired).isQueueable, isFalse);
    });
  });

  group('ParsedTaskDraft', () {
    test('applies defaults for the fields the model may omit', () {
      final d = ParsedTaskDraft.fromJson({'title': 'Buy milk'});
      expect(d.title, 'Buy milk');
      expect(d.category, 'Personal');
      expect(d.priority, 2);
      expect(d.order, 0);
      expect(d.isDone, isFalse);
      expect(d.subtasks, isEmpty);
      expect(d.scheduledStart, isNull);
    });

    test('parses a local ISO-8601 start with no timezone suffix', () {
      // The server prompt asks for local time without an offset, so this must
      // parse as-is rather than being shifted into UTC.
      final d = ParsedTaskDraft.fromJson({
        'title': 'Gym',
        'scheduledStart': '2026-09-05T18:00:00',
      });
      final dt = d.scheduledStartDate!;
      expect(dt.hour, 18);
      expect(dt.year, 2026);
      expect(dt.month, 9);
      expect(dt.day, 5);
    });

    test('a malformed date yields null rather than throwing', () {
      final d = ParsedTaskDraft.fromJson({
        'title': 'Gym',
        'scheduledStart': 'tomorrow evening',
      });
      expect(d.scheduledStartDate, isNull);
    });

    test('carries subtasks through', () {
      final d = ParsedTaskDraft.fromJson({
        'title': 'Prepare for exam',
        'subtasks': ['Read ch. 1', 'Do problems'],
      });
      expect(d.subtasks, ['Read ch. 1', 'Do problems']);
    });

    test('honours isDone for tasks the user already finished', () {
      final d = ParsedTaskDraft.fromJson({'title': 'Ran', 'isDone': true});
      expect(d.isDone, isTrue);
    });
  });

  group('AiQuota', () {
    test('reports what is left', () {
      const q = AiQuota(
          usedSeconds: 120, limitSeconds: 600, unlimited: false);
      expect(q.remainingSeconds, 480);
      expect(q.remainingMinutes, 8);
      expect(q.exhausted, isFalse);
      expect(q.fractionUsed, closeTo(0.2, 0.001));
    });

    test('is exhausted at the limit, and never reports negative', () {
      const q = AiQuota(
          usedSeconds: 900, limitSeconds: 600, unlimited: false);
      expect(q.exhausted, isTrue);
      expect(q.remainingSeconds, 0);
      expect(q.fractionUsed, 1.0);
    });

    test('an unlimited plan is never exhausted', () {
      const q = AiQuota(
          usedSeconds: 99999, limitSeconds: 3600, unlimited: true);
      expect(q.exhausted, isFalse);
      expect(q.remainingSeconds, 3600);
    });
  });

  group('localDayKey', () {
    test('matches the YYYY-MM-DD the server meters against', () {
      expect(localDayKey(DateTime(2026, 9, 5)), '2026-09-05');
    });

    test('zero-pads single digits', () {
      expect(localDayKey(DateTime(2026, 1, 7)), '2026-01-07');
    });

    test('uses local time, not UTC', () {
      // Late-evening local time can already be the next day in UTC. The key
      // must follow the user's day so their allowance resets at their
      // midnight, which is what the server clamps against.
      final late = DateTime(2026, 9, 5, 23, 30);
      expect(localDayKey(late), '2026-09-05');
    });
  });

  group('tier allowances', () {
    test('are ordered anon < free < pro', () {
      expect(kAnonDailyAiSeconds, lessThan(kFreeDailyAiSeconds));
      expect(kFreeDailyAiSeconds, lessThan(kProDailyAiSeconds));
    });

    test('stay in step with the server (functions/valtown TIER_SECONDS)', () {
      // These drive only what the UI displays; the server is authoritative.
      // If they drift, the meter lies to the user.
      expect(kAnonDailyAiSeconds, 180);
      expect(kFreeDailyAiSeconds, 600);
      expect(kProDailyAiSeconds, 3600);
    });
  });
}
