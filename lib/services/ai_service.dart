import 'dart:async';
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

  /// Breaks down a complex task into 3-5 actionable subtasks using the existing parse endpoint.
  Future<List<String>> breakDownTask(String title) async {
    final transcript = 'I am a user. Please break down my task into 3 to 5 small, actionable subtasks. My task is: "$title". '
        'You MUST return exactly ONE task with the title "$title". YOU MUST FILL ITS "subtasks" ARRAY with 3 to 5 strings. '
        'THIS IS CRITICAL. DO NOT put the subtasks in the notes field. DO NOT return an empty subtasks array.';
    
    final drafts = await parseTranscript(
      transcript: transcript,
      categories: ['Personal'],
    );
    
    if (drafts.isNotEmpty && drafts.first.subtasks.isNotEmpty) {
      return drafts.first.subtasks;
    }
    return [];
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

    final uri = Uri.parse(AppConfig.aiEndpoint);
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${AppConfig.aiToken}',
    };
    final encoded = jsonEncode(payload);

    // One automatic retry on transient failures (timeout, network drop, 5xx) —
    // the difference between a lost morning brain-dump and a smooth one.
    http.Response? resp;
    Object? lastError;
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final r =
            await _client.post(uri, headers: headers, body: encoded).timeout(timeout);
        if (r.statusCode >= 500 && attempt == 0) {
          await Future<void>.delayed(const Duration(seconds: 2));
          continue;
        }
        resp = r;
        break;
      } on TimeoutException catch (e) {
        lastError = e;
      } on http.ClientException catch (e) {
        lastError = e;
      } catch (e) {
        lastError = e;
      }
      if (attempt == 0) await Future<void>.delayed(const Duration(seconds: 2));
    }

    if (resp == null) {
      throw Exception('NETWORK_ERROR: $lastError');
    }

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
