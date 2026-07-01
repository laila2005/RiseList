// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserProfile _$UserProfileFromJson(Map<String, dynamic> json) => _UserProfile(
  name: json['name'] as String? ?? '',
  email: json['email'] as String? ?? '',
  createdAt: const TimestampConverter().fromJson(json['createdAt'] as Object),
  timezone: json['timezone'] as String? ?? 'UTC',
  currentStreak: (json['currentStreak'] as num?)?.toInt() ?? 0,
  longestStreak: (json['longestStreak'] as num?)?.toInt() ?? 0,
  lastCompletedDate: const NullableTimestampConverter().fromJson(
    json['lastCompletedDate'],
  ),
);

Map<String, dynamic> _$UserProfileToJson(_UserProfile instance) =>
    <String, dynamic>{
      'name': instance.name,
      'email': instance.email,
      'createdAt': const TimestampConverter().toJson(instance.createdAt),
      'timezone': instance.timezone,
      'currentStreak': instance.currentStreak,
      'longestStreak': instance.longestStreak,
      'lastCompletedDate': const NullableTimestampConverter().toJson(
        instance.lastCompletedDate,
      ),
    };
