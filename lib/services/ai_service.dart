import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import '../core/app_config.dart';
import '../models/parsed_task_draft.dart';
import 'firebase_providers.dart';

/// Why an AI request could not be completed.
enum AiErrorCode {
  /// Firebase isn't initialised — the app was built without config.
  notConfigured,

  /// No signed-in user. Anonymous sign-in counts as signed in.
  authRequired,

  /// The user's daily allowance is used up. Route to the paywall.
  quotaExceeded,

  /// Too many requests in a short window.
  burstLimit,

  /// The global daily service budget is exhausted, or Gemini rate-limited us.
  serviceBudget,

  /// The model hit its output ceiling, so the result is incomplete. The user
  /// should split a very long recording rather than retry it unchanged.
  outputTruncated,

  /// The recording or payload is larger than the backend accepts.
  payloadTooLarge,

  /// Nothing usable was sent.
  invalidInput,

  /// Offline or the request never reached the backend. Safe to queue.
  network,

  /// The backend reached Gemini but the call failed.
  upstream,

  unknown,
}

/// A failure from the AI backend, carrying a code the UI can branch on.
///
/// [toString] deliberately embeds the legacy sentinel strings
/// (`NETWORK_ERROR`, `RATE_LIMIT_EXCEEDED`) that screens still match on, so
/// call sites can migrate to [code] incrementally without breaking.
class AiException implements Exception {
  const AiException(this.code, {this.message, this.retryAfterSeconds});

  final AiErrorCode code;
  final String? message;
  final int? retryAfterSeconds;

  /// True when the request never reached the server, so it is worth queueing.
  bool get isQueueable => code == AiErrorCode.network;

  @override
  String toString() {
    switch (code) {
      case AiErrorCode.network:
        return 'NETWORK_ERROR: ${message ?? 'no connection'}';
      case AiErrorCode.serviceBudget:
        return 'RATE_LIMIT_EXCEEDED';
      case AiErrorCode.quotaExceeded:
        return 'QUOTA_EXCEEDED';
      case AiErrorCode.burstLimit:
        return 'BURST_LIMIT';
      case AiErrorCode.outputTruncated:
        return 'AI_OUTPUT_TRUNCATED';
      default:
        return 'AI_ERROR(${code.name}): ${message ?? ''}';
    }
  }
}

/// Fetches a short-lived Firebase ID token for the signed-in user.
typedef IdTokenFetcher = Future<String?> Function({bool forceRefresh});

/// Calls the Val Town endpoint, which runs Gemini to turn speech or text into
/// structured task drafts.
///
/// Every request carries the caller's own Firebase ID token rather than a
/// shared secret, so the server knows who is asking and meters them
/// individually. Nothing sensitive ships in the APK — the endpoint URL is
/// injected at build time and is not itself a credential.
class AiService {
  AiService({
    required IdTokenFetcher fetchIdToken,
    Uuid? uuid,
    http.Client? client,
  })  : _fetchIdToken = fetchIdToken,
        _uuid = uuid ?? const Uuid(),
        _client = client ?? http.Client();

  final IdTokenFetcher _fetchIdToken;
  final Uuid _uuid;
  final http.Client _client;

  /// Minimum gap between calls. Swallows double-taps locally so the user
  /// doesn't spend a round trip to be told about a burst limit.
  static const _minInterval = Duration(seconds: 3);
  static DateTime? _lastCallAt;

  /// Parses an already-transcribed string (typed quick-add).
  Future<List<ParsedTaskDraft>> parseTranscript({
    required String transcript,
    required List<String> categories,
    Map<String, String>? routines,
  }) {
    return _call(
      {
        'transcript': transcript,
        'categories': categories,
        if (routines != null && routines.isNotEmpty)
          'context': {'routines': routines},
      },
      timeout: const Duration(seconds: 60),
    );
  }

  /// Sends a recorded clip. Gemini auto-detects the spoken language (English,
  /// Arabic, or a mix), transcribes it, and returns task drafts.
  ///
  /// [userName] and [recentTitles] give Gemini light personal context so it
  /// can disambiguate names and reuse the user's own wording. [durationMs] is
  /// used server-side to reserve quota before the call.
  Future<List<ParsedTaskDraft>> parseAudio({
    required String base64Audio,
    required String mimeType,
    required List<String> categories,
    required int durationMs,
    String? userName,
    List<String> recentTitles = const [],
    Map<String, String>? routines,
    bool planWeek = false,
  }) {
    final context = <String, dynamic>{
      if (userName != null && userName.trim().isNotEmpty)
        'name': userName.trim(),
      if (recentTitles.isNotEmpty) 'recentTitles': recentTitles,
      if (routines != null && routines.isNotEmpty) 'routines': routines,
      if (planWeek) 'planWeek': planWeek,
    };
    return _call(
      {
        'audio': base64Audio,
        'audioMimeType': mimeType,
        'audioDurationMs': durationMs,
        'categories': categories,
        if (context.isNotEmpty) 'context': context,
      },
      timeout: const Duration(seconds: 180),
      // A timed-out audio call may well have succeeded server-side. Retrying
      // re-uploads the clip and risks billing it twice, so don't.
      retryOnTimeout: false,
    );
  }

  /// Has Gemini redistribute pending tasks across the coming days.
  Future<List<ParsedTaskDraft>> rescheduleTasks(
    List<Map<String, dynamic>> tasks,
  ) {
    return _call(
      {'action': 'reschedule', 'tasks': tasks},
      timeout: const Duration(seconds: 120),
    );
  }

  /// Breaks a complex task into 3–5 actionable subtasks.
  Future<List<String>> breakDownTask(String title) async {
    final drafts = await parseTranscript(
      transcript:
          'I am a user. Please break down my task into 3 to 5 small, actionable subtasks. '
          'My task is: "$title". You MUST return exactly ONE task with the title "$title". '
          'YOU MUST FILL ITS "subtasks" ARRAY with 3 to 5 strings. THIS IS CRITICAL. '
          'DO NOT put the subtasks in the notes field. DO NOT return an empty subtasks array.',
      categories: const ['Personal'],
    );
    if (drafts.isNotEmpty && drafts.first.subtasks.isNotEmpty) {
      return drafts.first.subtasks;
    }
    return const [];
  }

  Future<List<ParsedTaskDraft>> _call(
    Map<String, dynamic> payload, {
    required Duration timeout,
    bool retryOnTimeout = true,
  }) async {
    final now = DateTime.now();
    final last = _lastCallAt;
    if (last != null && now.difference(last) < _minInterval) {
      throw const AiException(
        AiErrorCode.burstLimit,
        message: 'Give it a second before trying again.',
        retryAfterSeconds: 3,
      );
    }
    _lastCallAt = now;

    // Stable across retries so the server can dedupe and never double-bill.
    final requestId = _uuid.v4();
    final body = <String, dynamic>{
      ...payload,
      'requestId': requestId,
      'now': now.toIso8601String(),
      'timezoneOffsetMinutes': now.timeZoneOffset.inMinutes,
      // Quota rolls over at the user's local midnight, not UTC. The server
      // clamps this to within a day of UTC today.
      'localDay': _localDay(now),
    };

    if (!AppConfig.isAiConfigured) {
      throw const AiException(AiErrorCode.notConfigured);
    }
    final uri = Uri.parse(AppConfig.aiEndpoint);

    Object? lastError;
    for (var attempt = 0; attempt < 2; attempt++) {
      // Re-fetch per attempt: a 401 on the first try is usually an expired
      // token, and forcing a refresh is the fix.
      final token = await _fetchIdToken(forceRefresh: attempt > 0);
      if (token == null) {
        throw const AiException(AiErrorCode.authRequired);
      }

      try {
        final resp = await _client
            .post(
              uri,
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $token',
              },
              body: jsonEncode(body),
            )
            .timeout(timeout);

        if (resp.statusCode == 200) {
          return _decode(jsonDecode(resp.body));
        }

        final mapped = _mapHttp(resp.statusCode, resp.body);
        // Only an expired token and a transient upstream are worth retrying.
        final retryable = mapped.code == AiErrorCode.authRequired ||
            mapped.code == AiErrorCode.upstream;
        if (attempt == 0 && retryable) {
          lastError = mapped;
          await Future<void>.delayed(const Duration(seconds: 2));
          continue;
        }
        throw mapped;
      } on TimeoutException catch (e) {
        lastError = e;
        if (attempt == 0 && retryOnTimeout) {
          await Future<void>.delayed(const Duration(seconds: 2));
          continue;
        }
        throw AiException(AiErrorCode.network, message: '$e');
      } on http.ClientException catch (e) {
        lastError = e;
        if (attempt == 0) {
          await Future<void>.delayed(const Duration(seconds: 2));
          continue;
        }
        throw AiException(AiErrorCode.network, message: '$e');
      }
    }
    throw AiException(AiErrorCode.network, message: '$lastError');
  }

  List<ParsedTaskDraft> _decode(dynamic data) {
    if (data is! Map) return const [];
    final raw = data['tasks'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((e) => ParsedTaskDraft.fromJson(
              e.map((k, v) => MapEntry(k.toString(), v)),
            ))
        .toList();
  }

  /// Maps the server's error envelope onto a code the UI can branch on.
  AiException _mapHttp(int status, String rawBody) {
    String code = '';
    String? message;
    int? retryAfter;
    try {
      final decoded = jsonDecode(rawBody);
      if (decoded is Map) {
        code = (decoded['error'] ?? '').toString();
        message = decoded['message']?.toString();
        retryAfter = (decoded['retryAfterSeconds'] as num?)?.toInt();
      }
    } catch (_) {
      // Non-JSON body — fall through to the status-code mapping below.
    }

    switch (code) {
      case 'AUTH_REQUIRED':
      case 'AUTH_EXPIRED':
      case 'AUTH_INVALID':
        return AiException(AiErrorCode.authRequired, message: message);
      case 'QUOTA_EXCEEDED':
        return AiException(AiErrorCode.quotaExceeded,
            message: message, retryAfterSeconds: retryAfter);
      case 'BURST_LIMIT':
        return AiException(AiErrorCode.burstLimit,
            message: message, retryAfterSeconds: retryAfter);
      case 'SERVICE_BUDGET_EXCEEDED':
      case 'RATE_LIMIT_EXCEEDED':
        return AiException(AiErrorCode.serviceBudget,
            message: message, retryAfterSeconds: retryAfter);
      case 'AI_OUTPUT_TRUNCATED':
        return AiException(AiErrorCode.outputTruncated, message: message);
      case 'PAYLOAD_TOO_LARGE':
        return AiException(AiErrorCode.payloadTooLarge, message: message);
      case 'INVALID_INPUT':
        return AiException(AiErrorCode.invalidInput, message: message);
      case 'DUPLICATE_REQUEST':
        // The first attempt is already in flight or done; not a user error.
        return AiException(AiErrorCode.upstream, message: message);
      case 'UPSTREAM_ERROR':
        return AiException(AiErrorCode.upstream, message: message);
    }

    if (status == 401) return const AiException(AiErrorCode.authRequired);
    if (status == 429) return const AiException(AiErrorCode.quotaExceeded);
    if (status >= 500) return AiException(AiErrorCode.upstream, message: message);
    return AiException(AiErrorCode.unknown, message: 'HTTP $status');
  }

  static String _localDay(DateTime now) =>
      '${now.year.toString().padLeft(4, '0')}-'
      '${now.month.toString().padLeft(2, '0')}-'
      '${now.day.toString().padLeft(2, '0')}';
}

final aiServiceProvider = Provider<AiService>((ref) {
  final auth = ref.watch(firebaseAuthProvider);
  return AiService(
    fetchIdToken: ({bool forceRefresh = false}) async =>
        auth.currentUser?.getIdToken(forceRefresh),
  );
});
