import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import 'paywall.dart';

/// Shown when a free user (no Pro, no own key) hits the daily AI cap.
class PaywallScreen extends ConsumerWidget {
  const PaywallScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 36),
                SizedBox(height: 12),
                Text(
                  'You\'ve used today\'s free plans',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Free includes $kFreeDailyAiLimit voice plans a day. '
                  'Here are two ways to keep going 👇',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _OptionCard(
            icon: Icons.vpn_key_rounded,
            title: 'Use your own free key',
            subtitle:
                'Free forever, unlimited. Paste a free Google Gemini key in '
                'Settings → AI. Takes about a minute.',
            buttonLabel: 'How to add my key',
            onPressed: () {
              context.pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Open Settings → AI to paste your free key.'),
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          _OptionCard(
            icon: Icons.workspace_premium_rounded,
            title: 'RiseList Pro',
            subtitle:
                'Unlimited hosted AI (no setup) plus premium features. '
                'Cancel anytime.',
            buttonLabel: 'Go Pro',
            highlighted: true,
            onPressed: () {
              // TODO: wire to RevenueCat / Google Play Billing.
              showDialog<void>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Pro is launching soon'),
                  content: const Text(
                    'Subscriptions aren\'t live yet. For now, add your own '
                    'free key for unlimited use — it\'s completely free.',
                  ),
                  actions: [
                    FilledButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Got it'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onPressed,
    this.highlighted = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback onPressed;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest
            .withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(20),
        border: highlighted
            ? Border.all(color: AppColors.primary, width: 2)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(subtitle, style: TextStyle(color: Colors.grey.shade600)),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: highlighted
                ? FilledButton(onPressed: onPressed, child: Text(buttonLabel))
                : OutlinedButton(
                    onPressed: onPressed, child: Text(buttonLabel)),
          ),
        ],
      ),
    );
  }
}
