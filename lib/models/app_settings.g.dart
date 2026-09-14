// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppSettings _$AppSettingsFromJson(Map<String, dynamic> json) => _AppSettings(
  themeMode: json['themeMode'] as String? ?? 'system',
  languageCode: json['languageCode'] as String? ?? 'system',
  reminderLeadMinutes: (json['reminderLeadMinutes'] as num?)?.toInt() ?? 15,
  morningBriefingTime: json['morningBriefingTime'] as String? ?? '07:30',
  motivationEnabled: json['motivationEnabled'] as bool? ?? true,
  spokenSummaryEnabled: json['spokenSummaryEnabled'] as bool? ?? true,
  autoStartRecording: json['autoStartRecording'] as bool? ?? true,
  morningBriefingEnabled: json['morningBriefingEnabled'] as bool? ?? true,
  remindersEnabled: json['remindersEnabled'] as bool? ?? true,
  routines:
      (json['routines'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as String),
      ) ??
      const {},
);

Map<String, dynamic> _$AppSettingsToJson(_AppSettings instance) =>
    <String, dynamic>{
      'themeMode': instance.themeMode,
      'languageCode': instance.languageCode,
      'reminderLeadMinutes': instance.reminderLeadMinutes,
      'morningBriefingTime': instance.morningBriefingTime,
      'motivationEnabled': instance.motivationEnabled,
      'spokenSummaryEnabled': instance.spokenSummaryEnabled,
      'autoStartRecording': instance.autoStartRecording,
      'morningBriefingEnabled': instance.morningBriefingEnabled,
      'remindersEnabled': instance.remindersEnabled,
      'routines': instance.routines,
    };
