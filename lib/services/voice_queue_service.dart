import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A voice recording captured while offline, waiting to be parsed once the
/// connection is back.
///
/// This stores the *path* to the clip on disk, never its bytes. An 8-minute
/// capture base64-encoded is ~20 MB, and SharedPreferences is an XML file that
/// is fully parsed into memory by every `getInstance()` call in the process —
/// so holding audio here cost ~20 MB on every cold start and made `enqueue`
/// quadratic in queue length.
class QueuedRecording {
  const QueuedRecording({
    required this.path,
    required this.mimeType,
    required this.categories,
    this.durationMs = 0,
  });

  /// Absolute path to the clip in the app's temporary directory.
  final String path;
  final String mimeType;
  final List<String> categories;

  /// Capture duration, used to reserve quota before upload.
  final int durationMs;

  File get file => File(path);

  bool get exists => file.existsSync();

  Map<String, dynamic> toJson() => {
        'path': path,
        'mimeType': mimeType,
        'categories': categories,
        'durationMs': durationMs,
      };

  factory QueuedRecording.fromJson(Map<String, dynamic> j) => QueuedRecording(
        path: j['path'] as String,
        mimeType: (j['mimeType'] as String?) ?? 'audio/aac',
        categories: (j['categories'] as List?)?.cast<String>() ?? const [],
        durationMs: (j['durationMs'] as num?)?.toInt() ?? 0,
      );
}

/// Persists offline recordings so a no-signal morning brain-dump is never lost.
///
/// The stored index is a few hundred bytes regardless of how much audio is
/// queued, so decoding it is cheap enough to do on the main isolate.
class VoiceQueueService {
  static const _key = 'voice_queue';

  /// Queued recordings whose files still exist. Entries whose clip has been
  /// swept from the temp directory are dropped, and the index is rewritten.
  Future<List<QueuedRecording>> pending() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return const [];

    List<QueuedRecording> items;
    try {
      items = (jsonDecode(raw) as List)
          .map((e) => QueuedRecording.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      // Corrupt index — better to lose the queue than to wedge the app.
      await prefs.remove(_key);
      return const [];
    }

    final alive = items.where((e) => e.exists).toList();
    if (alive.length != items.length) await _save(alive);
    return alive;
  }

  Future<int> count() async => (await pending()).length;

  Future<void> _save(List<QueuedRecording> items) async {
    final prefs = await SharedPreferences.getInstance();
    if (items.isEmpty) {
      await prefs.remove(_key);
      return;
    }
    await prefs.setString(
      _key,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> enqueue(QueuedRecording r) async {
    final items = List<QueuedRecording>.from(await pending());
    items.add(r);
    await _save(items);
  }

  /// Removes and returns the oldest queued recording (or null if empty).
  ///
  /// The caller owns the file from this point: on success it should call
  /// [discard], and on failure re-[enqueue] so nothing is lost.
  Future<QueuedRecording?> removeFirst() async {
    final items = List<QueuedRecording>.from(await pending());
    if (items.isEmpty) return null;
    final first = items.removeAt(0);
    await _save(items);
    return first;
  }

  /// Deletes a recording's file once it has been successfully parsed.
  Future<void> discard(QueuedRecording r) async {
    try {
      if (r.exists) await r.file.delete();
    } catch (_) {
      // The OS clears the temp directory eventually.
    }
  }
}

final voiceQueueServiceProvider =
    Provider<VoiceQueueService>((ref) => VoiceQueueService());
