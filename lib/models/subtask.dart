import 'package:freezed_annotation/freezed_annotation.dart';

part 'subtask.freezed.dart';
part 'subtask.g.dart';

@freezed
abstract class Subtask with _$Subtask {
  const factory Subtask({
    required String title,
    @Default(false) bool isDone,
  }) = _Subtask;

  factory Subtask.fromJson(Map<String, dynamic> json) =>
      _$SubtaskFromJson(json);
}
