// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parsed_task_draft.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ParsedTaskDraft _$ParsedTaskDraftFromJson(Map<String, dynamic> json) =>
    _ParsedTaskDraft(
      id: json['id'] as String?,
      title: json['title'] as String,
      notes: json['notes'] as String? ?? '',
      category: json['category'] as String? ?? 'Personal',
      priority: (json['priority'] as num?)?.toInt() ?? 2,
      order: (json['order'] as num?)?.toInt() ?? 0,
      subtasks:
          (json['subtasks'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      isDone: json['isDone'] as bool? ?? false,
      scheduledStart: json['scheduledStart'] as String?,
      rawWhen: json['rawWhen'] as String?,
      whenKind: json['whenKind'] as String?,
      estimatedMinutes: (json['estimatedMinutes'] as num?)?.toInt(),
    );

Map<String, dynamic> _$ParsedTaskDraftToJson(_ParsedTaskDraft instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'notes': instance.notes,
      'category': instance.category,
      'priority': instance.priority,
      'order': instance.order,
      'subtasks': instance.subtasks,
      'isDone': instance.isDone,
      'scheduledStart': instance.scheduledStart,
      'rawWhen': instance.rawWhen,
      'whenKind': instance.whenKind,
      'estimatedMinutes': instance.estimatedMinutes,
    };
