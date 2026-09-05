import '../../l10n/app_localizations.dart';

/// Rotating encouragement shown on the home screen and on task completion.
///
/// The strings live in the ARB files rather than here, so they follow the
/// user's chosen language. They are picked deterministically from a seed —
/// the day of the month for greetings, the task's own title hash for
/// completions — so the same day or the same task always shows the same
/// message. Randomising it makes the app feel like it is talking at you;
/// stability makes it feel like it knows you.
class MotivationalMessages {
  MotivationalMessages._();

  static List<String> greetings(L l) => [
        l.motivation1,
        l.motivation2,
        l.motivation3,
        l.motivation4,
        l.motivation5,
        l.motivation6,
        l.motivation7,
        l.motivation8,
      ];

  static List<String> onComplete(L l) => [
        l.complete1,
        l.complete2,
        l.complete3,
        l.complete4,
        l.complete5,
        l.complete6,
        l.complete7,
        l.complete8,
      ];

  /// Time-of-day greeting in the user's language.
  static String greeting(L l, [DateTime? at]) {
    final h = (at ?? DateTime.now()).hour;
    if (h < 12) return l.greetingMorning;
    if (h < 17) return l.greetingAfternoon;
    return l.greetingEvening;
  }

  /// Picks deterministically from [list] using [seed].
  static String pick(List<String> list, int seed) {
    if (list.isEmpty) return '';
    return list[seed.abs() % list.length];
  }
}
