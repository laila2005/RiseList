/// App-level configuration for the AI voice-parsing backend.
///
/// The voice → tasks step is handled by a tiny free Val Town endpoint that
/// calls Google's Gemini API. After you deploy `valtown/parse_tasks.ts`,
/// paste its URL and your chosen shared token here (or pass them at build time
/// with --dart-define=AI_ENDPOINT=... --dart-define=AI_TOKEN=...).
class AppConfig {
  AppConfig._();

  /// The Val Town endpoint URL.
  static const String aiEndpoint = String.fromEnvironment(
    'AI_ENDPOINT',
    defaultValue:
        'https://lailamohamed--edf4d486730b11f1a4021607ee4eb77e.web.val.run',
  );

  /// Shared secret — must match the APP_TOKEN environment variable on the val.
  /// This just stops random people from spending your Gemini quota.
  static const String aiToken = String.fromEnvironment(
    'AI_TOKEN',
    defaultValue: 'voca-app-9fK2mQ7xR4tL8wZ',
  );

  static bool get isAiConfigured => !aiEndpoint.contains('REPLACE-WITH');
}
