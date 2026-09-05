import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatting.dart';
import '../../models/task.dart';
import '../../models/task_category.dart';
import '../../widgets/task_card.dart';

class DailyJournalView extends StatelessWidget {
  const DailyJournalView({
    super.key,
    required this.date,
    required this.tasks,
    required this.categories,
    required this.onTapTask,
    required this.onToggleTask,
    required this.onDeleteTask,
  });

  final DateTime date;
  final List<Task> tasks;
  final List<TaskCategory> categories;
  final Function(String) onTapTask;
  final Function(Task) onToggleTask;
  final Function(String) onDeleteTask;

  @override
  Widget build(BuildContext context) {
    // Only show tasks that were actually completed on this date
    bool sameDay(DateTime a, DateTime b) =>
        a.year == b.year && a.month == b.month && a.day == b.day;
        
    final completed = tasks.where((t) => t.isDone && t.completedAt != null && sameDay(t.completedAt!, date)).toList();
    final missed = tasks.where((t) => !t.isDone && (t.scheduledStart != null && sameDay(t.scheduledStart!, date) || t.dueDate != null && sameDay(t.dueDate!, date))).toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: _JournalHeader(
            date: date,
            completedCount: completed.length,
          ),
        ),
        if (completed.isEmpty && missed.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text(
                L.of(context).journalNoActivity,
                style: const TextStyle(color: Colors.grey),
              ),
            ),
          )
        else ...[
          if (completed.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Text(
                  L.of(context).journalWins,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final task = completed[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TaskCard(
                        task: task,
                        categories: categories,
                        onTap: () => onTapTask(task.id),
                        onToggle: () => onToggleTask(task),
                        onDelete: () => onDeleteTask(task.id),
                      ).animate().fadeIn(delay: (50 * index).ms).slideY(begin: 0.1, curve: Curves.easeOutQuart),
                    );
                  },
                  childCount: completed.length,
                ),
              ),
            ),
          ],
          if (missed.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: Text(
                  L.of(context).journalUnfinished,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Colors.grey.shade600,
                      ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final task = missed[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TaskCard(
                        task: task,
                        categories: categories,
                        onTap: () => onTapTask(task.id),
                        onToggle: () => onToggleTask(task),
                        onDelete: () => onDeleteTask(task.id),
                      ).animate().fadeIn(delay: (50 * index).ms),
                    );
                  },
                  childCount: missed.length,
                ),
              ),
            ),
          ],
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ],
    );
  }
}

class _JournalHeader extends StatelessWidget {
  const _JournalHeader({required this.date, required this.completedCount});

  final DateTime date;
  final int completedCount;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    String title = l.journalSolidEffort;
    String emoji = '💪';
    List<Color> gradient = [Colors.grey.shade400, Colors.grey.shade600];

    if (completedCount == 0) {
      title = l.journalRestDay;
      emoji = '💤';
      gradient = [Colors.grey.shade300, Colors.grey.shade400];
    } else if (completedCount >= 5) {
      title = l.journalLegendaryDay;
      emoji = '🔥';
      gradient = [AppColors.primary, AppColors.accent2];
    } else if (completedCount >= 3) {
      title = l.journalGreatProgress;
      emoji = '🚀';
      gradient = [AppColors.success, const Color(0xFF00CEC9)];
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: gradient.last.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            emoji,
            style: const TextStyle(fontSize: 48),
          ).animate(onPlay: (c) => c.repeat(reverse: true)).scaleXY(begin: 0.95, end: 1.05, duration: 2.seconds),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${Fmt.fullDate(date)} • ${l.journalTasksWon(completedCount)}',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.9),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack).fadeIn();
  }
}
