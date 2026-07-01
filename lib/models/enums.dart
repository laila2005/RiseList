/// Lifecycle state of a task.
enum TaskStatus { pending, inProgress, done }

/// How a task entered the system.
enum CreatedVia { voice, manual }

/// Priority buckets. Stored as ints in Firestore (1 = high … 3 = low).
extension TaskPriorityX on int {
  bool get isHigh => this <= 1;
  bool get isMedium => this == 2;
  bool get isLow => this >= 3;

  String get priorityLabel => switch (this) {
        <= 1 => 'High',
        2 => 'Medium',
        _ => 'Low',
      };
}
