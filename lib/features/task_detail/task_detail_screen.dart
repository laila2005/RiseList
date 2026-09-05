import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatting.dart';
import '../../models/enums.dart';
import '../../models/task.dart';
import '../../models/recurrence_rule.dart';
import 'package:flutter/services.dart';
import '../../providers/app_providers.dart';
import '../../models/subtask.dart';
import '../../widgets/category_chip.dart';
import '../tasks/task_controller.dart';

class TaskDetailScreen extends ConsumerStatefulWidget {
  const TaskDetailScreen({super.key, this.taskId});
  final String? taskId;

  @override
  ConsumerState<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends ConsumerState<TaskDetailScreen> {
  final _title = TextEditingController();
  final _notes = TextEditingController();
  final _minutes = TextEditingController();
  String _category = 'Personal';
  int _priority = 2;
  DateTime? _scheduled;
  RecurrenceFrequency _recurFreq = RecurrenceFrequency.none;
  List<int> _recurWeekdays = [];
  DateTime? _recurEnd;
  List<Subtask> _subtasks = [];
  bool _loaded = false;
  Task? _existing;

  bool get _isEdit => widget.taskId != null;

  void _hydrate(Task t) {
    if (_loaded) return;
    _existing = t;
    _title.text = t.title;
    _notes.text = t.notes;
    _minutes.text = t.estimatedMinutes?.toString() ?? '';
    _category = t.category;
    _priority = t.priority;
    _scheduled = t.scheduledStart;
    _recurFreq = t.recurrence?.frequency ?? RecurrenceFrequency.none;
    _recurWeekdays = List.from(t.recurrence?.weekdays ?? []);
    _recurEnd = t.recurrence?.endDate;
    _subtasks = List.from(t.subtasks);
    _loaded = true;
  }

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    _minutes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_title.text.trim().isEmpty) return;
    final controller = ref.read(taskControllerProvider);
    final minutes = int.tryParse(_minutes.text.trim());
    final rec = _recurFreq == RecurrenceFrequency.none
        ? null
        : RecurrenceRule(
            frequency: _recurFreq,
            weekdays: _recurWeekdays,
            endDate: _recurEnd,
          );

    if (_isEdit && _existing != null) {
      await controller.update(_existing!.copyWith(
        title: _title.text.trim(),
        notes: _notes.text.trim(),
        category: _category,
        priority: _priority,
        scheduledStart: _scheduled,
        estimatedMinutes: minutes,
        recurrence: rec,
        subtasks: _subtasks,
      ));
    } else {
      await controller.create(Task(
        title: _title.text.trim(),
        notes: _notes.text.trim(),
        category: _category,
        priority: _priority,
        scheduledStart: _scheduled,
        estimatedMinutes: minutes,
        recurrence: rec,
        subtasks: _subtasks,
        createdVia: CreatedVia.manual,
        createdAt: DateTime.now(),
      ));
    }
    if (mounted) context.pop();
  }

  Future<void> _delete() async {
    if (_existing == null) return;
    await ref.read(taskControllerProvider).delete(_existing!.id);
    if (mounted) context.pop();
  }

  Future<void> _addToCalendar() async {
    if (_title.text.isEmpty || _scheduled == null) return;
    final minutes = int.tryParse(_minutes.text.trim()) ?? 30;
    
    try {
      const channel = MethodChannel('com.lmtech.voca/calendar');
      await channel.invokeMethod('addToCalendar', {
        'title': _title.text.trim(),
        'description': _notes.text.trim(),
        'startDate': _scheduled!.millisecondsSinceEpoch,
        'endDate': _scheduled!.add(Duration(minutes: minutes)).millisecondsSinceEpoch,
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(L.of(context).taskCalendarFailed)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final categoryNames = categories.isEmpty
        ? const ['University', 'Work', 'Personal']
        : categories.map((c) => c.name).toList();

    if (_isEdit) {
      final tasks = ref.watch(tasksProvider).value ?? const [];
      final found = tasks.where((t) => t.id == widget.taskId).firstOrNull;
      if (found != null) _hydrate(found);
    }
    if (!categoryNames.contains(_category)) _category = categoryNames.first;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? L.of(context).taskEditTitle : L.of(context).taskNewTitle),
        actions: [
          if (_isEdit)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded,
                  color: AppColors.danger),
              onPressed: _delete,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _title,
            decoration: InputDecoration(
              labelText: L.of(context).taskTitleField,
              prefixIcon: Icon(Icons.task_alt_rounded),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notes,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: L.of(context).taskNotesField,
              prefixIcon: Icon(Icons.notes_rounded),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: InputDecoration(
              labelText: L.of(context).taskCategory,
              prefixIcon: Icon(Icons.label_rounded),
            ),
            items: categoryNames
                .map((c) => DropdownMenuItem(
                    value: c, child: Text(categoryLabel(c, L.of(context)))))
                .toList(),
            onChanged: (v) => setState(() => _category = v ?? _category),
          ),
          SizedBox(height: 16),
          Text(L.of(context).taskPriority, style: TextStyle(fontWeight: FontWeight.w600)),
          SizedBox(height: 8),
          SegmentedButton<int>(
            segments: [
              ButtonSegment(value: 1, label: Text(L.of(context).priorityHigh)),
              ButtonSegment(value: 2, label: Text(L.of(context).priorityMedium)),
              ButtonSegment(value: 3, label: Text(L.of(context).priorityLow)),
            ],
            selected: {_priority},
            onSelectionChanged: (s) => setState(() => _priority = s.first),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: Icon(Icons.schedule_rounded),
                  label: Text(_scheduled == null
                      ? L.of(context).reviewSetTime
                      : Fmt.dayAndTime(_scheduled!, L.of(context))),
                  onPressed: _pickDateTime,
                ),
              ),
              if (_scheduled != null)
                IconButton(
                  icon: const Icon(Icons.clear_rounded),
                  onPressed: () => setState(() => _scheduled = null),
                ),
            ],
          ),
          if (_scheduled != null) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: Icon(Icons.calendar_month_rounded),
              label: Text(L.of(context).taskAddToCalendar),
              onPressed: _addToCalendar,
            ),
          ],
          const SizedBox(height: 16),
          DropdownButtonFormField<RecurrenceFrequency>(
            initialValue: _recurFreq,
            decoration: InputDecoration(
              labelText: L.of(context).taskRepeat,
              prefixIcon: Icon(Icons.repeat_rounded),
            ),
            items: [
              DropdownMenuItem(value: RecurrenceFrequency.none, child: Text(L.of(context).repeatNone)),
              DropdownMenuItem(value: RecurrenceFrequency.daily, child: Text(L.of(context).repeatDaily)),
              DropdownMenuItem(value: RecurrenceFrequency.weekly, child: Text(L.of(context).repeatWeekly)),
            ],
            onChanged: (v) => setState(() => _recurFreq = v ?? RecurrenceFrequency.none),
          ),
          if (_recurFreq == RecurrenceFrequency.weekly) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: List.generate(7, (i) {
                final day = i + 1; // 1 = Monday
                final isSelected = _recurWeekdays.contains(day);
                return FilterChip(
                  label: Text(['M', 'T', 'W', 'T', 'F', 'S', 'S'][i]),
                  selected: isSelected,
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        _recurWeekdays.add(day);
                      } else {
                        _recurWeekdays.remove(day);
                      }
                    });
                  },
                );
              }),
            ),
          ],
          if (_recurFreq != RecurrenceFrequency.none) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: Icon(Icons.event_busy_rounded),
                    label: Text(_recurEnd == null
                        ? L.of(context).taskRepeatsForever
                        : L.of(context).taskEndsOn('${_recurEnd!.day}/${_recurEnd!.month}/${_recurEnd!.year}')),
                    onPressed: () async {
                      final now = DateTime.now();
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _recurEnd ?? now.add(const Duration(days: 14)),
                        firstDate: now,
                        lastDate: now.add(const Duration(days: 365 * 3)),
                      );
                      if (picked != null) setState(() => _recurEnd = picked);
                    },
                  ),
                ),
                if (_recurEnd != null)
                  IconButton(
                    icon: Icon(Icons.clear_rounded),
                    tooltip: L.of(context).taskRemoveEndDate,
                    onPressed: () => setState(() => _recurEnd = null),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _minutes,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: L.of(context).taskEstimatedMinutes,
              prefixIcon: Icon(Icons.timelapse_rounded),
            ),
          ),
          SizedBox(height: 16),
          Text(L.of(context).taskSubtasksField, style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          if (_subtasks.isNotEmpty)
            ..._subtasks.asMap().entries.map((e) {
              final i = e.key;
              final val = e.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Checkbox(
                      value: val.isDone,
                      onChanged: (checked) {
                        setState(() {
                          _subtasks[i] = val.copyWith(isDone: checked ?? false);
                        });
                      },
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        initialValue: val.title,
                        style: TextStyle(
                          decoration: val.isDone ? TextDecoration.lineThrough : null,
                          color: val.isDone ? Colors.grey : null,
                        ),
                        decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.all(12)),
                        onChanged: (v) => _subtasks[i] = val.copyWith(title: v),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 20),
                      onPressed: () => setState(() => _subtasks.removeAt(i)),
                    ),
                  ],
                ),
              );
            }),
          TextButton.icon(
            onPressed: () => setState(() => _subtasks.add(const Subtask(title: ''))),
            icon: Icon(Icons.add_rounded),
            label: Text(L.of(context).taskAddSubtask),
            style: TextButton.styleFrom(alignment: Alignment.centerLeft),
          ),
          SizedBox(height: 28),
          FilledButton(
            onPressed: _save,
            child: Text(_isEdit ? L.of(context).taskSaveChanges : L.of(context).taskAdd),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _scheduled ?? now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_scheduled ?? now),
    );
    if (time == null) return;
    setState(() => _scheduled =
        DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }
}
