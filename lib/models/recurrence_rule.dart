import 'package:freezed_annotation/freezed_annotation.dart';

part 'recurrence_rule.freezed.dart';
part 'recurrence_rule.g.dart';

enum RecurrenceFrequency { none, daily, weekly }

@freezed
abstract class RecurrenceRule with _$RecurrenceRule {
  const factory RecurrenceRule({
    @Default(RecurrenceFrequency.none) RecurrenceFrequency frequency,
    @Default([]) List<int> weekdays,
    // Optional last day the task repeats. Null = repeats indefinitely.
    DateTime? endDate,
  }) = _RecurrenceRule;

  factory RecurrenceRule.fromJson(Map<String, dynamic> json) =>
      _$RecurrenceRuleFromJson(json);
}
