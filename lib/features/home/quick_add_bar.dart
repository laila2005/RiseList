import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/app_providers.dart';
import '../../services/ai_service.dart';
import '../paywall/ai_gate.dart';
import '../review/review_args.dart';

class QuickAddBar extends ConsumerStatefulWidget {
  const QuickAddBar({super.key});

  @override
  ConsumerState<QuickAddBar> createState() => _QuickAddBarState();
}

class _QuickAddBarState extends ConsumerState<QuickAddBar> {
  final TextEditingController _controller = TextEditingController();
  bool _isProcessing = false;

  Future<void> _submit(String text) async {
    if (text.trim().isEmpty) return;
    setState(() => _isProcessing = true);

    final categories =
        ref.read(categoriesProvider).value?.map((c) => c.name).toList() ?? [];
    final routines = ref.read(settingsProvider).routines;

    final drafts = await runGatedAi(
      context,
      ref,
      () => ref.read(aiServiceProvider).parseTranscript(
            transcript: text,
            categories: categories,
            routines: routines,
          ),
    );

    if (!mounted) return;
    setState(() => _isProcessing = false);
    if (drafts == null) return; // refused or failed — already surfaced

    _controller.clear();
    context.push('/review', extra: ReviewArgs('', drafts));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _controller,
        enabled: !_isProcessing,
        onSubmitted: _submit,
        decoration: InputDecoration(
          hintText: L.of(context).homeQuickAddHint,
          hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 15),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          suffixIcon: _isProcessing
              ? const Padding(
                  padding: EdgeInsets.all(14.0),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : IconButton(
                  icon: const Icon(Icons.send_rounded, color: AppColors.primary),
                  onPressed: () => _submit(_controller.text),
                ),
        ),
      ),
    );
  }
}
