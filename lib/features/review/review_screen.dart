import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatting.dart';
import '../../models/enums.dart';
import '../../models/parsed_task_draft.dart';
import '../../models/subtask.dart';
import '../../models/task.dart';
import '../../providers/app_providers.dart';
import '../../widgets/category_chip.dart';
import '../tasks/task_controller.dart';
import 'review_args.dart';

class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key, required this.args});
  final ReviewArgs args;

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  late List<ParsedTaskDraft> _drafts;
  // A stable key per draft so editing text doesn't rebuild (and unfocus) the
  // field. Kept in sync with _drafts on reorder/delete.
  late List<Key> _keys;
  bool _saving = false;
  final FlutterTts _tts = FlutterTts();

  @override
  void initState() {
    super.initState();
    _drafts = [...widget.args.drafts];
    _keys = [for (final _ in _drafts) UniqueKey()];
    // Not called directly from initState: it reads `Localizations`, and
    // depending on an inherited widget before initState completes is a
    // framework error (hard assert in debug, undefined in release). By the
    // first frame the context is safe and the widget is mounted.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _speakSummary();
    });
  }

  Future<void> _speakSummary() async {
    if (_drafts.isEmpty) return;
    if (!ref.read(settingsProvider).spokenSummaryEnabled) return;
    final text = L.of(context).reviewSpoken(_drafts.length);
    // The summary is spoken in whatever language the UI is in; an Arabic
    // sentence read by an en-US voice is unintelligible.
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final tag = isArabic ? 'ar' : 'en-US';

    // Android ships the engine but not every voice: Arabic voice data is
    // often absent on budget phones, and `setLanguage` then silently leaves
    // the previous voice selected — so an Arabic sentence comes out read by
    // an English voice, which is worse than silence. Say nothing instead.
    try {
      if (await _tts.isLanguageAvailable(tag) != true) return;
      await _tts.setLanguage(tag);
      await _tts.setSpeechRate(0.5);
      await _tts.speak(text);
    } catch (_) {
      // A missing or misbehaving TTS engine must never break the screen the
      // user came here to use.
    }
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_drafts.isEmpty) {
      context.go('/');
      return;
    }
    setState(() => _saving = true);
    final now = DateTime.now();
    // Resolved as a list, not one by one: "بعدها" chains off the task before it.
    final times = resolveDraftTimes(_drafts, now: now);
    final tasks = <Task>[];
    for (var i = 0; i < _drafts.length; i++) {
      final d = _drafts[i];
      // The model no longer calculates dates. It returns the words the user
      // said and this resolves them locally, which is also what finally routes
      // a deadline ("قبل ٥") to `dueDate` instead of filing it as a start time.
      final when = times[i];
      tasks.add(Task(
        title: d.title,
        notes: d.notes,
        category: d.category,
        priority: d.priority,
        order: d.order == 0 ? i : d.order,
        subtasks: d.subtasks.map((s) => Subtask(title: s)).toList(),
        scheduledStart: when.scheduledStart,
        dueDate: when.dueDate,
        estimatedMinutes: d.estimatedMinutes,
        status: d.isDone ? TaskStatus.done : TaskStatus.pending,
        completedAt:
            d.isDone ? (when.scheduledStart ?? when.dueDate ?? now) : null,
        createdVia: CreatedVia.voice,
        createdAt: now,
      ));
    }
    await ref.read(taskControllerProvider).createMany(tasks);
    if (!mounted) return;
    context.go('/');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(L.of(context).reviewAdded(tasks.length)),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider).value ?? const [];
    // Resolved here rather than per card: a card cannot see the task before it,
    // and "بعدها" needs exactly that.
    final times = resolveDraftTimes(_drafts);
    return Scaffold(
      appBar: AppBar(
        title: Text(L.of(context).reviewTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.go('/'),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome_rounded,
                    color: AppColors.primary, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    L.of(context).reviewFound(_drafts.length),
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _drafts.isEmpty
                ? Center(child: Text(L.of(context).reviewNothingToAdd))
                : ReorderableListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                    itemCount: _drafts.length,
                    onReorder: (oldI, newI) => setState(() {
                      if (newI > oldI) newI--;
                      final item = _drafts.removeAt(oldI);
                      _drafts.insert(newI, item);
                      final k = _keys.removeAt(oldI);
                      _keys.insert(newI, k);
                    }),
                    itemBuilder: (context, i) {
                      final d = _drafts[i];
                      return Padding(
                        key: _keys[i],
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _DraftCard(
                          draft: d,
                          resolvedAt: times[i].scheduledStart ?? times[i].dueDate,
                          color: colorForCategory(
                              d.category, List.castFrom(categories)),
                          categoryNames: categories.isEmpty
                              ? const ['University', 'Work', 'Personal']
                              : categories.map((c) => c.name).toList(),
                          onChanged: (nd) => setState(() => _drafts[i] = nd),
                          onDelete: () => setState(() {
                            _drafts.removeAt(i);
                            _keys.removeAt(i);
                          }),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        color: Theme.of(context).scaffoldBackgroundColor,
        child: FilledButton.icon(
          onPressed: _saving ? null : _confirm,
          icon: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
              : const Icon(Icons.check_rounded),
          label: Text(_saving
              ? L.of(context).reviewSaving
              : L.of(context).reviewAddTasks(_drafts.length)),
        ),
      ),
    );
  }
}

class _DraftCard extends StatelessWidget {
  const _DraftCard({
    required this.draft,
    required this.resolvedAt,
    required this.color,
    required this.categoryNames,
    required this.onChanged,
    required this.onDelete,
  });

  final ParsedTaskDraft draft;

  /// The instant this draft resolves to, computed by the parent because a
  /// chained "بعدها" depends on the task before it.
  final DateTime? resolvedAt;
  final Color color;
  final List<String> categoryNames;
  final ValueChanged<ParsedTaskDraft> onChanged;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.drag_indicator_rounded,
                    color: Colors.grey.shade400, size: 20),
                if (draft.isDone)
                  const Padding(
                    padding: EdgeInsets.only(right: 8.0, left: 4.0),
                    child: Icon(Icons.check_circle_rounded, color: AppColors.success, size: 20),
                  ),
                Expanded(
                  child: TextFormField(
                    initialValue: draft.title,
                    decoration: const InputDecoration(
                      isDense: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600),
                    onChanged: (v) => onChanged(draft.copyWith(title: v)),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: AppColors.danger),
                  onPressed: onDelete,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _PriorityPicker(
                  priority: draft.priority,
                  onChanged: (p) => onChanged(draft.copyWith(priority: p)),
                ),
                _CategoryPicker(
                  value: draft.category,
                  options: categoryNames,
                  color: color,
                  onChanged: (c) => onChanged(draft.copyWith(category: c)),
                ),
                _TimePicker(
                  // Shows the locally-resolved time, not the raw phrase — the
                  // user needs to see the actual instant to be able to correct
                  // it, which is the entire point of this screen.
                  value: resolvedAt,
                  // Editing it by hand overrides the spoken phrase outright:
                  // clearing rawWhen stops the resolver from putting the old
                  // value back on the next rebuild.
                  onChanged: (dt) => onChanged(draft.copyWith(
                    rawWhen: null,
                    whenKind: dt == null ? 'none' : 'start',
                    scheduledStart: dt?.toIso8601String(),
                  )),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PriorityPicker extends StatelessWidget {
  const _PriorityPicker({required this.priority, required this.onChanged});
  final int priority;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<int>(
      onSelected: onChanged,
      itemBuilder: (context) => [
        PopupMenuItem(value: 1, child: Text(L.of(context).priorityHigh)),
        PopupMenuItem(value: 2, child: Text(L.of(context).priorityMedium)),
        PopupMenuItem(value: 3, child: Text(L.of(context).priorityLow)),
      ],
      child: _pill(
        Icons.flag_rounded,
        priority.priorityLabel(L.of(context)),
        Fmt.priorityColor(priority),
      ),
    );
  }
}

class _CategoryPicker extends StatelessWidget {
  const _CategoryPicker({
    required this.value,
    required this.options,
    required this.color,
    required this.onChanged,
  });
  final String value;
  final List<String> options;
  final Color color;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: onChanged,
      itemBuilder: (_) =>
          options
              .map((o) => PopupMenuItem(
                  value: o, child: Text(categoryLabel(o, L.of(context)))))
              .toList(),
      child: _pill(
          Icons.label_rounded, categoryLabel(value, L.of(context)), color),
    );
  }
}

class _TimePicker extends StatelessWidget {
  const _TimePicker({required this.value, required this.onChanged});
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final now = DateTime.now();
        final base = value ?? now;
        final picked = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.fromDateTime(base),
        );
        if (picked != null) {
          onChanged(DateTime(
              base.year, base.month, base.day, picked.hour, picked.minute));
        }
      },
      child: _pill(
        Icons.schedule_rounded,
        value == null ? L.of(context).reviewSetTime : Fmt.time(value),
        AppColors.primary,
      ),
    );
  }
}

Widget _pill(IconData icon, String text, Color color) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(text,
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600, color: color)),
      ],
    ),
  );
}
