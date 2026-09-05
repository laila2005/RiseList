import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../models/task.dart';
import '../../providers/app_providers.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/task_card.dart';
import '../paywall/ai_gate.dart';
import '../task_detail/task_detail_sheet.dart';
import '../tasks/task_controller.dart';
import '../../services/ai_service.dart';
import 'daily_journal_view.dart';

/// Constructed once — this is called inside an itemBuilder, so building a
/// DateFormat per cell per frame showed up while scrolling.
final _weekdayFmt = DateFormat.E();

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  DateTime _selected = DateTime.now();
  late final ScrollController _scrollController;
  final int _pastDays = 30;

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        // Approximate width of a day item + margin (56 + 8) = 64
        // Scroll so 'today' is somewhat centered
        final offset = (_pastDays * 64.0) - (MediaQuery.of(context).size.width / 2) + 32;
        _scrollController.jumpTo(offset.clamp(0.0, _scrollController.position.maxScrollExtent));
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  bool _isRescheduling = false;

  Future<void> _reschedule() async {
    final tasks = ref.read(tasksProvider).value ?? const [];
    final pending = tasks.where((t) => !t.isDone && t.recurrence == null).toList();
    if (pending.isEmpty) return;

    setState(() => _isRescheduling = true);

    final jsonTasks = pending
        .map((t) => {
              'id': t.id,
              'title': t.title,
              'category': t.category,
              'priority': t.priority,
              'order': t.order,
              if (t.scheduledStart != null)
                'scheduledStart': t.scheduledStart!.toIso8601String(),
              if (t.estimatedMinutes != null)
                'estimatedMinutes': t.estimatedMinutes,
            })
        .toList();

    final drafts = await runGatedAi(
      context,
      ref,
      () => ref.read(aiServiceProvider).rescheduleTasks(jsonTasks),
    );

    if (!mounted) return;
    if (drafts == null) {
      setState(() => _isRescheduling = false);
      return; // refused or failed — already surfaced
    }

    final updatedTasks = drafts
        .map((d) => Task(
              // The model must echo the original id; unmatched ids are dropped
              // by reschedulePending rather than corrupting anything.
              id: d.id ?? '',
              title: d.title,
              scheduledStart: d.scheduledStartDate,
              order: d.order,
              createdAt: DateTime.now(),
            ))
        .toList();

    await ref.read(taskControllerProvider).reschedulePending(pending, updatedTasks);
    if (!mounted) return;
    setState(() => _isRescheduling = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(L.of(context).calendarRescheduled)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(tasksProvider).value ?? const [];
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final today = DateTime.now();
    // Generate 45 days: 30 past, 15 future
    final startDate = today.subtract(Duration(days: _pastDays));
    final days = List.generate(45, (i) => startDate.add(Duration(days: i)));

    final isPast = _selected.isBefore(DateTime(today.year, today.month, today.day));

    final dayTasks = tasks.where((t) {
      final d = t.scheduledStart ?? t.dueDate;
      return d != null && _sameDay(d, _selected);
    }).toList()
      ..sort((a, b) => (a.scheduledStart ?? a.createdAt)
          .compareTo(b.scheduledStart ?? b.createdAt));

    // Counted once per build instead of once per visible cell. The itemBuilder
    // below previously scanned every task for every day chip, so dragging the
    // strip cost roughly (visible cells x task count) comparisons per frame.
    final countByDay = <DateTime, int>{};
    for (final t in tasks) {
      final d = t.scheduledStart ?? t.dueDate;
      if (d == null) continue;
      final key = DateTime(d.year, d.month, d.day);
      countByDay[key] = (countByDay[key] ?? 0) + 1;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(L.of(context).calendarTitle),
        actions: [
          if (_isRescheduling)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else
            IconButton(
              icon: const Icon(Icons.auto_awesome_rounded),
              tooltip: L.of(context).calendarAiReschedule,
              onPressed: _reschedule,
            ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 88,
            child: ListView.builder(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: days.length,
              itemBuilder: (context, i) {
                final day = days[i];
                final selected = _sameDay(day, _selected);
                final count =
                    countByDay[DateTime(day.year, day.month, day.day)] ?? 0;
                return GestureDetector(
                  onTap: () => setState(() => _selected = day),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 56,
                    margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                    decoration: BoxDecoration(
                      gradient: selected ? AppColors.brandGradient : null,
                      color: selected ? null : Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _weekdayFmt.format(day).substring(0, 3),
                          style: TextStyle(
                            fontSize: 11,
                            color: selected ? Colors.white70 : Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${day.day}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: selected ? Colors.white : null,
                          ),
                        ),
                        if (count > 0)
                          Container(
                            margin: const EdgeInsets.only(top: 2),
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: selected ? Colors.white : AppColors.primary,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: isPast
                ? DailyJournalView(
                    date: _selected,
                    tasks: tasks,
                    categories: List.castFrom(categories),
                    onTapTask: (id) => showTaskDetailSheet(context, id),
                    onToggleTask: (task) =>
                        ref.read(taskControllerProvider).toggle(task),
                    onDeleteTask: (id) =>
                        ref.read(taskControllerProvider).delete(id),
                  )
                : dayTasks.isEmpty
                    ? EmptyState(
                        icon: Icons.event_available_rounded,
                        title: L.of(context).calendarNothingScheduled,
                        message: L.of(context).calendarNothingScheduledBody,
                      )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                    itemCount: dayTasks.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final Task task = dayTasks[i];
                      return TaskCard(
                        task: task,
                        categories: List.castFrom(categories),
                        onTap: () => showTaskDetailSheet(context, task.id),
                        onToggle: () =>
                            ref.read(taskControllerProvider).toggle(task),
                        onDelete: () =>
                            ref.read(taskControllerProvider).delete(task.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
