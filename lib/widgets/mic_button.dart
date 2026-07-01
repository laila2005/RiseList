import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../core/theme/app_colors.dart';

/// Large gradient microphone button. Pulses while [listening].
class MicButton extends StatelessWidget {
  const MicButton({
    super.key,
    required this.onTap,
    this.listening = false,
    this.size = 64,
  });

  final VoidCallback onTap;
  final bool listening;
  final double size;

  @override
  Widget build(BuildContext context) {
    final button = GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppColors.brandGradient,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.45),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Icon(
          listening ? Icons.stop_rounded : Icons.mic_rounded,
          color: Colors.white,
          size: size * 0.45,
        ),
      ),
    );

    if (!listening) return button;
    return button
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .scale(
          begin: const Offset(1, 1),
          end: const Offset(1.12, 1.12),
          duration: 700.ms,
          curve: Curves.easeInOut,
        );
  }
}
