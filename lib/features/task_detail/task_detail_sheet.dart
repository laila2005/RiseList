import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/utils/formatting.dart';
import '../../l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../services/ai_service.dart';
import '../../models/subtask.dart';
import '../../models/task.dart';
import '../../providers/app_providers.dart';
import '../../widgets/category_chip.dart';
import '../paywall/ai_gate.dart';
import '../tasks/task_controller.dart';

/// Shows a read-only detail sheet for a task. "Edit" opens the full editor.
Future<void> showTaskDetailSheet(BuildContext context, String taskId) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _TaskDetailSheet(taskId: taskId),
  );
}

class _TaskDetailSheet extends ConsumerStatefulWidget {
  const _TaskDetailSheet({required this.taskId});
  final String taskId;

  @override
  ConsumerState<_TaskDetailSheet> createState() => _TaskDetailSheetState();
}

class _TaskDetailSheetState extends ConsumerState<_TaskDetailSheet> {
  static List<String> _priorityLabels(L l) =>
      ['', l.priorityHigh, l.priorityMedium, l.priorityLow];
  bool _isBreakingDown = false;

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(tasksProvider).value ?? const <Task>[];
    final task = tasks.where((t) => t.id == widget.taskId).firstOrNull;
    final categories = ref.watch(categoriesProvider).value ?? const [];

    // Task was deleted elsewhere — close the sheet.
    if (task == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) Navigator.of(context).maybePop();
      });
      return const SizedBox(height: 120);
    }

    final color = colorForCategory(task.category, categories);
    final done = task.isDone;
    final hasNotes = task.notes.trim().isNotEmpty;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CategoryChip(name: task.category, color: color),
                  const SizedBox(width: 8),
                  _PriorityPill(
                    label: _priorityLabels(L.of(context))[task.priority],
                    color: Fmt.priorityColor(task.priority),
                  ),
                  const Spacer(),
                  if (done)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.check_circle_rounded,
                            size: 18, color: Colors.green.shade600),
                        const SizedBox(width: 4),
                        Text(L.of(context).taskDone,
                            style: TextStyle(
                                color: Colors.green.shade600,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                task.title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      decoration:
                          done ? TextDecoration.lineThrough : null,
                    ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  if (task.scheduledStart != null)
                    _meta(
                      Icons.schedule_rounded,
                      '${Fmt.dayLabel(task.scheduledStart!, L.of(context))}, '
                          '${Fmt.time(task.scheduledStart)}',
                    ),
                  if (task.estimatedMinutes != null)
                    _meta(Icons.timelapse_rounded,
                        Fmt.duration(task.estimatedMinutes)),
                  if (task.scheduledStart == null &&
                      task.estimatedMinutes == null)
                    _meta(Icons.event_busy_rounded, L.of(context).taskNoTimeSet),
                ],
              ),
              const SizedBox(height: 18),
              Text(L.of(context).taskNotes,
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Colors.grey.shade700)),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest
                      .withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  hasNotes ? task.notes.trim() : L.of(context).taskNoNotes,
                  style: TextStyle(
                    height: 1.4,
                    fontStyle: hasNotes ? FontStyle.normal : FontStyle.italic,
                    color: hasNotes ? null : Colors.grey,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              if (task.subtasks.isNotEmpty) ...[
                Text(L.of(context).taskSubtasks,
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Colors.grey.shade700)),
                const SizedBox(height: 8),
                for (int i = 0; i < task.subtasks.length; i++)
                  _SubtaskTile(
                    task: task,
                    subtaskIndex: i,
                    onToggle: () {
                      final newSubtasks = List.of(task.subtasks);
                      final st = newSubtasks[i];
                      newSubtasks[i] = st.copyWith(isDone: !st.isDone);
                      ref.read(taskControllerProvider).update(task.copyWith(subtasks: newSubtasks));
                    },
                  ),
                const SizedBox(height: 22),
              ],
              Row(
                children: [
                  if (task.subtasks.isEmpty)
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Colors.deepPurpleAccent, Colors.purpleAccent],
                          ),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.deepPurpleAccent.withValues(alpha: 0.4),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(24),
                            onTap: _isBreakingDown ? null : () async {
                              final messenger = ScaffoldMessenger.of(context);
                              // Captured before the await — reading it from
                              // context afterwards crosses an async gap.
                              final failedMsg =
                                  L.of(context).taskBreakdownFailed;
                              setState(() => _isBreakingDown = true);

                              final subtaskTitles = await runGatedAi(
                                context,
                                ref,
                                () => ref
                                    .read(aiServiceProvider)
                                    .breakDownTask(task.title),
                              );

                              if (!mounted) return;
                              setState(() => _isBreakingDown = false);
                              // null means refused or failed — runGatedAi has
                              // already told the user why.
                              if (subtaskTitles == null) return;

                              if (subtaskTitles.isEmpty) {
                                messenger.showSnackBar(
                                    SnackBar(content: Text(failedMsg)));
                                return;
                              }
                              final newSubtasks = subtaskTitles
                                  .map((t) => Subtask(title: t))
                                  .toList();
                              await ref
                                  .read(taskControllerProvider)
                                  .update(task.copyWith(subtasks: newSubtasks));
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _isBreakingDown 
                                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                      : const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    _isBreakingDown ? L.of(context).taskThinking : L.of(context).taskBreakItDown, 
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ).animate(onPlay: (c) => c.repeat(reverse: true)).shimmer(duration: 2000.ms, color: Colors.white24),
                    ),
                  if (task.subtasks.isEmpty) const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                      icon: const Icon(Icons.self_improvement_rounded),
                      label: Text(L.of(context).taskFocus),
                      onPressed: () {
                        Navigator.pop(context);
                        context.push('/zen/${task.id}');
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: Icon(done
                          ? Icons.undo_rounded
                          : Icons.check_rounded),
                      label: Text(done ? L.of(context).taskNotDone : L.of(context).taskMarkDone),
                      onPressed: () =>
                          ref.read(taskControllerProvider).toggle(task),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      icon: const Icon(Icons.edit_rounded),
                      label: Text(L.of(context).actionEdit),
                      onPressed: () {
                        Navigator.pop(context);
                        context.push('/task/${widget.taskId}');
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.center,
                child: TextButton.icon(
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: Colors.red),
                  label: Text(L.of(context).taskDelete,
                      style: TextStyle(color: Colors.red)),
                  onPressed: () => _confirmDelete(context, ref, task),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, Task task) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(L.of(context).taskDelete),
        content: Text('"${task.title}" will be permanently removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(L.of(context).actionCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(L.of(context).actionDelete),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(taskControllerProvider).delete(task.id);
      if (context.mounted) Navigator.of(context).maybePop();
    }
  }

  Widget _meta(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 5),
        Text(text, style: const TextStyle(fontSize: 13, color: Colors.grey)),
      ],
    );
  }
}

class _PriorityPill extends StatelessWidget {
  const _PriorityPill({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.flag_rounded, size: 13, color: color),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}

class _SubtaskTile extends StatelessWidget {
  const _SubtaskTile({required this.task, required this.subtaskIndex, required this.onToggle});
  
  final Task task;
  final int subtaskIndex;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final subtask = task.subtasks[subtaskIndex];
    return InkWell(
      onTap: onToggle,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(
          children: [
            Icon(
              subtask.isDone ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              color: subtask.isDone ? AppColors.success : Colors.grey.shade400,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                subtask.title,
                style: TextStyle(
                  fontSize: 15,
                  decoration: subtask.isDone ? TextDecoration.lineThrough : null,
                  color: subtask.isDone ? Colors.grey : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
