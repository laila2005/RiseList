import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/app_providers.dart';
import '../../services/ai_service.dart';
import '../../services/audio_recorder_service.dart';
import '../../services/voice_queue_service.dart';
import '../../widgets/mic_button.dart';
import '../paywall/ai_gate.dart';
import '../review/review_args.dart';

enum _Phase { idle, recording, processing, error }

class VoiceScreen extends ConsumerStatefulWidget {
  final bool autoStart;

  /// Opens straight into "this week" mode, for the launcher shortcut.
  final bool planWeek;
  const VoiceScreen({
    super.key,
    this.autoStart = false,
    this.planWeek = false,
  });

  @override
  ConsumerState<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends ConsumerState<VoiceScreen> {
  @override
  void initState() {
    super.initState();
    _planWeek = widget.planWeek;
    _refreshQueued();
    // The shortcut asked to start; the user's setting decides whether it does.
    // Opening a live microphone unprompted is exactly wrong in a lecture, so
    // this stays switchable even though it is the app's whole premise.
    if (widget.autoStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (ref.read(settingsProvider).autoStartRecording) _start();
      });
    }
  }
  static const _maxRecording = Duration(minutes: 8);

  _Phase _phase = _Phase.idle;
  String _error = '';
  Duration _elapsed = Duration.zero;
  Timer? _timer;
  bool _planWeek = false;
  int _queued = 0;

  Future<void> _refreshQueued() async {
    final n = await ref.read(voiceQueueServiceProvider).count();
    if (mounted) setState(() => _queued = n);
  }

  AudioRecorderService get _recorder => ref.read(audioRecorderServiceProvider);

  Future<void> _start() async {
    // Check the allowance up front. Refusing after the user has already spoken
    // for eight minutes is the worst possible moment to tell them.
    final gate = ref.read(aiGateProvider);
    if (!gate.allowed) {
      if (gate.reason == AiGateReason.quotaExhausted) {
        context.push('/paywall');
      } else {
        setState(() {
          _phase = _Phase.error;
          _error = gate.blockedMessage(L.of(context)) ?? L.of(context).errorUnavailable;
        });
      }
      return;
    }

    final granted = await _recorder.hasPermission();
    if (!granted) {
      setState(() {
        _phase = _Phase.error;
        _error = L.of(context).voiceErrorMic;
      });
      return;
    }
    await _recorder.start();
    setState(() {
      _phase = _Phase.recording;
      _error = '';
      _elapsed = Duration.zero;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _elapsed += const Duration(seconds: 1));
      // Safety cap: stay under the ~9 min transcription ceiling.
      if (_elapsed >= _maxRecording) _stopAndParse();
    });
  }

  Future<void> _stopAndParse() async {
    _timer?.cancel();
    final recording = await _recorder.stop();
    if (recording == null || _elapsed.inMilliseconds < 800) {
      if (recording != null) {
        try {
          await recording.file.delete();
        } catch (_) {}
      }
      setState(() => _phase = _Phase.idle);
      return;
    }
    final rawCats = (ref.read(categoriesProvider).value ?? const [])
        .map((c) => c.name)
        .toList();
    final cats = rawCats.isEmpty ? ['University', 'Work', 'Personal'] : rawCats;
    final profile = ref.read(userProfileProvider);
    final recentTitles = (ref.read(tasksProvider).value ?? const [])
        .map((t) => t.title)
        .take(20)
        .toList();

    // Show the spinner *before* reading and encoding the clip. Previously this
    // ran after, so the user tapped "finish" and the recording view simply
    // froze for the duration of the encode with no feedback.
    setState(() => _phase = _Phase.processing);

    final base64Audio = base64Encode(await recording.file.readAsBytes());
    try {
      final drafts = await ref.read(aiServiceProvider).parseAudio(
            base64Audio: base64Audio,
            mimeType: recording.mimeType,
            durationMs: _elapsed.inMilliseconds,
            categories: cats,
            userName: profile?.name,
            recentTitles: recentTitles,
            planWeek: _planWeek,
          );
      // Usage is metered server-side now — there is nothing to increment here.
      try {
        await recording.file.delete();
      } catch (_) {}
      if (!mounted) return;
      context.pushReplacement('/review', extra: ReviewArgs('', drafts));
    } catch (e) {
      final errorStr = e.toString();
      // Offline: don't lose the recording — queue it for when we reconnect.
      // The clip stays on disk; only its path is persisted.
      if (errorStr.contains('NETWORK_ERROR')) {
        await ref.read(voiceQueueServiceProvider).enqueue(QueuedRecording(
              path: recording.file.path,
              mimeType: recording.mimeType,
              categories: cats,
              durationMs: _elapsed.inMilliseconds,
            ));
        await _refreshQueued();
        if (!mounted) return;
        setState(() => _phase = _Phase.idle);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(L.of(context).voiceSavedOffline),
        ));
        return;
      }
      // Not recoverable by queueing — drop the clip so temp files don't pile up.
      try {
        await recording.file.delete();
      } catch (_) {}
      // Quota exhaustion is a paywall moment, not an error screen.
      if (e is AiException && e.code == AiErrorCode.quotaExceeded) {
        if (!mounted) return;
        setState(() => _phase = _Phase.idle);
        context.push('/paywall');
        return;
      }
      setState(() {
        _phase = _Phase.error;
        _error = _messageFor(e, errorStr);
      });
    }
  }

  /// Turns a failure into something the user can act on. Never surfaces a raw
  /// exception string.
  String _messageFor(Object e, String fallback) {
    final l = L.of(context);
    if (e is AiException) {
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
        case AiErrorCode.upstream:
          return l.errorBusy;
        case AiErrorCode.notConfigured:
          return l.errorUnavailable;
        default:
          return l.errorGeneric;
      }
    }
    return '${l.errorGeneric}\n\n$fallback';
  }

  /// Tries to submit the oldest queued (offline) recording. On success, routes
  /// to the review screen; if still offline, keeps it queued.
  Future<void> _flushQueue() async {
    final item = await ref.read(voiceQueueServiceProvider).removeFirst();
    await _refreshQueued();
    if (item == null) return;

    final profile = ref.read(userProfileProvider);
    final recentTitles = (ref.read(tasksProvider).value ?? const [])
        .map((t) => t.title)
        .take(20)
        .toList();

    setState(() => _phase = _Phase.processing);
    try {
      final base64Audio = base64Encode(await item.file.readAsBytes());
      final drafts = await ref.read(aiServiceProvider).parseAudio(
            base64Audio: base64Audio,
            mimeType: item.mimeType,
            durationMs: item.durationMs,
            categories: item.categories.isEmpty
                ? ['University', 'Work', 'Personal']
                : item.categories,
            userName: profile?.name,
            recentTitles: recentTitles,
          );
      await ref.read(voiceQueueServiceProvider).discard(item);
      if (!mounted) return;
      context.pushReplacement('/review', extra: ReviewArgs('', drafts));
    } catch (e) {
      // Still offline / failed — put it back so nothing is lost.
      await ref.read(voiceQueueServiceProvider).enqueue(item);
      await _refreshQueued();
      if (!mounted) return;
      setState(() => _phase = _Phase.idle);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(L.of(context).voiceStillOffline),
      ));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _recorder.cancel();
    super.dispose();
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/');
            }
          },
        ),
        title: Text(L.of(context).voiceTitle),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Expanded(child: _buildBody()),
            _buildControls(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    switch (_phase) {
      case _Phase.processing:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 24),
            Text(L.of(context).voiceProcessingTitle,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              L.of(context).voiceProcessingBody,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ],
        );
      case _Phase.error:
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded,
                  size: 56, color: AppColors.danger),
              const SizedBox(height: 16),
              Text(_error, textAlign: TextAlign.center),
            ],
          ),
        );
      case _Phase.recording:
      case _Phase.idle:
        final recording = _phase == _Phase.recording;
        return SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 24),
              if (recording)
                const _Waveform()
              else
                Icon(Icons.tips_and_updates_rounded,
                    size: 56, color: AppColors.primary.withValues(alpha: 0.7)),
              const SizedBox(height: 24),
              Text(
                recording
                    ? '${_fmt(_elapsed)} / ${_fmt(_maxRecording)}'
                    : L.of(context).voiceReady,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                recording
                    ? L.of(context).voiceListening
                    : L.of(context).voiceReadyBody,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 16),
              if (!recording)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    L.of(context).voiceLanguagePill,
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              if (!recording && _queued > 0) ...[
                const SizedBox(height: 14),
                InkWell(
                  onTap: _flushQueue,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: AppColors.warning.withValues(alpha: 0.5)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.cloud_off_rounded, size: 18),
                        const SizedBox(width: 8),
                        Text(L.of(context).voiceQueuedOffline(_queued),
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
    }
  }

  Widget _buildControls() {
    if (_phase == _Phase.processing) return const SizedBox.shrink();
    if (_phase == _Phase.error) {
      return FilledButton(
        onPressed: () => setState(() => _phase = _Phase.idle),
        child: Text(L.of(context).actionTryAgain),
      );
    }
    final recording = _phase == _Phase.recording;
    return Column(
      children: [
        if (!recording) ...[
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(
                  value: false, label: Text(L.of(context).voiceScopeToday)),
              ButtonSegment(
                  value: true, label: Text(L.of(context).voiceScopeWeek)),
            ],
            selected: {_planWeek},
            onSelectionChanged: (Set<bool> newSelection) {
              setState(() => _planWeek = newSelection.first);
            },
            showSelectedIcon: false,
          ),
          const SizedBox(height: 24),
        ],
        MicButton(
          listening: recording,
          size: 80,
          onTap: recording ? _stopAndParse : _start,
        ),
        const SizedBox(height: 12),
        Text(
          recording ? L.of(context).voiceTapToFinish : L.of(context).voiceTapToStart,
          style: TextStyle(color: Colors.grey.shade600),
        ),
      ],
    );
  }
}

class _Waveform extends StatelessWidget {
  const _Waveform();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (i) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 8,
          height: 40,
          decoration: BoxDecoration(
            gradient: AppColors.brandGradient,
            borderRadius: BorderRadius.circular(8),
          ),
        )
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .scaleY(
              begin: 0.3,
              end: 1.0,
              duration: (400 + i * 120).ms,
              curve: Curves.easeInOut,
            );
      }),
    );
  }
}
