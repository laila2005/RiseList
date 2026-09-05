import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../../services/ai_quota_service.dart';
import '../../services/ai_service.dart';
import '../../services/firebase_providers.dart';
import 'paywall.dart';

/// Why an AI action is unavailable.
enum AiGateReason {
  ok,

  /// No signed-in user (including anonymous). Nothing to meter against.
  signedOut,

  /// Today's allowance is spent — route to the paywall.
  quotaExhausted,

  /// The allowance hasn't loaded yet. Allow optimistically; the server
  /// re-checks anyway.
  loading,
}

/// Whether an AI action should be offered, and why not if it shouldn't.
///
/// This drives **affordance state only** — whether the mic is enabled, whether
/// the send button is greyed, what the meter reads. It is deliberately *not*
/// the security boundary: anything in the APK is bypassable, so every rule
/// here is enforced again inside the Cloud Function. Two mechanisms on
/// purpose — this one can be stale, the server one cannot be skipped.
class AiGate {
  const AiGate({
    required this.allowed,
    required this.reason,
    required this.remainingSeconds,
    required this.unlimited,
  });

  final bool allowed;
  final AiGateReason reason;
  final int remainingSeconds;
  final bool unlimited;

  int get remainingMinutes => (remainingSeconds / 60).floor();

  /// Short line for a disabled control's tooltip or subtitle.
  String? blockedMessage(L l) {
    switch (reason) {
      case AiGateReason.signedOut:
        return l.gateSignIn;
      case AiGateReason.quotaExhausted:
        return l.gateQuotaSpent;
      case AiGateReason.ok:
      case AiGateReason.loading:
        return null;
    }
  }
}

final aiGateProvider = Provider<AiGate>((ref) {
  final uid = ref.watch(currentUidProvider);
  final unlimited = ref.watch(unlimitedAiProvider);

  if (uid == null) {
    return const AiGate(
      allowed: false,
      reason: AiGateReason.signedOut,
      remainingSeconds: 0,
      unlimited: false,
    );
  }

  final quota = ref.watch(aiQuotaProvider);

  return quota.when(
    // Don't punish the user for a slow read — the server is the real gate.
    loading: () => AiGate(
      allowed: true,
      reason: AiGateReason.loading,
      remainingSeconds: unlimited ? kProDailyAiSeconds : kFreeDailyAiSeconds,
      unlimited: unlimited,
    ),
    error: (_, _) => AiGate(
      allowed: true,
      reason: AiGateReason.loading,
      remainingSeconds: unlimited ? kProDailyAiSeconds : kFreeDailyAiSeconds,
      unlimited: unlimited,
    ),
    data: (q) => AiGate(
      allowed: q.unlimited || !q.exhausted,
      reason: (q.unlimited || !q.exhausted)
          ? AiGateReason.ok
          : AiGateReason.quotaExhausted,
      remainingSeconds: q.remainingSeconds,
      unlimited: q.unlimited,
    ),
  );
});

/// Runs an AI action behind the gate.
///
/// Every AI entry point should go through this rather than calling
/// [AiService] directly, so refusal behaves the same everywhere: a spent
/// allowance opens the paywall, and any other failure surfaces a sentence the
/// user can act on instead of a raw exception.
///
/// Returns `null` when the action was refused or failed, so callers only have
/// to handle the success path.
Future<T?> runGatedAi<T>(
  BuildContext context,
  WidgetRef ref,
  Future<T> Function() action,
) async {
  final gate = ref.read(aiGateProvider);
  if (!gate.allowed) {
    if (gate.reason == AiGateReason.quotaExhausted) {
      context.push('/paywall');
    } else {
      final msg = gate.blockedMessage(L.of(context));
      if (msg != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(msg)));
      }
    }
    return null;
  }

  try {
    final result = await action();
    // The allowance just changed server-side; refresh the meter.
    ref.invalidate(aiQuotaProvider);
    return result;
  } on AiException catch (e) {
    if (!context.mounted) return null;
    // The server is the real gate — it can refuse even when the cached
    // allowance said otherwise.
    if (e.code == AiErrorCode.quotaExceeded) {
      context.push('/paywall');
      return null;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(shortAiMessage(e, L.of(context)))));
    return null;
  } catch (_) {
    if (!context.mounted) return null;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(L.of(context).errorGeneric)),
    );
    return null;
  }
}

/// One-line version of an AI failure, for snackbars.
String shortAiMessage(AiException e, L l) {
  switch (e.code) {
    case AiErrorCode.serviceBudget:
      return l.errorDailyLimit;
    case AiErrorCode.burstLimit:
      return l.errorBurst;
    case AiErrorCode.outputTruncated:
      return l.errorTruncated;
    case AiErrorCode.payloadTooLarge:
      return l.errorTooLong;
    case AiErrorCode.authRequired:
      return l.errorSignIn;
    case AiErrorCode.network:
      return l.errorGeneric;
    case AiErrorCode.upstream:
      return l.errorBusy;
    case AiErrorCode.notConfigured:
      return l.errorUnavailable;
    default:
      return l.errorGeneric;
  }
}
