import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_providers.dart';

/// Constructed once — this is called inside an itemBuilder, so building a
/// DateFormat per cell per frame showed up while scrolling.
final _weekdayFmt = DateFormat.E();

class WeeklyReviewScreen extends ConsumerWidget {
  const WeeklyReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // We use expandedTasksProvider to see upcoming generated recurrences
    final tasks = ref.watch(expandedTasksProvider);
    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    
    // 1. Last week's completion stats
    final startOfLastWeek = startOfToday.subtract(const Duration(days: 7));
    int lastWeekCompleted = 0;
    int lastWeekTotal = 0;

    for (final t in tasks) {
      // Check if it was scheduled for last week or completed last week
      final c = t.completedAt;
      final s = t.scheduledStart;
      
      bool inLastWeek(DateTime? d) => d != null && d.isAfter(startOfLastWeek) && d.isBefore(startOfToday);
      
      if (inLastWeek(s) || inLastWeek(c)) {
        lastWeekTotal++;
        if (t.isDone) lastWeekCompleted++;
      }
    }
    
    final completionRate = lastWeekTotal == 0 ? 0 : (lastWeekCompleted / lastWeekTotal * 100).round();

    // 2. Next week's planned tasks
    final nextWeek = List.generate(7, (i) {
      final day = startOfToday.add(Duration(days: i + 1)); // starting tomorrow
      final nextDay = day.add(const Duration(days: 1));
      
      final count = tasks.where((t) {
        final s = t.scheduledStart;
        return !t.isDone && s != null && s.isAfter(day.subtract(const Duration(milliseconds: 1))) && s.isBefore(nextDay);
      }).length;
      return (day: day, count: count);
    });
    
    final maxY = (nextWeek.map((e) => e.count).fold<int>(0, (a, b) => a > b ? a : b) + 1).toDouble();

    return Scaffold(
      appBar: AppBar(title: Text(L.of(context).statsWeeklyReview)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Icon(Icons.auto_awesome_rounded, size: 48, color: AppColors.primary),
          const SizedBox(height: 16),
          Text(
            L.of(context).weeklyTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 32),
          
          // Last week card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(L.of(context).weeklyLastWeek, style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  Text(
                    '$completionRate%',
                    style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: AppColors.success),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    L.of(context).weeklyCompletionRate(lastWeekCompleted, lastWeekTotal),
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 32),
          Text(L.of(context).weeklyComingUp, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          
          // Next week chart
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
              child: SizedBox(
                height: 180,
                child: BarChart(
                  BarChartData(
                    maxY: maxY,
                    borderData: FlBorderData(show: false),
                    gridData: const FlGridData(show: false),
                    titlesData: FlTitlesData(
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, _) {
                            final i = value.toInt();
                            if (i < 0 || i >= nextWeek.length) return const SizedBox.shrink();
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                _weekdayFmt.format(nextWeek[i].day).substring(0, 1),
                                style: const TextStyle(fontSize: 11, color: Colors.grey),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    barGroups: [
                      for (var i = 0; i < nextWeek.length; i++)
                        BarChartGroupData(x: i, barRods: [
                          BarChartRodData(
                            toY: nextWeek[i].count.toDouble(),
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
          
        ],
      ),
    );
  }
}
