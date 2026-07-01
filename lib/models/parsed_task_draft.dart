import 'package:freezed_annotation/freezed_annotation.dart';

part 'parsed_task_draft.freezed.dart';
part 'parsed_task_draft.g.dart';

/// A task as returned by the Claude parsing Cloud Function (plain JSON).
/// Times arrive as ISO-8601 strings and are converted to a [Task] on confirm.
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

    /// ISO-8601, e.g. "2026-06-28T17:00:00".
    String? scheduledStart,
    int? estimatedMinutes,
  }) = _ParsedTaskDraft;

  const ParsedTaskDraft._();

  factory ParsedTaskDraft.fromJson(Map<String, dynamic> json) =>
      _$ParsedTaskDraftFromJson(json);

  DateTime? get scheduledStartDate =>
      scheduledStart == null ? null : DateTime.tryParse(scheduledStart!);
}
