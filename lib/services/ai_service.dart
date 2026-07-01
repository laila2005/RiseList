import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../core/app_config.dart';
import '../models/parsed_task_draft.dart';
import '../providers/app_providers.dart';

/// Calls the Val Town endpoint which runs Gemini to turn a raw transcript
/// into structured task drafts. The Gemini API key lives only on the server.
class AiService {
  AiService({this.customGeminiKey, http.Client? client}) : _client = client ?? http.Client();

  final String? customGeminiKey;
  final http.Client _client;

  /// Parses an already-transcribed string (manual / fallback entry).
  Future<List<ParsedTaskDraft>> parseTranscript({
    required String transcript,
    required List<String> categories,
    Map<String, String>? routines,
    bool highAccuracy = false,
  }) {
    final context = <String, dynamic>{
      if (routines != null && routines.isNotEmpty) 'routines': routines,
    };
    return _post({
      'transcript': transcript,
      'categories': categories,
      'now': DateTime.now().toIso8601String(),
      'timezoneOffsetMinutes': DateTime.now().timeZoneOffset.inMinutes,
      'highAccuracy': highAccuracy,
      if (context.isNotEmpty) 'context': context,
    });
  }

  /// Sends a recorded audio clip. Gemini auto-detects the spoken language
  /// (English, Arabic, or a mix), transcribes it, and returns task drafts.
  ///
  /// [userName] and [recentTitles] give Gemini light personal context so it can
  /// disambiguate names and reuse the user's own wording.
  Future<List<ParsedTaskDraft>> parseAudio({
    required String base64Audio,
    required String mimeType,
    required List<String> categories,
    String? userName,
    List<String> recentTitles = const [],
    Map<String, String>? routines,
    bool planWeek = false,
  }) {
    final context = <String, dynamic>{
      if (userName != null && userName.trim().isNotEmpty) 'name': userName.trim(),
      if (recentTitles.isNotEmpty) 'recentTitles': recentTitles,
      if (routines != null && routines.isNotEmpty) 'routines': routines,
      if (planWeek) 'planWeek': planWeek,
    };
    return _post(
      {
        'audio': base64Audio,
        'audioMimeType': mimeType,
        'categories': categories,
        'now': DateTime.now().toIso8601String(),
        'timezoneOffsetMinutes': DateTime.now().timeZoneOffset.inMinutes,
        if (context.isNotEmpty) 'context': context,
      },
      timeout: const Duration(seconds: 120),
    );
  }

  /// Sends a list of pending tasks to Gemini to have them intelligently
  /// rescheduled across the upcoming days.
  Future<List<ParsedTaskDraft>> rescheduleTasks(List<Map<String, dynamic>> tasks) async {
    return _post(
      {
        'action': 'reschedule',
        'tasks': tasks,
        'now': DateTime.now().toIso8601String(),
      },
      timeout: const Duration(seconds: 120),
    );
  }

  Future<List<ParsedTaskDraft>> _post(
    Map<String, dynamic> payload, {
    Duration timeout = const Duration(seconds: 60),
  }) async {
    if (!AppConfig.isAiConfigured) {
      throw Exception(
        'AI endpoint not configured. Deploy valtown/parse_tasks.ts and set '
        'AI_ENDPOINT / AI_TOKEN in lib/core/app_config.dart.',
      );
    }

    if (customGeminiKey != null) {
      payload['customGeminiKey'] = customGeminiKey;
    }

    final resp = await _client
        .post(
          Uri.parse(AppConfig.aiEndpoint),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${AppConfig.aiToken}',
          },
          body: jsonEncode(payload),
        )
        .timeout(timeout);

    if (resp.statusCode != 200) {
      if (resp.body.contains('"status":429') || resp.body.contains('"status": 429')) {
        throw Exception('RATE_LIMIT_EXCEEDED');
      }
      throw Exception('AI request failed (${resp.statusCode}): ${resp.body}');
    }

    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    final rawTasks = (data['tasks'] as List?) ?? const [];
    return rawTasks
        .map((e) => ParsedTaskDraft.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}

final aiServiceProvider = Provider<AiService>((ref) {
  final settings = ref.watch(settingsProvider);
  return AiService(customGeminiKey: settings.customGeminiKey);
});
