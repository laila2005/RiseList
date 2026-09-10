import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../core/app_config.dart';
import '../features/paywall/paywall.dart';
import 'firebase_providers.dart';

/// The user's AI allowance for today.
///
/// [usedSeconds] comes from the server's own counter, so the client can
/// misreport it to itself but never inflate it. This is a *display* value —
/// the server re-checks the real thing on every call.
class AiQuota {
  const AiQuota({
    required this.usedSeconds,
    required this.limitSeconds,
    required this.unlimited,
  });

  final int usedSeconds;
  final int limitSeconds;
  final bool unlimited;

  int get remainingSeconds => unlimited
      ? limitSeconds
      : (limitSeconds - usedSeconds).clamp(0, limitSeconds);

  bool get exhausted => !unlimited && remainingSeconds <= 0;

  int get remainingMinutes => (remainingSeconds / 60).floor();

  double get fractionUsed =>
      limitSeconds == 0 ? 0 : (usedSeconds / limitSeconds).clamp(0, 1).toDouble();
}

/// Today's date in the *device's* local zone, matching the key the server
/// meters against so the allowance rolls over at the user's midnight.
String localDayKey([DateTime? at]) {
  final d = at ?? DateTime.now();
  return '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

/// Today's AI allowance, read from the backend.
///
/// A `FutureProvider` rather than a stream: the counter lives in the val's
/// SQLite, not Firestore, so there is nothing to subscribe to. Invalidate it
/// after a successful AI call to refresh the meter.
///
/// Failures resolve to a full allowance rather than an error — a meter that
/// cannot load must not be what blocks someone from using the app, and the
/// server enforces the real limit regardless.
final aiQuotaProvider = FutureProvider<AiQuota>((ref) async {
  final isPro = ref.watch(isProProvider);
  final auth = ref.watch(firebaseAuthProvider);
  final user = auth.currentUser;

  final limit = isPro
      ? kProDailyAiSeconds
      : (user?.isAnonymous ?? false)
          ? kAnonDailyAiSeconds
          : kFreeDailyAiSeconds;

  final fallback =
      AiQuota(usedSeconds: 0, limitSeconds: limit, unlimited: isPro);

  if (user == null || !AppConfig.isAiConfigured) return fallback;

  try {
    final token = await user.getIdToken();
    if (token == null) return fallback;

    final resp = await http
        .post(
          Uri.parse('${AppConfig.aiEndpoint}/quota'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({'localDay': localDayKey()}),
        )
        .timeout(const Duration(seconds: 10));

    if (resp.statusCode != 200) return fallback;
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    final used = (data['usedSeconds'] as num?)?.toInt() ?? 0;
    return AiQuota(
      usedSeconds: used < 0 ? 0 : used,
      limitSeconds: (data['limitSeconds'] as num?)?.toInt() ?? limit,
      unlimited: isPro,
    );
  } catch (_) {
    return fallback;
  }
});

/// Erases the caller's usage counters on the server, for account deletion.
///
/// The counters live in the backend's own SQLite rather than Firestore, so
/// `deleteAllUserData` cannot reach them and an account deletion would
/// otherwise leave rows keyed to the user behind.
///
/// Best effort by design: it returns false rather than throwing. Deleting the
/// account is the thing the user actually asked for, and a network failure
/// here must not abort it — the server's 30-day retention sweep removes the
/// rows regardless, which is the window the privacy policy commits to.
Future<bool> purgeServerUsageCounters(User? user) async {
  if (user == null || !AppConfig.isAiConfigured) return false;
  try {
    final token = await user.getIdToken();
    if (token == null) return false;
    final resp = await http
        .post(
          Uri.parse('${AppConfig.aiEndpoint}/purge'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: '{}',
        )
        .timeout(const Duration(seconds: 10));
    return resp.statusCode == 200;
  } catch (_) {
    return false;
  }
}
