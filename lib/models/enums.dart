import '../l10n/app_localizations.dart';

/// Lifecycle state of a task.
enum TaskStatus { pending, inProgress, done }

/// How a task entered the system.
enum CreatedVia { voice, manual }

/// Priority buckets. Stored as ints in Firestore (1 = high … 3 = low).
extension TaskPriorityX on int {
  bool get isHigh => this <= 1;
  bool get isMedium => this == 2;
  bool get isLow => this >= 3;

  /// Takes the localizations rather than returning English, and switches on
  /// the value rather than indexing a list — a task saved with a priority
  /// outside 1..3 should read as low, not throw a RangeError.
  String priorityLabel(L l) => switch (this) {
        <= 1 => l.priorityHigh,
        2 => l.priorityMedium,
        _ => l.priorityLow,
      };
}
