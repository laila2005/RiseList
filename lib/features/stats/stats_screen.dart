import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/category_chip.dart';
import '../../providers/app_providers.dart';
import '../calendar/daily_journal_view.dart';
import '../tasks/task_controller.dart';
import '../task_detail/task_detail_sheet.dart';
import 'dart:ui';

/// Constructed once — this is called inside an itemBuilder, so building a
/// DateFormat per cell per frame showed up while scrolling.
final _weekdayFmt = DateFormat.E();

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(tasksProvider).value ?? const [];
    final profile = ref.watch(userProfileProvider);
    final categories = ref.watch(categoriesProvider).value ?? const [];

    final now = DateTime.now();
    final completed = tasks.where((t) => t.isDone).toList();

    // Last 7 days completion counts.
    final week = List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i));
      final count = completed.where((t) {
        final c = t.completedAt;
        return c != null &&
            c.year == day.year &&
            c.month == day.month &&
            c.day == day.day;
      }).length;
      return (day: day, count: count);
    });
    final maxY =
        (week.map((e) => e.count).fold<int>(0, (a, b) => a > b ? a : b) + 1)
            .toDouble();

    // Per-category counts (all tasks).
    final byCategory = <String, int>{};
    for (final t in tasks) {
      byCategory[t.category] = (byCategory[t.category] ?? 0) + 1;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(L.of(context).statsTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_awesome_rounded),
            tooltip: L.of(context).statsWeeklyReview,
            onPressed: () => context.push('/review_weekly'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              _StatCard(
                emoji: '🔥',
                value: '${profile?.currentStreak ?? 0}',
                label: L.of(context).statsDayStreak,
              ),
              const SizedBox(width: 12),
              _StatCard(
                emoji: '🏆',
                value: '${profile?.longestStreak ?? 0}',
                label: L.of(context).statsBestStreak,
              ),
              const SizedBox(width: 12),
              _StatCard(
                emoji: '✅',
                value: '${completed.length}',
                label: L.of(context).statsCompleted,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(L.of(context).statsThisWeek,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  )),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
              child: SizedBox(
                height: 180,
                child: BarChart(
                  BarChartData(
                    maxY: maxY,
                    barTouchData: BarTouchData(
                      touchCallback: (FlTouchEvent event, barTouchResponse) {
                        if (!event.isInterestedForInteractions ||
                            barTouchResponse == null ||
                            barTouchResponse.spot == null) {
                          return;
                        }
                        if (event is FlTapUpEvent) {
                          final idx = barTouchResponse.spot!.touchedBarGroupIndex;
                          final day = week[idx].day;
                          
                          showModalBottomSheet(
                            context: context,
                            backgroundColor: Colors.transparent,
                            isScrollControlled: true,
                            builder: (ctx) {
                              return BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                child: Container(
                                  height: MediaQuery.of(context).size.height * 0.75,
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.8),
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                                    border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.2))),
                                  ),
                                  child: Column(
                                    children: [
                                      Container(
                                        margin: const EdgeInsets.only(top: 12, bottom: 8),
                                        width: 40,
                                        height: 4,
                                        decoration: BoxDecoration(
                                          color: Colors.grey.withValues(alpha: 0.3),
                                          borderRadius: BorderRadius.circular(2),
                                        ),
                                      ),
                                      Expanded(
                                        child: DailyJournalView(
                                          date: day,
                                          tasks: tasks,
                                          categories: List.castFrom(categories),
                                          onTapTask: (id) => showTaskDetailSheet(ctx, id),
                                          onToggleTask: (task) => ref.read(taskControllerProvider).toggle(task),
                                          onDeleteTask: (id) => ref.read(taskControllerProvider).delete(id),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        }
                      },
                    ),
                    borderData: FlBorderData(show: false),
                    gridData: const FlGridData(show: false),
                    titlesData: FlTitlesData(
                      leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, _) {
                            final i = value.toInt();
                            if (i < 0 || i >= week.length) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                _weekdayFmt.format(week[i].day).substring(0, 1),
                                style: const TextStyle(
                                    fontSize: 11, color: Colors.grey),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    barGroups: [
                      for (var i = 0; i < week.length; i++)
                        BarChartGroupData(x: i, barRods: [
                          BarChartRodData(
                            toY: week[i].count.toDouble(),
                            width: 16,
                            borderRadius: BorderRadius.circular(6),
                            gradient: AppColors.brandGradient,
                          ),
                        ]),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(L.of(context).statsByCategory,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  )),
          const SizedBox(height: 12),
          if (byCategory.isEmpty)
            Text(L.of(context).statsNoTasks, style: TextStyle(color: Colors.grey.shade600))
          else
            ...byCategory.entries.map((e) {
              final color =
                  colorForCategory(e.key, List.castFrom(categories));
              final total = tasks.length;
              final frac = total == 0 ? 0.0 : e.value / total;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CategoryChip(name: e.key, color: color),
                        Text('${e.value}',
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: frac,
                        minHeight: 8,
                        backgroundColor: color.withValues(alpha: 0.15),
                        valueColor: AlwaysStoppedAnimation(color),
                      ),
                    ),
                  ],
                ),
              );
            }),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard(
      {required this.emoji, required this.value, required this.label});
  final String emoji;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 24)),
              const SizedBox(height: 6),
              Text(value,
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w800)),
              Text(label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }
}
