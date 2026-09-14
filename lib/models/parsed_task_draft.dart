import 'package:freezed_annotation/freezed_annotation.dart';

import '../core/datetime/arabic_when.dart';

part 'parsed_task_draft.freezed.dart';
part 'parsed_task_draft.g.dart';

/// Where a resolved time belongs on the task.
enum WhenKind {
  /// When the user starts — goes to `Task.scheduledStart`.
  start,

  /// When the user must be finished — goes to `Task.dueDate`. "قبل ٥",
  /// "before 5", "by Friday". Previously these were filed as start times,
  /// because the schema had no field for a deadline at all.
  deadline,

  /// No time was said. Both fields stay null and the task is unscheduled,
  /// which is the correct outcome for "بعد شوية" or "قريب".
  none,
}

/// A task as returned by the parser (plain JSON), before the user confirms it.
@freezed
abstract class ParsedTaskDraft with _$ParsedTaskDraft {
  const factory ParsedTaskDraft({
    String? id,
    required String title,
    @Default('') String notes,
    @Default('Personal') String category,
    @Default(2) int priority,
    @Default(0) int order,
    @Default([]) List<String> subtasks,
    @Default(false) bool isDone,

    /// Legacy: an ISO-8601 instant the model calculated itself, e.g.
    /// "2026-06-28T17:00:00".
    ///
    /// Kept so the app keeps working against a backend that has not been
    /// redeployed yet. [rawWhen] supersedes it — models are measurably bad at
    /// date arithmetic, and a wrong date arrives perfectly well-formed.
    String? scheduledStart,

    /// The time expression **verbatim as the user said it** — "بكرة الصبح",
    /// "الأسبوع الجاي", "next week". Resolved on-device by
    /// [resolveArabicWhen], never by the model.
    String? rawWhen,

    /// "start", "deadline" or "none". Absent on a legacy backend.
    String? whenKind,
    int? estimatedMinutes,
  }) = _ParsedTaskDraft;

  const ParsedTaskDraft._();

  factory ParsedTaskDraft.fromJson(Map<String, dynamic> json) =>
      _$ParsedTaskDraftFromJson(json);

  WhenKind get kind => switch (whenKind) {
        'deadline' => WhenKind.deadline,
        'none' => WhenKind.none,
        'start' => WhenKind.start,
        // A backend that does not send whenKind is the legacy one; whatever it
        // gave us was always meant as a start time.
        _ => WhenKind.start,
      };

  /// The legacy model-calculated instant.
  DateTime? get scheduledStartDate =>
      scheduledStart == null ? null : DateTime.tryParse(scheduledStart!);

  /// Resolves this draft's time into the two fields a [Task] actually has.
  ///
  /// Prefers [rawWhen], resolved locally. Falls back to the model's own
  /// timestamp only when the backend did not send a raw expression, so the app
  /// works against either version of the parser.
  ({DateTime? scheduledStart, DateTime? dueDate}) resolvedWhen({
    DateTime? now,
    DateTime? previous,
  }) {
    final raw = rawWhen?.trim();
    if (raw != null && raw.isNotEmpty && kind != WhenKind.none) {
      final resolved =
          resolveArabicWhen(raw, now: now, after: previous)?.start;
      if (resolved != null) {
        return kind == WhenKind.deadline
            ? (scheduledStart: null, dueDate: resolved)
            : (scheduledStart: resolved, dueDate: null);
      }
      // The user said something we could not parse ("بعد شوية"). Leaving it
      // unscheduled is honest; guessing is not.
      return (scheduledStart: null, dueDate: null);
    }
    return (scheduledStart: scheduledStartDate, dueDate: null);
  }
}

/// Resolves a whole list in order, so "بعدها" can chain off the task before it.
///
/// A spoken brain-dump is a sequence — "أخلص الـ report قبل ٣، وبعدها أروح
/// الدكتور" — and roughly a third of the time expressions in a real recording
/// are relative to the previous item rather than to the clock. Resolving each
/// draft in isolation left all of those unscheduled.
///
/// Returns one entry per draft, in the same order.
List<({DateTime? scheduledStart, DateTime? dueDate})> resolveDraftTimes(
  List<ParsedTaskDraft> drafts, {
  DateTime? now,
}) {
  final out = <({DateTime? scheduledStart, DateTime? dueDate})>[];
  DateTime? previous;
  for (final d in drafts) {
    final w = d.resolvedWhen(now: now, previous: previous);
    out.add(w);
    // Chain from whatever this task resolved to; an unscheduled task does not
    // break the chain, it just leaves the anchor where it was.
    previous = w.scheduledStart ?? w.dueDate ?? previous;
  }
  return out;
}
