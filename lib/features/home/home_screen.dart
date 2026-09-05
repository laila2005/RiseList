import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/motivational_messages.dart';
import '../../core/theme/app_colors.dart';
import '../../models/task.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/app_providers.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/progress_ring.dart';
import '../../widgets/task_card.dart';
import '../task_detail/task_detail_sheet.dart';
import '../tasks/task_controller.dart';
import 'quick_add_bar.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(todayTasksProvider);
    final progress = ref.watch(todayProgressProvider);
    final profile = ref.watch(userProfileProvider);
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final motivationOn = ref.watch(settingsProvider).motivationEnabled;
    final carryover = ref.watch(carryoverTasksProvider);

    final pending = tasks.where((t) => !t.isDone).toList();
    final done = tasks.where((t) => t.isDone).toList();
    final daySeed = DateTime.now().day;

    final allTasks = ref.watch(tasksProvider).value ?? [];
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    bool sameDay(DateTime a, DateTime b) =>
        a.year == b.year && a.month == b.month && a.day == b.day;
    final yesterdayDone = allTasks.where((t) => t.isDone && t.completedAt != null && sameDay(t.completedAt!, yesterday)).length;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _Header(
              name: profile?.name ?? '',
              streak: profile?.currentStreak ?? 0,
              done: progress.done,
              total: progress.total,
              message: motivationOn
                  ? MotivationalMessages.pick(
                      MotivationalMessages.greetings(L.of(context)), daySeed)
                  : '',
            ),
          ),
          const SliverToBoxAdapter(
            child: QuickAddBar(),
          ),
          if (yesterdayDone > 0 && progress.done == 0)
            SliverToBoxAdapter(
              child: _StreakBanner(yesterdayCount: yesterdayDone),
            ),
          if (carryover.isNotEmpty) ...[
            _section(context, L.of(context).homeSectionCarriedOver, carryover.length),
            ..._carryoverSlivers(context, ref, carryover, categories),
          ],
          if (tasks.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: Icons.mic_none_rounded,
                title: L.of(context).homeEmptyTitle,
                message: L.of(context).homeEmptyBody,
              ),
            )
          else ...[
            if (pending.isNotEmpty)
              _section(context, L.of(context).homeSectionTodo, pending.length),
            ..._taskList(ref, pending, categories, reorderable: true),
            if (done.isNotEmpty) _section(context, L.of(context).homeSectionCompleted, done.length),
            ..._taskList(ref, done, categories),
            const SliverToBoxAdapter(child: SizedBox(height: 120)),
          ],
        ],
      ),
    );
  }

  Widget _section(BuildContext context, String title, int count) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        child: Row(
          children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(width: 8),
            Text('$count', style: const TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  List<Widget> _taskList(WidgetRef ref, List<Task> tasks, List categories, {bool reorderable = false}) {
    if (tasks.isEmpty) return [];

    if (reorderable) {
      return [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverReorderableList(
            itemCount: tasks.length,
            onReorder: (oldIndex, newIndex) {
              if (oldIndex < newIndex) newIndex -= 1;
              final list = List<Task>.from(tasks);
              final item = list.removeAt(oldIndex);
              list.insert(newIndex, item);

              final updates = <Task>[];
              for (int i = 0; i < list.length; i++) {
                if (list[i].order != i) {
                  updates.add(list[i].copyWith(order: i));
                }
              }
              if (updates.isNotEmpty) {
                ref.read(taskControllerProvider).reorderTasks(updates);
              }
            },
            itemBuilder: (context, i) {
              final task = tasks[i];
              return Padding(
                key: ValueKey(task.id),
                padding: const EdgeInsets.only(bottom: 10),
                child: TaskCard(
                  task: task,
                  index: i,
                  categories: List.castFrom(categories),
                  onTap: () => showTaskDetailSheet(context, task.id),
                  onToggle: () => _toggle(context, ref, task),
                  onDelete: () => ref.read(taskControllerProvider).delete(task.id),
                ),
              );
            },
          ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverList.separated(
          itemCount: tasks.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final task = tasks[i];
            return TaskCard(
              task: task,
              categories: List.castFrom(categories),
              onTap: () => showTaskDetailSheet(context, task.id),
              onToggle: () => _toggle(context, ref, task),
              onDelete: () => ref.read(taskControllerProvider).delete(task.id),
            );
          },
        ),
      ),
    ];
  }

  Future<void> _toggle(BuildContext context, WidgetRef ref, Task task) async {
    final wasDone = task.isDone;
    await ref.read(taskControllerProvider).toggle(task);
    if (!wasDone && context.mounted) {
      final msg = MotivationalMessages.pick(
          MotivationalMessages.onComplete(L.of(context)), task.title.hashCode);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(msg),
          backgroundColor: AppColors.success,
          duration: const Duration(seconds: 2),
        ));
    }
  }

  Future<void> _moveToToday(WidgetRef ref, Task task) async {
    final now = DateTime.now();
    DateTime toToday(DateTime original) =>
        DateTime(now.year, now.month, now.day, original.hour, original.minute);
    final newStart = task.scheduledStart != null ? toToday(task.scheduledStart!) : null;
    final newDue = task.dueDate != null ? toToday(task.dueDate!) : null;
    await ref.read(taskControllerProvider).update(
          task.copyWith(scheduledStart: newStart, dueDate: newDue),
        );
  }

  List<Widget> _carryoverSlivers(BuildContext context, WidgetRef ref, List<Task> tasks, List categories) {
    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverList.separated(
          itemCount: tasks.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final task = tasks[i];
            return Column(
              children: [
                TaskCard(
                  task: task,
                  categories: List.castFrom(categories),
                  onTap: () => showTaskDetailSheet(context, task.id),
                  onToggle: () => _toggle(context, ref, task),
                  onDelete: () => ref.read(taskControllerProvider).delete(task.id),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => _moveToToday(ref, task),
                    icon: const Icon(Icons.arrow_downward_rounded, size: 16),
                    label: Text(L.of(context).homeMoveToToday),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ];
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.name,
    required this.streak,
    required this.done,
    required this.total,
    required this.message,
  });

  final String name;
  final int streak;
  final int done;
  final int total;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 20, 20, 28),
      decoration: const BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      L.of(context).homeGreeting(
                        MotivationalMessages.greeting(L.of(context)),
                        name.isEmpty ? '' : name.split(' ').first,
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (message.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        message,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              _StreakBadge(streak: streak),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              ProgressRing(done: done, total: total, size: 76),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  total == 0
                      ? L.of(context).homeBlankCanvas
                      : done == total
                          ? L.of(context).homeAllDone
                          : L.of(context).homeTasksLeft(total - done),
                  style: const TextStyle(
                      color: Colors.white, fontSize: 15, height: 1.3),
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms);
  }
}

class _StreakBadge extends StatelessWidget {
  const _StreakBadge({required this.streak});
  final int streak;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🔥', style: TextStyle(fontSize: 18)),
          const SizedBox(width: 4),
          Text(
            '$streak',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakBanner extends StatelessWidget {
  const _StreakBanner({required this.yesterdayCount});
  final int yesterdayCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.orangeAccent.withValues(alpha: 0.15),
            Colors.deepOrangeAccent.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orangeAccent.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Text('🔥', style: TextStyle(fontSize: 28))
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scaleXY(begin: 0.9, end: 1.1, duration: 800.ms),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  L.of(context).homeStreakYesterday(yesterdayCount),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  L.of(context).homeStreakDontBreak,
                  style: TextStyle(
                    fontSize: 13,
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: -0.1, curve: Curves.easeOut);
  }
}
