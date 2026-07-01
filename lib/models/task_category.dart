import 'package:freezed_annotation/freezed_annotation.dart';

part 'task_category.freezed.dart';
part 'task_category.g.dart';

/// A user-defined or default task category (University, Work, Personal, …).
@freezed
abstract class TaskCategory with _$TaskCategory {
  const factory TaskCategory({
    @JsonKey(includeFromJson: false, includeToJson: false)
    @Default('')
    String id,
    required String name,
    required String colorHex,
    @Default('label_rounded') String icon,
    @Default(false) bool isDefault,
  }) = _TaskCategory;

  factory TaskCategory.fromJson(Map<String, dynamic> json) =>
      _$TaskCategoryFromJson(json);
}
