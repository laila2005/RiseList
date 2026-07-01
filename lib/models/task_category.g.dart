// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_category.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TaskCategory _$TaskCategoryFromJson(Map<String, dynamic> json) =>
    _TaskCategory(
      name: json['name'] as String,
      colorHex: json['colorHex'] as String,
      icon: json['icon'] as String? ?? 'label_rounded',
      isDefault: json['isDefault'] as bool? ?? false,
    );

Map<String, dynamic> _$TaskCategoryToJson(_TaskCategory instance) =>
    <String, dynamic>{
      'name': instance.name,
      'colorHex': instance.colorHex,
      'icon': instance.icon,
      'isDefault': instance.isDefault,
    };
