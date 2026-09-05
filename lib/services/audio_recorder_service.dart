import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

/// The container/codec a capture is recorded in.
///
/// Gemini bills audio at ~32 tokens per second of *duration*, regardless of
/// codec — so a compressed format costs exactly the same to parse while
/// uploading a fraction of the bytes. An 8-minute capture is ~15.4 MB as
/// 16 kHz mono WAV but ~1.9 MB as 32 kbps AAC.
class RecordingFormat {
  const RecordingFormat({
    required this.encoder,
    required this.extension,
    required this.mimeType,
    required this.bitRate,
  });

  final AudioEncoder encoder;
  final String extension;

  /// Sent to the AI backend so Gemini knows how to decode the clip. Must be a
  /// type Gemini accepts: wav, mp3, aiff, aac, ogg or flac.
  final String mimeType;

  /// Ignored by uncompressed encoders.
  final int bitRate;

  /// AAC-LC — supported on every Android version we ship to (minSdk 23),
  /// unlike Opus/OGG which needs API 29+.
  static const aac = RecordingFormat(
    encoder: AudioEncoder.aacLc,
    extension: 'm4a',
    mimeType: 'audio/aac',
    bitRate: 32000,
  );

  /// Uncompressed fallback. Only use if a device rejects [aac] — it uploads
  /// roughly 8x more data for identical transcription quality.
  static const wav = RecordingFormat(
    encoder: AudioEncoder.wav,
    extension: 'wav',
    mimeType: 'audio/wav',
    bitRate: 0,
  );
}

/// A finished capture: the file on disk plus everything the AI backend needs
/// to describe it. The bytes are deliberately *not* loaded here — callers
/// stream the file rather than holding it in memory.
class Recording {
  const Recording({
    required this.file,
    required this.mimeType,
    required this.duration,
  });

  final File file;
  final String mimeType;
  final Duration duration;

  Future<int> length() => file.length();
}

/// Records the user's spoken brain-dump. The clip goes to Gemini, which
/// auto-detects the language (English, Arabic, or a mix) and transcribes +
/// parses it into tasks in one call.
class AudioRecorderService {
  AudioRecorderService({this.format = RecordingFormat.aac});

  final RecordingFormat format;
  final AudioRecorder _recorder = AudioRecorder();

  String get mimeType => format.mimeType;

  DateTime? _startedAt;
  String? _currentPath;

  Future<bool> hasPermission() => _recorder.hasPermission();

  Future<void> start() async {
    final dir = await getTemporaryDirectory();
    // Unique per capture: the offline queue references clips by path, so a
    // fixed filename would let a new recording clobber a queued one.
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final path = '${dir.path}/voca_capture_$stamp.${format.extension}';
    await _recorder.start(
      RecordConfig(
        encoder: format.encoder,
        sampleRate: 16000,
        numChannels: 1,
        bitRate: format.bitRate,
      ),
      path: path,
    );
    _currentPath = path;
    _startedAt = DateTime.now();
  }

  /// Stops recording and returns the capture, or null if nothing was recorded.
  Future<Recording?> stop() async {
    final startedAt = _startedAt;
    final path = await _recorder.stop();
    _startedAt = null;
    _currentPath = null;
    if (path == null) return null;
    return Recording(
      file: File(path),
      mimeType: format.mimeType,
      duration: startedAt == null
          ? Duration.zero
          : DateTime.now().difference(startedAt),
    );
  }

  /// Aborts the capture and deletes the partial file.
  Future<void> cancel() async {
    final path = _currentPath;
    await _recorder.cancel();
    _startedAt = null;
    _currentPath = null;
    if (path != null) {
      try {
        final f = File(path);
        if (f.existsSync()) await f.delete();
      } catch (_) {
        // A leftover temp file is harmless; the OS clears the cache dir.
      }
    }
  }

  Future<void> dispose() => _recorder.dispose();
}

final audioRecorderServiceProvider = Provider<AudioRecorderService>((ref) {
  final service = AudioRecorderService();
  ref.onDispose(service.dispose);
  return service;
});
