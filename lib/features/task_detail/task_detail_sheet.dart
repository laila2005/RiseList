import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/formatting.dart';
import '../../models/task.dart';
import '../../providers/app_providers.dart';
import '../../widgets/category_chip.dart';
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

class _TaskDetailSheet extends ConsumerWidget {
  const _TaskDetailSheet({required this.taskId});
  final String taskId;

  static const _priorityLabels = ['', 'High', 'Medium', 'Low'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(tasksProvider).value ?? const <Task>[];
    final task = tasks.where((t) => t.id == taskId).firstOrNull;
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
                    label: _priorityLabels[task.priority],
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
                        Text('Done',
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
                      '${Fmt.dayLabel(task.scheduledStart!)}, '
                          '${Fmt.time(task.scheduledStart)}',
                    ),
                  if (task.estimatedMinutes != null)
                    _meta(Icons.timelapse_rounded,
                        Fmt.duration(task.estimatedMinutes)),
                  if (task.scheduledStart == null &&
                      task.estimatedMinutes == null)
                    _meta(Icons.event_busy_rounded, 'No time set'),
                ],
              ),
              const SizedBox(height: 18),
              Text('Notes',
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
                  hasNotes ? task.notes.trim() : 'No notes yet.',
                  style: TextStyle(
                    height: 1.4,
                    fontStyle: hasNotes ? FontStyle.normal : FontStyle.italic,
                    color: hasNotes ? null : Colors.grey,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: Icon(done
                          ? Icons.undo_rounded
                          : Icons.check_rounded),
                      label: Text(done ? 'Not done' : 'Mark done'),
                      onPressed: () =>
                          ref.read(taskControllerProvider).toggle(task),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      icon: const Icon(Icons.edit_rounded),
                      label: const Text('Edit'),
                      onPressed: () {
                        Navigator.pop(context);
                        context.push('/task/$taskId');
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
                  label: const Text('Delete task',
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
        title: const Text('Delete task?'),
        content: Text('"${task.title}" will be permanently removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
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
