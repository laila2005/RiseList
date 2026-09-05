/// Build-time configuration.
///
/// There is deliberately **no default and no token here**. The previous
/// version hardcoded a live endpoint URL and a shared bearer secret as
/// `String.fromEnvironment` defaults, so both shipped inside every APK and
/// were identical for every install. Callers now authenticate with their own
/// Firebase ID token, so there is no shared secret left to leak — and the
/// endpoint must be supplied at build time:
///
///   flutter build appbundle --release --dart-define-from-file=config/prod.json
class AppConfig {
  AppConfig._();

  /// The Val Town endpoint. Empty in a build that forgot to pass it.
  static const String aiEndpoint = String.fromEnvironment('AI_ENDPOINT');

  /// Build channel, surfaced in crash reports.
  static const String buildChannel =
      String.fromEnvironment('BUILD_CHANNEL', defaultValue: 'dev');

  /// True only for a syntactically valid https endpoint. A release build
  /// without one degrades gracefully — every AI affordance disables itself
  /// rather than throwing at the user.
  static bool get isAiConfigured =>
      aiEndpoint.isNotEmpty &&
      (Uri.tryParse(aiEndpoint)?.isScheme('https') ?? false);
}
