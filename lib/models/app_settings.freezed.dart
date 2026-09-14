// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppSettings {

/// 'system' | 'light' | 'dark'
 String get themeMode;/// 'system' | 'en' | 'ar' — follows the device locale unless the user
/// picks a language explicitly.
 String get languageCode; int get reminderLeadMinutes;/// 24h time "HH:mm" for the daily morning briefing.
 String get morningBriefingTime; bool get motivationEnabled;/// Speak "I've organized N tasks for you" when the Review screen opens.
/// On by default, because that is how it has always behaved — but it is
/// unwelcome in a lecture or on a bus, and Arabic voice data is missing on
/// many budget phones, so it needs to be switchable.
 bool get spokenSummaryEnabled;/// Start recording the moment the voice screen is opened from a shortcut
/// — the Quick Settings tile, the home-screen widget, the morning briefing
/// or Google Assistant.
///
/// This is the point of the app: you wake up, you talk, nothing is tapped.
/// It is a setting because opening the recorder unprompted is exactly wrong
/// if you are in a lecture. Off means those entry points still jump
/// straight to the voice screen, they just wait for you to tap.
 bool get autoStartRecording; bool get morningBriefingEnabled; bool get remindersEnabled; Map<String, String> get routines;
/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppSettingsCopyWith<AppSettings> get copyWith => _$AppSettingsCopyWithImpl<AppSettings>(this as AppSettings, _$identity);

  /// Serializes this AppSettings to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppSettings&&(identical(other.themeMode, themeMode) || other.themeMode == themeMode)&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode)&&(identical(other.reminderLeadMinutes, reminderLeadMinutes) || other.reminderLeadMinutes == reminderLeadMinutes)&&(identical(other.morningBriefingTime, morningBriefingTime) || other.morningBriefingTime == morningBriefingTime)&&(identical(other.motivationEnabled, motivationEnabled) || other.motivationEnabled == motivationEnabled)&&(identical(other.spokenSummaryEnabled, spokenSummaryEnabled) || other.spokenSummaryEnabled == spokenSummaryEnabled)&&(identical(other.autoStartRecording, autoStartRecording) || other.autoStartRecording == autoStartRecording)&&(identical(other.morningBriefingEnabled, morningBriefingEnabled) || other.morningBriefingEnabled == morningBriefingEnabled)&&(identical(other.remindersEnabled, remindersEnabled) || other.remindersEnabled == remindersEnabled)&&const DeepCollectionEquality().equals(other.routines, routines));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,themeMode,languageCode,reminderLeadMinutes,morningBriefingTime,motivationEnabled,spokenSummaryEnabled,autoStartRecording,morningBriefingEnabled,remindersEnabled,const DeepCollectionEquality().hash(routines));

@override
String toString() {
  return 'AppSettings(themeMode: $themeMode, languageCode: $languageCode, reminderLeadMinutes: $reminderLeadMinutes, morningBriefingTime: $morningBriefingTime, motivationEnabled: $motivationEnabled, spokenSummaryEnabled: $spokenSummaryEnabled, autoStartRecording: $autoStartRecording, morningBriefingEnabled: $morningBriefingEnabled, remindersEnabled: $remindersEnabled, routines: $routines)';
}


}

/// @nodoc
abstract mixin class $AppSettingsCopyWith<$Res>  {
  factory $AppSettingsCopyWith(AppSettings value, $Res Function(AppSettings) _then) = _$AppSettingsCopyWithImpl;
@useResult
$Res call({
 String themeMode, String languageCode, int reminderLeadMinutes, String morningBriefingTime, bool motivationEnabled, bool spokenSummaryEnabled, bool autoStartRecording, bool morningBriefingEnabled, bool remindersEnabled, Map<String, String> routines
});




}
/// @nodoc
class _$AppSettingsCopyWithImpl<$Res>
    implements $AppSettingsCopyWith<$Res> {
  _$AppSettingsCopyWithImpl(this._self, this._then);

  final AppSettings _self;
  final $Res Function(AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? themeMode = null,Object? languageCode = null,Object? reminderLeadMinutes = null,Object? morningBriefingTime = null,Object? motivationEnabled = null,Object? spokenSummaryEnabled = null,Object? autoStartRecording = null,Object? morningBriefingEnabled = null,Object? remindersEnabled = null,Object? routines = null,}) {
  return _then(_self.copyWith(
themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as String,languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,reminderLeadMinutes: null == reminderLeadMinutes ? _self.reminderLeadMinutes : reminderLeadMinutes // ignore: cast_nullable_to_non_nullable
as int,morningBriefingTime: null == morningBriefingTime ? _self.morningBriefingTime : morningBriefingTime // ignore: cast_nullable_to_non_nullable
as String,motivationEnabled: null == motivationEnabled ? _self.motivationEnabled : motivationEnabled // ignore: cast_nullable_to_non_nullable
as bool,spokenSummaryEnabled: null == spokenSummaryEnabled ? _self.spokenSummaryEnabled : spokenSummaryEnabled // ignore: cast_nullable_to_non_nullable
as bool,autoStartRecording: null == autoStartRecording ? _self.autoStartRecording : autoStartRecording // ignore: cast_nullable_to_non_nullable
as bool,morningBriefingEnabled: null == morningBriefingEnabled ? _self.morningBriefingEnabled : morningBriefingEnabled // ignore: cast_nullable_to_non_nullable
as bool,remindersEnabled: null == remindersEnabled ? _self.remindersEnabled : remindersEnabled // ignore: cast_nullable_to_non_nullable
as bool,routines: null == routines ? _self.routines : routines // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}

}


/// Adds pattern-matching-related methods to [AppSettings].
extension AppSettingsPatterns on AppSettings {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppSettings value)  $default,){
final _that = this;
switch (_that) {
case _AppSettings():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppSettings value)?  $default,){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String themeMode,  String languageCode,  int reminderLeadMinutes,  String morningBriefingTime,  bool motivationEnabled,  bool spokenSummaryEnabled,  bool autoStartRecording,  bool morningBriefingEnabled,  bool remindersEnabled,  Map<String, String> routines)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.themeMode,_that.languageCode,_that.reminderLeadMinutes,_that.morningBriefingTime,_that.motivationEnabled,_that.spokenSummaryEnabled,_that.autoStartRecording,_that.morningBriefingEnabled,_that.remindersEnabled,_that.routines);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String themeMode,  String languageCode,  int reminderLeadMinutes,  String morningBriefingTime,  bool motivationEnabled,  bool spokenSummaryEnabled,  bool autoStartRecording,  bool morningBriefingEnabled,  bool remindersEnabled,  Map<String, String> routines)  $default,) {final _that = this;
switch (_that) {
case _AppSettings():
return $default(_that.themeMode,_that.languageCode,_that.reminderLeadMinutes,_that.morningBriefingTime,_that.motivationEnabled,_that.spokenSummaryEnabled,_that.autoStartRecording,_that.morningBriefingEnabled,_that.remindersEnabled,_that.routines);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String themeMode,  String languageCode,  int reminderLeadMinutes,  String morningBriefingTime,  bool motivationEnabled,  bool spokenSummaryEnabled,  bool autoStartRecording,  bool morningBriefingEnabled,  bool remindersEnabled,  Map<String, String> routines)?  $default,) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.themeMode,_that.languageCode,_that.reminderLeadMinutes,_that.morningBriefingTime,_that.motivationEnabled,_that.spokenSummaryEnabled,_that.autoStartRecording,_that.morningBriefingEnabled,_that.remindersEnabled,_that.routines);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppSettings implements AppSettings {
  const _AppSettings({this.themeMode = 'system', this.languageCode = 'system', this.reminderLeadMinutes = 15, this.morningBriefingTime = '07:30', this.motivationEnabled = true, this.spokenSummaryEnabled = true, this.autoStartRecording = true, this.morningBriefingEnabled = true, this.remindersEnabled = true, final  Map<String, String> routines = const {}}): _routines = routines;
  factory _AppSettings.fromJson(Map<String, dynamic> json) => _$AppSettingsFromJson(json);

/// 'system' | 'light' | 'dark'
@override@JsonKey() final  String themeMode;
/// 'system' | 'en' | 'ar' — follows the device locale unless the user
/// picks a language explicitly.
@override@JsonKey() final  String languageCode;
@override@JsonKey() final  int reminderLeadMinutes;
/// 24h time "HH:mm" for the daily morning briefing.
@override@JsonKey() final  String morningBriefingTime;
@override@JsonKey() final  bool motivationEnabled;
/// Speak "I've organized N tasks for you" when the Review screen opens.
/// On by default, because that is how it has always behaved — but it is
/// unwelcome in a lecture or on a bus, and Arabic voice data is missing on
/// many budget phones, so it needs to be switchable.
@override@JsonKey() final  bool spokenSummaryEnabled;
/// Start recording the moment the voice screen is opened from a shortcut
/// — the Quick Settings tile, the home-screen widget, the morning briefing
/// or Google Assistant.
///
/// This is the point of the app: you wake up, you talk, nothing is tapped.
/// It is a setting because opening the recorder unprompted is exactly wrong
/// if you are in a lecture. Off means those entry points still jump
/// straight to the voice screen, they just wait for you to tap.
@override@JsonKey() final  bool autoStartRecording;
@override@JsonKey() final  bool morningBriefingEnabled;
@override@JsonKey() final  bool remindersEnabled;
 final  Map<String, String> _routines;
@override@JsonKey() Map<String, String> get routines {
  if (_routines is EqualUnmodifiableMapView) return _routines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_routines);
}


/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppSettingsCopyWith<_AppSettings> get copyWith => __$AppSettingsCopyWithImpl<_AppSettings>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppSettingsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppSettings&&(identical(other.themeMode, themeMode) || other.themeMode == themeMode)&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode)&&(identical(other.reminderLeadMinutes, reminderLeadMinutes) || other.reminderLeadMinutes == reminderLeadMinutes)&&(identical(other.morningBriefingTime, morningBriefingTime) || other.morningBriefingTime == morningBriefingTime)&&(identical(other.motivationEnabled, motivationEnabled) || other.motivationEnabled == motivationEnabled)&&(identical(other.spokenSummaryEnabled, spokenSummaryEnabled) || other.spokenSummaryEnabled == spokenSummaryEnabled)&&(identical(other.autoStartRecording, autoStartRecording) || other.autoStartRecording == autoStartRecording)&&(identical(other.morningBriefingEnabled, morningBriefingEnabled) || other.morningBriefingEnabled == morningBriefingEnabled)&&(identical(other.remindersEnabled, remindersEnabled) || other.remindersEnabled == remindersEnabled)&&const DeepCollectionEquality().equals(other._routines, _routines));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,themeMode,languageCode,reminderLeadMinutes,morningBriefingTime,motivationEnabled,spokenSummaryEnabled,autoStartRecording,morningBriefingEnabled,remindersEnabled,const DeepCollectionEquality().hash(_routines));

@override
String toString() {
  return 'AppSettings(themeMode: $themeMode, languageCode: $languageCode, reminderLeadMinutes: $reminderLeadMinutes, morningBriefingTime: $morningBriefingTime, motivationEnabled: $motivationEnabled, spokenSummaryEnabled: $spokenSummaryEnabled, autoStartRecording: $autoStartRecording, morningBriefingEnabled: $morningBriefingEnabled, remindersEnabled: $remindersEnabled, routines: $routines)';
}


}

/// @nodoc
abstract mixin class _$AppSettingsCopyWith<$Res> implements $AppSettingsCopyWith<$Res> {
  factory _$AppSettingsCopyWith(_AppSettings value, $Res Function(_AppSettings) _then) = __$AppSettingsCopyWithImpl;
@override @useResult
$Res call({
 String themeMode, String languageCode, int reminderLeadMinutes, String morningBriefingTime, bool motivationEnabled, bool spokenSummaryEnabled, bool autoStartRecording, bool morningBriefingEnabled, bool remindersEnabled, Map<String, String> routines
});




}
/// @nodoc
class __$AppSettingsCopyWithImpl<$Res>
    implements _$AppSettingsCopyWith<$Res> {
  __$AppSettingsCopyWithImpl(this._self, this._then);

  final _AppSettings _self;
  final $Res Function(_AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? themeMode = null,Object? languageCode = null,Object? reminderLeadMinutes = null,Object? morningBriefingTime = null,Object? motivationEnabled = null,Object? spokenSummaryEnabled = null,Object? autoStartRecording = null,Object? morningBriefingEnabled = null,Object? remindersEnabled = null,Object? routines = null,}) {
  return _then(_AppSettings(
themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as String,languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,reminderLeadMinutes: null == reminderLeadMinutes ? _self.reminderLeadMinutes : reminderLeadMinutes // ignore: cast_nullable_to_non_nullable
as int,morningBriefingTime: null == morningBriefingTime ? _self.morningBriefingTime : morningBriefingTime // ignore: cast_nullable_to_non_nullable
as String,motivationEnabled: null == motivationEnabled ? _self.motivationEnabled : motivationEnabled // ignore: cast_nullable_to_non_nullable
as bool,spokenSummaryEnabled: null == spokenSummaryEnabled ? _self.spokenSummaryEnabled : spokenSummaryEnabled // ignore: cast_nullable_to_non_nullable
as bool,autoStartRecording: null == autoStartRecording ? _self.autoStartRecording : autoStartRecording // ignore: cast_nullable_to_non_nullable
as bool,morningBriefingEnabled: null == morningBriefingEnabled ? _self.morningBriefingEnabled : morningBriefingEnabled // ignore: cast_nullable_to_non_nullable
as bool,remindersEnabled: null == remindersEnabled ? _self.remindersEnabled : remindersEnabled // ignore: cast_nullable_to_non_nullable
as bool,routines: null == routines ? _self._routines : routines // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}


}

// dart format on
