import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../../services/firebase_providers.dart';

/// Fast "a morning in a moment" splash: the sky warms from night to dawn,
/// a soft sun glows up behind the logo, and three tasks tick off.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _dawn;
  Timer? _minTimer;
  Timer? _maxTimer;
  bool _minElapsed = false;
  bool _left = false;

  /// Long enough for the dawn to read as deliberate rather than a flash.
  static const _minDisplay = Duration(milliseconds: 1200);

  /// A ceiling, not a floor. Previously this was a hard 2,300 ms wait, which
  /// on a release build was most of the measured ~2.9 s cold start — the app
  /// was ready roughly 0.6 s in and then sat here. Now we leave as soon as
  /// Firebase has restored (or ruled out) a session, and this only catches the
  /// case where that never resolves.
  static const _maxDisplay = Duration(milliseconds: 2500);

  static const _night = [Color(0xFF130F2E), Color(0xFF2A1E63), Color(0xFF4A2E7A)];
  static const _day = [Color(0xFF6C5CE7), Color(0xFFFD79A8), Color(0xFFFF9A76)];

  @override
  void initState() {
    super.initState();
    _dawn = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();
    _minTimer = Timer(_minDisplay, () {
      _minElapsed = true;
      _leaveIfReady();
    });
    _maxTimer = Timer(_maxDisplay, _leave);
  }

  /// Leaving before auth has emitted would let the router bounce a signed-in
  /// user to /auth for a frame.
  void _leaveIfReady() {
    if (!_minElapsed) return;
    if (!ref.read(authStateProvider).hasValue) return;
    _leave();
  }

  void _leave() {
    if (_left || !mounted) return;
    _left = true;
    context.go('/');
  }

  @override
  void dispose() {
    _dawn.dispose();
    _minTimer?.cancel();
    _maxTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authStateProvider, (_, next) {
      if (next.hasValue) _leaveIfReady();
    });
    final reduce = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      body: AnimatedBuilder(
        animation: _dawn,
        builder: (context, child) {
          final t = Curves.easeOut.transform(_dawn.value);
          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.lerp(_night[0], _day[0], t)!,
                  Color.lerp(_night[1], _day[1], t)!,
                  Color.lerp(_night[2], _day[2], t)!,
                ],
              ),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Opacity(
                    opacity: (1 - t).clamp(0.0, 1.0) * 0.8,
                    child: const _Stars(),
                  ),
                ),
                child!,
              ],
            ),
          );
        },
        child: _content(reduce),
      ),
    );
  }

  Widget _content(bool reduce) {
    // Soft sun glow that blooms behind the logo (contained — not a full-screen blob).
    Widget glow = Container(
      width: 260,
      height: 260,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [Color(0x99FFE6B8), Color(0x33FFB68C), Color(0x00FF9A76)],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
    );
    Widget logo = ClipRRect(
      borderRadius: BorderRadius.circular(30),
      // The source is 1024x1024. Without cacheWidth Flutter decodes the full
      // 1024x1024x4 = 4 MB bitmap to paint 128 logical pixels, at the exact
      // moment startup is most contended.
      child: Image.asset('assets/images/riselist_icon.png',
          width: 128, height: 128, cacheWidth: 384, fit: BoxFit.cover),
    );

    if (!reduce) {
      glow = glow
          .animate()
          .fadeIn(delay: 250.ms, duration: 700.ms)
          .scale(begin: const Offset(0.5, 0.5), end: const Offset(1, 1), delay: 250.ms, duration: 900.ms, curve: Curves.easeOut);
      logo = logo
          .animate()
          .scale(begin: const Offset(0.6, 0.6), end: const Offset(1, 1), delay: 300.ms, duration: 600.ms, curve: Curves.easeOutBack)
          .fadeIn(delay: 300.ms, duration: 400.ms);
    }

    Widget title = const Text('RiseList',
        style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1.2));
    Widget tagline = Text(L.of(context).splashTagline,
        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.9), letterSpacing: 1.5));
    if (!reduce) {
      title = title.animate().fadeIn(delay: 750.ms, duration: 400.ms).slideY(begin: 0.3, end: 0, delay: 750.ms, curve: Curves.easeOutBack);
      tagline = tagline.animate().fadeIn(delay: 950.ms, duration: 400.ms);
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(alignment: Alignment.center, children: [glow, logo]),
          const SizedBox(height: 22),
          title,
          const SizedBox(height: 8),
          tagline,
          const SizedBox(height: 30),
          _MiniTask(label: L.of(context).splashWakeUp, delayMs: reduce ? 0 : 1050, reduce: reduce),
          const SizedBox(height: 9),
          _MiniTask(label: L.of(context).splashSpeakYourDay, delayMs: reduce ? 0 : 1200, reduce: reduce),
          const SizedBox(height: 9),
          _MiniTask(label: L.of(context).splashGetItDone, delayMs: reduce ? 0 : 1350, reduce: reduce),
        ],
      ),
    );
  }
}

class _MiniTask extends StatelessWidget {
  const _MiniTask({required this.label, required this.delayMs, required this.reduce});
  final String label;
  final int delayMs;
  final bool reduce;

  @override
  Widget build(BuildContext context) {
    final row = Container(
      width: 210,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle_rounded, color: Colors.greenAccent.shade100, size: 20),
          const SizedBox(width: 10),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 14)),
        ],
      ),
    );
    if (reduce) return row;
    return row
        .animate()
        .fadeIn(delay: delayMs.ms, duration: 300.ms)
        .slideX(begin: 0.2, end: 0, delay: delayMs.ms, curve: Curves.easeOut);
  }
}

/// A few stars that fade as dawn breaks.
class _Stars extends StatelessWidget {
  const _Stars();

  @override
  Widget build(BuildContext context) {
    const spots = [
      [0.15, 0.12], [0.72, 0.09], [0.44, 0.17], [0.86, 0.2],
      [0.28, 0.26], [0.6, 0.3], [0.1, 0.38], [0.9, 0.4],
    ];
    return LayoutBuilder(
      builder: (context, c) => Stack(
        children: [
          for (final s in spots)
            Positioned(
              left: s[0] * c.maxWidth,
              top: s[1] * c.maxHeight,
              child: Container(
                width: 2.5,
                height: 2.5,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              ),
            ),
        ],
      ),
    );
  }
}
