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
    // Nullable, and it has to be. Firestore writes this with
    // `FieldValue.serverTimestamp()`, and a pending server timestamp reads
    // back as null in the local snapshot until the server acknowledges the
    // write. With offline persistence on, that snapshot is emitted straight
    // away — so a brand-new user, or any user on a slow connection, hit a
    // `Null is not a subtype of Object` cast here, which put
    // `userProfileProvider` into an error state and threw while building the
    // home screen. A blank app on first launch.
    @NullableTimestampConverter() DateTime? createdAt,
    @Default('UTC') String timezone,
    @Default(0) int currentStreak,
    @Default(0) int longestStreak,
    @NullableTimestampConverter() DateTime? lastCompletedDate,
  }) = _UserProfile;

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);
}
