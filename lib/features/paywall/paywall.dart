import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/app_providers.dart';

/// Free users get this many AI voice-plans per day on the shared key.
/// Bringing your own key, or going Pro, removes the cap.
const int kFreeDailyAiLimit = 5;

/// Whether the user has an active Pro subscription.
///
/// Stubbed to `false` for now — replace the body with the real entitlement
/// check once RevenueCat (or Google Play Billing) is wired in. Everything else
/// already reads through this provider, so nothing else needs to change.
final isProProvider = Provider<bool>((ref) => false);

/// True when the user supplied their own Gemini key (free + unlimited).
final hasCustomKeyProvider = Provider<bool>((ref) {
  final key = ref.watch(settingsProvider).customGeminiKey;
  return key != null && key.trim().isNotEmpty;
});

/// Unlimited AI when the user is Pro or brought their own key.
final unlimitedAiProvider = Provider<bool>(
  (ref) => ref.watch(isProProvider) || ref.watch(hasCustomKeyProvider),
);
