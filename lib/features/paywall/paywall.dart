import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Daily AI allowance, in **audio seconds**.
///
/// Metered in seconds rather than call count because Gemini bills audio by
/// duration (~32 tokens/sec) — counting calls let one 8-minute note cost four
/// times a 2-minute one for the same credit. Text-only calls are charged a
/// seconds-equivalent server-side, so one unit covers every entry point.
///
/// These must stay in step with `TIER_SECONDS` in functions/src/quota.ts. The
/// server is the authority; these values only drive what the UI displays.
const int kAnonDailyAiSeconds = 180; // 3 min — enough to feel it, not to farm
const int kFreeDailyAiSeconds = 600; // 10 min
const int kProDailyAiSeconds = 3600; // 1 hour

/// Whether the user has an active Pro subscription.
///
/// Stubbed to `false` — replace the body with the real entitlement check once
/// Google Play Billing is wired in. Everything else reads through this
/// provider, so nothing else needs to change.
final isProProvider = Provider<bool>((ref) => false);

/// Pro users are not metered against a daily allowance.
final unlimitedAiProvider = Provider<bool>((ref) => ref.watch(isProProvider));
