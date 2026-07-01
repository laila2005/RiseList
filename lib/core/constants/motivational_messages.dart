/// Rotating encouragement shown on the home screen and on task completion.
class MotivationalMessages {
  MotivationalMessages._();

  static const List<String> greetings = [
    "Let's make today count.",
    "One task at a time — you've got this.",
    "Small steps, big wins.",
    "Future you will thank present you.",
    "Progress over perfection.",
    "You're more capable than you think.",
    "Focus on what matters first.",
    "Crush the day, one task at a time.",
  ];

  static const List<String> onComplete = [
    "Nice work! 🎉",
    "Another one down! 💪",
    "You're on fire! 🔥",
    "Keep that momentum going!",
    "Look at you go! ⭐",
    "That's the spirit!",
    "Crushed it!",
    "Productivity unlocked. 🚀",
  ];

  static const List<String> streakMilestones = [
    "Day 1 — every streak starts somewhere.",
    "You're building a habit. 🔥",
    "Consistency is your superpower.",
    "A week strong — incredible!",
  ];

  /// Pick a message deterministically from [list] using [seed] so the same
  /// day/task shows a stable message (no `Math.random` needed).
  static String pick(List<String> list, int seed) {
    if (list.isEmpty) return '';
    return list[seed.abs() % list.length];
  }
}
