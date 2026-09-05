import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/app_providers.dart';
import '../../core/theme/app_colors.dart';

class ZenModeScreen extends ConsumerStatefulWidget {
  const ZenModeScreen({super.key, required this.taskId});
  final String taskId;

  @override
  ConsumerState<ZenModeScreen> createState() => _ZenModeScreenState();
}

class _ZenModeScreenState extends ConsumerState<ZenModeScreen> {
  static const int defaultFocusMinutes = 25;
  int _secondsRemaining = defaultFocusMinutes * 60;
  Timer? _timer;
  bool _isRunning = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggleTimer() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
    } else {
      setState(() => _isRunning = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_secondsRemaining > 0) {
          setState(() => _secondsRemaining--);
        } else {
          timer.cancel();
          setState(() => _isRunning = false);
          // Auto-mark task done? Maybe leave to user.
        }
      });
    }
  }

  String get _timeString {
    final m = (_secondsRemaining / 60).floor();
    final s = _secondsRemaining % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(tasksProvider).value ?? [];
    final task = tasks.where((t) => t.id == widget.taskId).firstOrNull;

    if (task == null) {
      return Scaffold(body: Center(child: Text(L.of(context).zenTaskNotFound)));
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background Breathing Effect
          Positioned.fill(
            child: Center(
              child: RepaintBoundary(
                child: Container(
                  width: MediaQuery.of(context).size.width * 1.5,
                  height: MediaQuery.of(context).size.width * 1.5,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.primary.withValues(alpha: 0.4),
                        Colors.deepPurpleAccent.withValues(alpha: 0.1),
                        Colors.black,
                      ],
                      stops: const [0.1, 0.5, 1.0],
                    ),
                  ),
                )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .scaleXY(
                        begin: 0.8,
                        end: 1.2,
                        duration: _isRunning ? 4000.ms : 8000.ms,
                        curve: Curves.easeInOutSine)
                    .fadeIn(duration: 1000.ms),
              ),
            ),
          ),
          
          // Content
          SafeArea(
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.white70, size: 32),
                      onPressed: () => context.pop(),
                    ),
                  ),
                ),
                Spacer(),
                Text(
                  L.of(context).zenFocusingOn,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    letterSpacing: 2,
                    fontWeight: FontWeight.w600,
                  ),
                ).animate().fadeIn().slideY(begin: 0.5),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    task.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.5),
                const SizedBox(height: 60),
                
                // Timer
                Text(
                  _timeString,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 84,
                    fontWeight: FontWeight.w200,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ).animate().scale(delay: 200.ms, duration: 400.ms, curve: Curves.easeOutBack),
                
                const SizedBox(height: 20),
                
                // Adjust Timer Buttons
                if (!_isRunning)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline_rounded, color: Colors.white70, size: 32),
                        onPressed: () {
                          if (_secondsRemaining > 5 * 60) {
                            setState(() => _secondsRemaining -= 5 * 60);
                          }
                        },
                      ),
                      const SizedBox(width: 24),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline_rounded, color: Colors.white70, size: 32),
                        onPressed: () {
                          if (_secondsRemaining < 120 * 60) {
                            setState(() => _secondsRemaining += 5 * 60);
                          }
                        },
                      ),
                    ],
                  ).animate().fadeIn(delay: 250.ms).slideY(begin: 0.5),
                
                const SizedBox(height: 40),
                
                // Play / Pause Button
                InkWell(
                  onTap: _toggleTimer,
                  borderRadius: BorderRadius.circular(50),
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.15),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 2),
                    ),
                    child: Icon(
                      _isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.5),
                const Spacer(flex: 2),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
