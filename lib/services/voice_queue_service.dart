import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A voice recording captured while offline, waiting to be parsed once the
/// connection is back.
class QueuedRecording {
  QueuedRecording({
    required this.audioBase64,
    required this.mimeType,
    required this.categories,
  });

  final String audioBase64;
  final String mimeType;
  final List<String> categories;

  Map<String, dynamic> toJson() => {
        'audio': audioBase64,
        'mimeType': mimeType,
        'categories': categories,
      };

  factory QueuedRecording.fromJson(Map<String, dynamic> j) => QueuedRecording(
        audioBase64: j['audio'] as String,
        mimeType: (j['mimeType'] as String?) ?? 'audio/wav',
        categories: (j['categories'] as List?)?.cast<String>() ?? const [],
      );
}

/// Persists offline recordings so a no-signal morning brain-dump is never lost.
class VoiceQueueService {
  static const _key = 'voice_queue';

  Future<List<QueuedRecording>> pending() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    final list = (jsonDecode(raw) as List)
        .map((e) => QueuedRecording.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    return list;
  }

  Future<int> count() async => (await pending()).length;

  Future<void> _save(List<QueuedRecording> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(items.map((e) => e.toJson()).toList()));
  }

  Future<void> enqueue(QueuedRecording r) async {
    final items = await pending();
    items.add(r);
    await _save(items);
  }

  /// Removes and returns the oldest queued recording (or null if empty).
  Future<QueuedRecording?> removeFirst() async {
    final items = await pending();
    if (items.isEmpty) return null;
    final first = items.removeAt(0);
    await _save(items);
    return first;
  }
}

final voiceQueueServiceProvider =
    Provider<VoiceQueueService>((ref) => VoiceQueueService());
