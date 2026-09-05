import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_settings.freezed.dart';
part 'app_settings.g.dart';

/// User preferences, stored as a map field on the user document.
@freezed
abstract class AppSettings with _$AppSettings {
  const factory AppSettings({
    /// 'system' | 'light' | 'dark'
    @Default('system') String themeMode,

    /// 'system' | 'en' | 'ar' — follows the device locale unless the user
    /// picks a language explicitly.
    @Default('system') String languageCode,
    @Default(15) int reminderLeadMinutes,

    /// 24h time "HH:mm" for the daily morning briefing.
    @Default('07:30') String morningBriefingTime,
    @Default(true) bool motivationEnabled,
    @Default(true) bool morningBriefingEnabled,
    @Default(true) bool remindersEnabled,
    @Default({}) Map<String, String> routines,
  }) = _AppSettings;

  factory AppSettings.fromJson(Map<String, dynamic> json) =>
      _$AppSettingsFromJson(json);
}
