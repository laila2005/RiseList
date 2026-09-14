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

    /// Speak "I've organized N tasks for you" when the Review screen opens.
    /// On by default, because that is how it has always behaved — but it is
    /// unwelcome in a lecture or on a bus, and Arabic voice data is missing on
    /// many budget phones, so it needs to be switchable.
    @Default(true) bool spokenSummaryEnabled,

    /// Start recording the moment the voice screen is opened from a shortcut
    /// — the Quick Settings tile, the home-screen widget, the morning briefing
    /// or Google Assistant.
    ///
    /// This is the point of the app: you wake up, you talk, nothing is tapped.
    /// It is a setting because opening the recorder unprompted is exactly wrong
    /// if you are in a lecture. Off means those entry points still jump
    /// straight to the voice screen, they just wait for you to tap.
    @Default(true) bool autoStartRecording,
    @Default(true) bool morningBriefingEnabled,
    @Default(true) bool remindersEnabled,
    @Default({}) Map<String, String> routines,
  }) = _AppSettings;

  factory AppSettings.fromJson(Map<String, dynamic> json) =>
      _$AppSettingsFromJson(json);
}
