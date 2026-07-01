// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Task _$TaskFromJson(Map<String, dynamic> json) => _Task(
  title: json['title'] as String,
  notes: json['notes'] as String? ?? '',
  category: json['category'] as String? ?? 'Personal',
  priority: (json['priority'] as num?)?.toInt() ?? 2,
  order: (json['order'] as num?)?.toInt() ?? 0,
  recurrence: json['recurrence'] == null
      ? null
      : RecurrenceRule.fromJson(json['recurrence'] as Map<String, dynamic>),
  subtasks:
      (json['subtasks'] as List<dynamic>?)
          ?.map((e) => Subtask.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  scheduledStart: const NullableTimestampConverter().fromJson(
    json['scheduledStart'],
  ),
  estimatedMinutes: (json['estimatedMinutes'] as num?)?.toInt(),
  dueDate: const NullableTimestampConverter().fromJson(json['dueDate']),
  status:
      $enumDecodeNullable(_$TaskStatusEnumMap, json['status']) ??
      TaskStatus.pending,
  createdVia:
      $enumDecodeNullable(_$CreatedViaEnumMap, json['createdVia']) ??
      CreatedVia.manual,
  rawTranscriptRef: json['rawTranscriptRef'] as String?,
  createdAt: const TimestampConverter().fromJson(json['createdAt'] as Object),
  completedAt: const NullableTimestampConverter().fromJson(json['completedAt']),
);

Map<String, dynamic> _$TaskToJson(_Task instance) => <String, dynamic>{
  'title': instance.title,
  'notes': instance.notes,
  'category': instance.category,
  'priority': instance.priority,
  'order': instance.order,
  'recurrence': instance.recurrence,
  'subtasks': instance.subtasks,
  'scheduledStart': const NullableTimestampConverter().toJson(
    instance.scheduledStart,
  ),
  'estimatedMinutes': instance.estimatedMinutes,
  'dueDate': const NullableTimestampConverter().toJson(instance.dueDate),
  'status': _$TaskStatusEnumMap[instance.status]!,
  'createdVia': _$CreatedViaEnumMap[instance.createdVia]!,
  'rawTranscriptRef': instance.rawTranscriptRef,
  'createdAt': const TimestampConverter().toJson(instance.createdAt),
  'completedAt': const NullableTimestampConverter().toJson(
    instance.completedAt,
  ),
};

const _$TaskStatusEnumMap = {
  TaskStatus.pending: 'pending',
  TaskStatus.inProgress: 'inProgress',
  TaskStatus.done: 'done',
};

const _$CreatedViaEnumMap = {
  CreatedVia.voice: 'voice',
  CreatedVia.manual: 'manual',
};
