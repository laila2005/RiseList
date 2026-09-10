import 'package:flutter_test/flutter_test.dart';
import 'package:voca/services/firestore_service.dart';

/// The streak is the app's whole retention mechanic, and until now its rules
/// were only reachable through a live Firestore transaction — so nothing here
/// had ever been exercised.
void main() {
  DateTime day(int d) => DateTime(2026, 9, d);

  group('nextStreak', () {
    test('a first-ever completion starts the streak at 1', () {
      expect(
        nextStreak(current: 0, longest: 0, last: null, today: day(5)),
        const StreakUpdate(current: 1, longest: 1),
      );
    });

    test('a completion the next day increments', () {
      expect(
        nextStreak(current: 4, longest: 9, last: day(4), today: day(5)),
        const StreakUpdate(current: 5, longest: 9),
      );
    });

    test('a second completion the same day writes nothing', () {
      // Not "increments by zero" — it must return null, so the transaction
      // skips the write entirely. Completing ten tasks in a day is one day.
      expect(
        nextStreak(current: 4, longest: 9, last: day(5), today: day(5)),
        isNull,
      );
    });

    test('a missed day resets to 1', () {
      expect(
        nextStreak(current: 30, longest: 30, last: day(3), today: day(5)),
        const StreakUpdate(current: 1, longest: 30),
      );
    });

    test('a long gap resets to 1 and leaves the record standing', () {
      expect(
        nextStreak(current: 12, longest: 44, last: DateTime(2025, 1, 1),
            today: day(5)),
        const StreakUpdate(current: 1, longest: 44),
      );
    });

    test('longest advances when the current streak passes it', () {
      expect(
        nextStreak(current: 9, longest: 9, last: day(4), today: day(5)),
        const StreakUpdate(current: 10, longest: 10),
      );
    });

    test('longest never decreases', () {
      final r = nextStreak(current: 1, longest: 100, last: day(4),
          today: day(5))!;
      expect(r.longest, 100);
      expect(r.current, 2);
    });

    test('a stored date in the future holds rather than resetting', () {
      // Real time cannot produce this; a device clock moved forward and back.
      // The reset branch would wipe a 60-day streak over a clock quirk. It
      // holds instead — and because it also writes nothing, the streak cannot
      // be pushed upward this way either.
      expect(
        nextStreak(current: 60, longest: 60, last: day(9), today: day(5)),
        isNull,
      );
    });

    test('recovers normally once the calendar catches up', () {
      // Same skewed state as above, but time has now passed the stored date.
      expect(
        nextStreak(current: 60, longest: 60, last: day(9), today: day(10)),
        const StreakUpdate(current: 61, longest: 61),
      );
    });

    test('crosses a month boundary as one day', () {
      expect(
        nextStreak(
            current: 7,
            longest: 7,
            last: DateTime(2026, 8, 31),
            today: DateTime(2026, 9, 1)),
        const StreakUpdate(current: 8, longest: 8),
      );
    });

    test('crosses a leap day as one day', () {
      expect(
        nextStreak(
            current: 2,
            longest: 5,
            last: DateTime(2028, 2, 28),
            today: DateTime(2028, 2, 29)),
        const StreakUpdate(current: 3, longest: 5),
      );
    });
  });
}
