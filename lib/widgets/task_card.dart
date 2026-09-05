import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../core/utils/formatting.dart';
import '../l10n/app_localizations.dart';
import '../models/task.dart';
import '../models/task_category.dart';
import 'category_chip.dart';

/// A single task row used across Home, Calendar, and detail lists.
///
/// Long-press reveals a delete button. Provide [onDelete] to enable it.
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.categories,
    required this.onToggle,
    this.onTap,
    this.onDelete,
    this.index,
  });

  final Task task;
  final List<TaskCategory> categories;
  final VoidCallback onToggle;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final int? index;

  @override
  Widget build(BuildContext context) {
    // The entrance animation lives in this stateless wrapper so it plays once
    // and is not replayed when the body toggles its delete reveal.
    return _TaskCardBody(
      task: task,
      categories: categories,
      onToggle: onToggle,
      onTap: onTap,
      onDelete: onDelete,
      index: index,
    ).animate().fadeIn(duration: 250.ms).slideY(begin: 0.08, end: 0);
  }
}

class _TaskCardBody extends StatefulWidget {
  const _TaskCardBody({
    required this.task,
    required this.categories,
    required this.onToggle,
    required this.onTap,
    required this.onDelete,
    required this.index,
  });

  final Task task;
  final List<TaskCategory> categories;
  final VoidCallback onToggle;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final int? index;

  @override
  State<_TaskCardBody> createState() => _TaskCardBodyState();
}

class _TaskCardBodyState extends State<_TaskCardBody> {
  bool _revealed = false;

  void _onLongPress() {
    if (widget.onDelete == null) return;
    HapticFeedback.mediumImpact();
    setState(() => _revealed = true);
  }

  void _handleTap() {
    // While the delete button is showing, a tap just hides it again.
    if (_revealed) {
      setState(() => _revealed = false);
      return;
    }
    widget.onTap?.call();
  }

  Future<void> _confirmDelete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(L.of(context).taskDelete),
        content: Text(L.of(context).taskDeleteConfirm(widget.task.title)),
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
      widget.onDelete?.call();
    } else {
      // Keep the card; collapse the reveal.
      if (mounted) setState(() => _revealed = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = colorForCategory(widget.task.category, widget.categories);
    final priorityColor = Fmt.priorityColor(widget.task.priority);
    final done = widget.task.isDone;

    return Card(
      child: InkWell(
        onTap: _handleTap,
        onLongPress: _onLongPress,
        borderRadius: BorderRadius.circular(20),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Priority accent bar
              Container(
                width: 6,
                decoration: BoxDecoration(
                  color: done ? Colors.grey.shade400 : priorityColor,
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(20),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.task.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                decoration: done
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: done
                                    ? Theme.of(context).disabledColor
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                CategoryChip(
                                    name: widget.task.category, color: color),
                                if (widget.task.scheduledStart != null)
                                  _meta(Icons.schedule_rounded,
                                      Fmt.time(widget.task.scheduledStart)),
                                if (widget.task.estimatedMinutes != null)
                                  _meta(Icons.timelapse_rounded,
                                      Fmt.duration(widget.task.estimatedMinutes, L.of(context))),
                                if (widget.task.subtasks.isNotEmpty)
                                  _meta(Icons.subdirectory_arrow_right_rounded,
                                      L.of(context).taskSubtaskProgress(
                                          widget.task.subtasks.where((s) => s.isDone).length,
                                          widget.task.subtasks.length)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Delete button slides in on long-press.
                      AnimatedSize(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOut,
                        child: _revealed && widget.onDelete != null
                            ? IconButton(
                                tooltip: L.of(context).actionDelete,
                                onPressed: _confirmDelete,
                                icon: const Icon(Icons.delete_rounded,
                                    color: Colors.red),
                              )
                            : const SizedBox.shrink(),
                      ),
                      _CheckButton(done: done, color: color, onTap: widget.onToggle),
                      if (widget.index != null && !done) ...[
                        const SizedBox(width: 4),
                        ReorderableDragStartListener(
                          index: widget.index!,
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                            child: Icon(Icons.drag_indicator_rounded, color: Colors.grey, size: 24),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _meta(IconData icon, String text) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: Colors.grey),
        const SizedBox(width: 3),
        Text(text, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}

class _CheckButton extends StatelessWidget {
  const _CheckButton({
    required this.done,
    required this.color,
    required this.onTap,
  });

  final bool done;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      icon: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? color : Colors.transparent,
          border: Border.all(color: done ? color : Colors.grey, width: 2),
        ),
        child: done
            ? const Icon(Icons.check_rounded, size: 18, color: Colors.white)
            : null,
      ),
    );
  }
}
