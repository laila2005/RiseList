import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../models/app_settings.dart';
import '../../models/task_category.dart';
import '../../providers/app_providers.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_providers.dart';
import '../../services/firestore_service.dart';
import '../../services/notification_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _save(WidgetRef ref, AppSettings settings) async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    await ref.read(firestoreServiceProvider).updateSettings(uid, settings.toJson());
    // Keep the morning briefing in sync.
    final notif = ref.read(notificationServiceProvider);
    if (settings.morningBriefingEnabled) {
      final parts = settings.morningBriefingTime.split(':');
      await notif.scheduleMorningBriefing(
        hour: int.tryParse(parts[0]) ?? 7,
        minute: int.tryParse(parts.length > 1 ? parts[1] : '30') ?? 30,
        body: 'Open Quick Note and plan your day with your voice. You\'ve got this!',
      );
    } else {
      await notif.cancelMorningBriefing();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final profile = ref.watch(userProfileProvider);
    final categories = ref.watch(categoriesProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          _ProfileTile(name: profile?.name ?? 'You', email: profile?.email ?? ''),
          const SizedBox(height: 8),
          _sectionTitle('Appearance'),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.palette_rounded),
                  title: const Text('Theme'),
                  trailing: DropdownButton<String>(
                    value: settings.themeMode,
                    underline: const SizedBox.shrink(),
                    items: const [
                      DropdownMenuItem(value: 'system', child: Text('System')),
                      DropdownMenuItem(value: 'light', child: Text('Light')),
                      DropdownMenuItem(value: 'dark', child: Text('Dark')),
                    ],
                    onChanged: (v) =>
                        _save(ref, settings.copyWith(themeMode: v ?? 'system')),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _sectionTitle('Reminders & motivation'),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_active_rounded),
                  title: const Text('Task reminders'),
                  subtitle: const Text('Get nudged before each task'),
                  value: settings.remindersEnabled,
                  onChanged: (v) =>
                      _save(ref, settings.copyWith(remindersEnabled: v)),
                ),
                ListTile(
                  enabled: settings.remindersEnabled,
                  leading: const Icon(Icons.timer_rounded),
                  title: const Text('Remind me before'),
                  trailing: DropdownButton<int>(
                    value: settings.reminderLeadMinutes,
                    underline: const SizedBox.shrink(),
                    items: const [5, 10, 15, 30, 60]
                        .map((m) =>
                            DropdownMenuItem(value: m, child: Text('$m min')))
                        .toList(),
                    onChanged: settings.remindersEnabled
                        ? (v) => _save(
                            ref, settings.copyWith(reminderLeadMinutes: v ?? 15))
                        : null,
                  ),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.wb_sunny_rounded),
                  title: const Text('Morning briefing'),
                  subtitle: Text('Daily at ${settings.morningBriefingTime}'),
                  value: settings.morningBriefingEnabled,
                  onChanged: (v) =>
                      _save(ref, settings.copyWith(morningBriefingEnabled: v)),
                ),
                ListTile(
                  enabled: settings.morningBriefingEnabled,
                  leading: const Icon(Icons.schedule_rounded),
                  title: const Text('Briefing time'),
                  trailing: Text(settings.morningBriefingTime),
                  onTap: settings.morningBriefingEnabled
                      ? () async {
                          final parts = settings.morningBriefingTime.split(':');
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay(
                              hour: int.tryParse(parts[0]) ?? 7,
                              minute:
                                  int.tryParse(parts.length > 1 ? parts[1] : '30') ??
                                      30,
                            ),
                          );
                          if (picked != null) {
                            final t =
                                '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                            _save(ref,
                                settings.copyWith(morningBriefingTime: t));
                          }
                        }
                      : null,
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.emoji_emotions_rounded),
                  title: const Text('Encouraging messages'),
                  value: settings.motivationEnabled,
                  onChanged: (v) =>
                      _save(ref, settings.copyWith(motivationEnabled: v)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _sectionTitle('Categories'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final c in categories)
                        InputChip(
                          label: Text(c.name),
                          avatar: CircleAvatar(
                              backgroundColor: AppColors.fromHex(c.colorHex),
                              radius: 6),
                          onDeleted: c.isDefault
                              ? null
                              : () => ref
                                  .read(firestoreServiceProvider)
                                  .deleteCategory(
                                      ref.read(currentUidProvider)!, c.id),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add category'),
                    onPressed: () => _addCategory(context, ref, categories.length),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _sectionTitle('Smart Routines'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Say "start [routine name]" to auto-create these tasks.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 8),
                  if (settings.routines.isNotEmpty)
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: settings.routines.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, i) {
                        final key = settings.routines.keys.elementAt(i);
                        final val = settings.routines.values.elementAt(i);
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(key, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(val, maxLines: 2, overflow: TextOverflow.ellipsis),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit_rounded, size: 20),
                                onPressed: () => _editRoutine(context, ref, settings, key, val),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_rounded, size: 20, color: AppColors.danger),
                                onPressed: () {
                                  final r = Map<String, String>.from(settings.routines)..remove(key);
                                  _save(ref, settings.copyWith(routines: r));
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  TextButton.icon(
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add routine'),
                    onPressed: () => _editRoutine(context, ref, settings, null, null),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _sectionTitle('AI Configuration'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ListTile(
                    leading: const Icon(Icons.widgets_rounded),
                    title: const Text('Widget Customization'),
                    subtitle: const Text('Change colors, styles, and data scope'),
                    onTap: () => context.push('/settings/widgets'),
                  ),
                  const Divider(),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.withValues(alpha: 0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Unlock unlimited voice notes completely for free!',
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue, fontSize: 13),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '1. Tap the blue button below to open Google AI Studio (it is 100% free and secure).\n'
                          '2. Sign in with your Google account.\n'
                          '3. Tap "Create API Key" and copy the key.\n'
                          '4. Paste it below to remove all limits!',
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade700, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    initialValue: settings.customGeminiKey,
                    decoration: const InputDecoration(
                      labelText: 'Custom Gemini API Key',
                      hintText: 'AIzaSy...',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    ),
                    onChanged: (val) {
                      _save(ref, settings.copyWith(customGeminiKey: val.trim().isEmpty ? null : val.trim()));
                    },
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    icon: const Icon(Icons.key_rounded, size: 18),
                    label: const Text('Get Free API Key (1-Click)'),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () async {
                      final url = Uri.parse('https://aistudio.google.com/app/apikey');
                      await launchUrl(url, mode: LaunchMode.externalApplication);
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            icon: const Icon(Icons.logout_rounded, color: AppColors.danger),
            label: const Text('Sign out',
                style: TextStyle(color: AppColors.danger)),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: const BorderSide(color: AppColors.danger),
              shape:
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: () async {
              await ref.read(authServiceProvider).signOut();
              if (context.mounted) context.go('/auth');
            },
          ),
        ],
      ),
    );
  }

  Future<void> _editRoutine(BuildContext context, WidgetRef ref, AppSettings settings, String? initialName, String? initialTasks) async {
    final nameController = TextEditingController(text: initialName);
    final tasksController = TextEditingController(text: initialTasks);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(initialName == null ? 'New Routine' : 'Edit Routine'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Routine Name (e.g., Morning)'),
              autofocus: initialName == null,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: tasksController,
              decoration: const InputDecoration(labelText: 'Tasks (comma separated)'),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              final name = nameController.text.trim();
              final tasks = tasksController.text.trim();
              if (name.isNotEmpty && tasks.isNotEmpty) {
                final r = Map<String, String>.from(settings.routines);
                if (initialName != null && initialName != name) {
                  r.remove(initialName);
                }
                r[name] = tasks;
                _save(ref, settings.copyWith(routines: r));
              }
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _addCategory(
      BuildContext context, WidgetRef ref, int index) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New category'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'e.g. Fitness'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              child: const Text('Add')),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;
    final color =
        AppColors.categoryPalette[index % AppColors.categoryPalette.length];
    final hex =
        '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    await ref.read(firestoreServiceProvider).addCategory(
          ref.read(currentUidProvider)!,
          TaskCategory(name: name, colorHex: hex),
        );
  }

  Widget _sectionTitle(String t) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 0, 8),
        child: Text(t,
            style: const TextStyle(
                fontWeight: FontWeight.w700, color: AppColors.primary)),
      );
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({required this.name, required this.email});
  final String name;
  final String email;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.primary,
          child: Text(
            name.isEmpty ? '?' : name[0].toUpperCase(),
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w700, fontSize: 20),
          ),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(email.isEmpty ? 'Guest account' : email),
      ),
    );
  }
}
