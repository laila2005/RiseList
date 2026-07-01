import 'package:freezed_annotation/freezed_annotation.dart';

import '../core/converters/timestamp_converter.dart';
import 'enums.dart';
import 'recurrence_rule.dart';
import 'subtask.dart';

part 'task.freezed.dart';
part 'task.g.dart';

/// A single to-do item, scheduled and prioritized.
@freezed
abstract class Task with _$Task {
  const factory Task({
    @JsonKey(includeFromJson: false, includeToJson: false)
    @Default('')
    String id,
    required String title,
    @Default('') String notes,
    @Default('Personal') String category,

    /// 1 = high, 2 = medium, 3 = low.
    @Default(2) int priority,

    /// Suggested execution order within the day.
    @Default(0) int order,
    RecurrenceRule? recurrence,
    @Default([]) List<Subtask> subtasks,
    @NullableTimestampConverter() DateTime? scheduledStart,
    int? estimatedMinutes,
    @NullableTimestampConverter() DateTime? dueDate,
    @Default(TaskStatus.pending) TaskStatus status,
    @Default(CreatedVia.manual) CreatedVia createdVia,
    String? rawTranscriptRef,
    @TimestampConverter() required DateTime createdAt,
    @NullableTimestampConverter() DateTime? completedAt,
  }) = _Task;

  const Task._();

  factory Task.fromJson(Map<String, dynamic> json) => _$TaskFromJson(json);

  bool get isDone => status == TaskStatus.done;
}
