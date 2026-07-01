import 'package:freezed_annotation/freezed_annotation.dart';

import '../core/converters/timestamp_converter.dart';

part 'user_profile.freezed.dart';
part 'user_profile.g.dart';

/// Per-user profile data including streak tracking.
@freezed
abstract class UserProfile with _$UserProfile {
  const factory UserProfile({
    @JsonKey(includeFromJson: false, includeToJson: false)
    @Default('')
    String uid,
    @Default('') String name,
    @Default('') String email,
    @TimestampConverter() required DateTime createdAt,
    @Default('UTC') String timezone,
    @Default(0) int currentStreak,
    @Default(0) int longestStreak,
    @NullableTimestampConverter() DateTime? lastCompletedDate,
  }) = _UserProfile;

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);
}
