import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/app_providers.dart';
import '../../services/ai_service.dart';
import '../../services/audio_recorder_service.dart';
import '../../services/usage_service.dart';
import '../../services/voice_queue_service.dart';
import '../../widgets/mic_button.dart';
import '../paywall/paywall.dart';
import '../review/review_args.dart';

enum _Phase { idle, recording, processing, error }

class VoiceScreen extends ConsumerStatefulWidget {
  final bool autoStart;
  const VoiceScreen({super.key, this.autoStart = false});

  @override
  ConsumerState<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends ConsumerState<VoiceScreen> {
  @override
  void initState() {
    super.initState();
    _refreshQueued();
    if (widget.autoStart) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _start());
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
    final granted = await _recorder.hasPermission();
    if (!granted) {
      setState(() {
        _phase = _Phase.error;
        _error = 'Microphone permission is required to capture your tasks.';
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
    final file = await _recorder.stop();
    if (file == null || _elapsed.inMilliseconds < 800) {
      setState(() => _phase = _Phase.idle);
      return;
    }
    // Free-tier gate: unless Pro or bring-your-own-key, cap daily AI plans.
    final unlimited = ref.read(unlimitedAiProvider);
    if (!unlimited) {
      final used = await ref.read(usageServiceProvider).todayCount();
      if (used >= kFreeDailyAiLimit) {
        if (!mounted) return;
        setState(() => _phase = _Phase.idle);
        context.push('/paywall');
        return;
      }
    }

    final bytes = await file.readAsBytes();
    final base64Audio = base64Encode(bytes);
    final rawCats = (ref.read(categoriesProvider).value ?? const [])
        .map((c) => c.name)
        .toList();
    final cats = rawCats.isEmpty ? ['University', 'Work', 'Personal'] : rawCats;
    final profile = ref.read(userProfileProvider);
    final recentTitles = (ref.read(tasksProvider).value ?? const [])
        .map((t) => t.title)
        .take(20)
        .toList();

    setState(() => _phase = _Phase.processing);
    try {
      final drafts = await ref.read(aiServiceProvider).parseAudio(
            base64Audio: base64Audio,
            mimeType: 'audio/wav',
            categories: cats,
            userName: profile?.name,
            recentTitles: recentTitles,
            planWeek: _planWeek,
          );
      if (!unlimited) await ref.read(usageServiceProvider).increment();
      if (!mounted) return;
      context.pushReplacement('/review', extra: ReviewArgs('', drafts));
    } catch (e) {
      final errorStr = e.toString();
      // Offline: don't lose the recording — queue it for when we reconnect.
      if (errorStr.contains('NETWORK_ERROR')) {
        await ref.read(voiceQueueServiceProvider).enqueue(QueuedRecording(
              audioBase64: base64Audio,
              mimeType: 'audio/wav',
              categories: cats,
            ));
        await _refreshQueued();
        if (!mounted) return;
        setState(() => _phase = _Phase.idle);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text(
              'No connection — saved. I\'ll plan it when you\'re back online.'),
        ));
        return;
      }
      setState(() {
        _phase = _Phase.error;
        if (errorStr.contains('RATE_LIMIT_EXCEEDED')) {
          _error = 'Global free limit reached for today.\n\nPlease go to Settings and add your own free API key (1-click) to remove limits entirely!';
        } else if (errorStr.contains('(502)') || errorStr.contains('(504)')) {
          _error = 'The server timed out or rejected your request.\n\nThis usually happens if your audio recording was extremely long, or if there is a typo in your custom API key in Settings. Try a shorter recording or double-check your key!';
        } else {
          _error = 'Couldn\'t process your tasks. Check your connection and '
              'that the AI endpoint is deployed.\n\n$e';
        }
      });
    }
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
      final drafts = await ref.read(aiServiceProvider).parseAudio(
            base64Audio: item.audioBase64,
            mimeType: item.mimeType,
            categories: item.categories.isEmpty
                ? ['University', 'Work', 'Personal']
                : item.categories,
            userName: profile?.name,
            recentTitles: recentTitles,
          );
      if (!mounted) return;
      context.pushReplacement('/review', extra: ReviewArgs('', drafts));
    } catch (e) {
      // Still offline / failed — put it back so nothing is lost.
      await ref.read(voiceQueueServiceProvider).enqueue(item);
      await _refreshQueued();
      if (!mounted) return;
      setState(() => _phase = _Phase.idle);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Still can\'t connect — kept your recording saved.'),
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
        title: const Text('Speak your day'),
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
            Text('Turning your words into a plan…',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              'Transcribing, sorting, scheduling and prioritizing.',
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
                    : 'Ready when you are',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                recording
                    ? 'Listening… speak in English, Arabic, or both.'
                    : 'Just speak naturally — English, Arabic, or a mix. '
                        'It figures out the language automatically.',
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
                    '🌐  English · العربية · مزيج',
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
                        Text('$_queued saved offline — tap to plan',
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
        child: const Text('Try again'),
      );
    }
    final recording = _phase == _Phase.recording;
    return Column(
      children: [
        if (!recording) ...[
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: false, label: Text('Today')),
              ButtonSegment(value: true, label: Text('This week')),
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
          recording ? 'Tap to finish' : 'Tap to start',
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
