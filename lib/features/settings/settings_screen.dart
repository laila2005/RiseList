import 'package:firebase_auth/firebase_auth.dart';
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
        body: 'Open RiseList and plan your day with your voice. You\'ve got this!',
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
          _ProfileHeader(
            name: profile?.name ?? 'You',
            email: profile?.email ?? '',
            streak: profile?.currentStreak ?? 0,
          ),
          const SizedBox(height: 20),
          _sectionTitle('Appearance', Icons.palette_rounded),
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
          const SizedBox(height: 18),
          _sectionTitle('Reminders & motivation', Icons.notifications_active_rounded),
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
          const SizedBox(height: 18),
          _sectionTitle('Categories', Icons.label_rounded),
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
          const SizedBox(height: 18),
          _sectionTitle('Smart Routines', Icons.auto_awesome_rounded),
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
                      separatorBuilder: (_, _) => const Divider(height: 1),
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
          const SizedBox(height: 18),
          _sectionTitle('AI & extras', Icons.smart_toy_rounded),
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
                      color: AppColors.primary.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Unlock unlimited voice notes — completely free!',
                          style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 13),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '1. Tap "Get free API key" to open Google AI Studio (100% free and secure).\n'
                          '2. Sign in with your Google account.\n'
                          '3. Tap "Create API Key" and copy it.\n'
                          '4. Paste it below and tap Save to remove all limits!',
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade700, height: 1.4),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.open_in_new_rounded, size: 18),
                          label: const Text('Get free API key'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                          ),
                          onPressed: () async {
                            final url =
                                Uri.parse('https://aistudio.google.com/app/apikey');
                            await launchUrl(url,
                                mode: LaunchMode.externalApplication);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _ApiKeyField(
                    initialValue: settings.customGeminiKey,
                    onSave: (val) => _save(
                      ref,
                      settings.copyWith(
                          customGeminiKey: val.isEmpty ? null : val),
                    ),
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
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => _confirmDeleteAccount(context, ref),
            child: Text('Delete account',
                style: TextStyle(color: Colors.grey.shade600)),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteAccount(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete account?'),
        content: const Text(
          'This permanently deletes your account and ALL your tasks, '
          'categories and settings. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete everything'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;

    try {
      // Delete the user's data first (satisfies the data-deletion requirement),
      // then remove the auth account.
      await ref.read(firestoreServiceProvider).deleteAllUserData(uid);
      await ref.read(authServiceProvider).deleteAccount();
      // Deleting the auth user signs them out; router redirects to /auth.
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        // Data is already gone; ask them to sign in again to finish.
        await ref.read(authServiceProvider).signOut();
        router.go('/auth');
        messenger.showSnackBar(const SnackBar(
          content: Text(
            'Your data was deleted. Please sign in once more to finish removing your account.',
          ),
        ));
        return;
      }
      messenger.showSnackBar(
        SnackBar(content: Text('Could not delete account: ${e.message}')),
      );
    }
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

  Widget _sectionTitle(String t, IconData icon) => Padding(
        padding: const EdgeInsets.fromLTRB(6, 0, 0, 10),
        child: Row(
          children: [
            Icon(icon, size: 17, color: AppColors.primary),
            const SizedBox(width: 7),
            Text(
              t.toUpperCase(),
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
                fontSize: 12.5,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      );
}

/// Editable API-key field with an explicit Save button + saved confirmation,
/// so the user always knows their key was stored (no silent auto-save).
class _ApiKeyField extends StatefulWidget {
  const _ApiKeyField({required this.initialValue, required this.onSave});
  final String? initialValue;
  final Future<void> Function(String value) onSave;

  @override
  State<_ApiKeyField> createState() => _ApiKeyFieldState();
}

class _ApiKeyFieldState extends State<_ApiKeyField> {
  late final TextEditingController _controller;
  late String _savedValue;
  bool _saving = false;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _savedValue = widget.initialValue ?? '';
    _controller = TextEditingController(text: _savedValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _dirty => _controller.text.trim() != _savedValue;

  Future<void> _save() async {
    final value = _controller.text.trim();
    setState(() => _saving = true);
    await widget.onSave(value);
    if (!mounted) return;
    setState(() {
      _savedValue = value;
      _saving = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(value.isEmpty
            ? 'API key removed.'
            : 'API key saved — limits removed 🎉'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasSavedKey = _savedValue.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          obscureText: _obscure,
          autocorrect: false,
          enableSuggestions: false,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: 'Custom Gemini API Key',
            hintText: 'AIzaSy...',
            border: const OutlineInputBorder(),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            suffixIcon: IconButton(
              icon: Icon(
                  _obscure ? Icons.visibility_rounded : Icons.visibility_off_rounded),
              tooltip: _obscure ? 'Show' : 'Hide',
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
          ),
        ),
        if (hasSavedKey && !_dirty) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.check_circle_rounded,
                  color: AppColors.success, size: 18),
              const SizedBox(width: 6),
              const Expanded(
                child: Text('Key active — unlimited voice notes',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: AppColors.success,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600)),
              ),
              TextButton(
                onPressed: _saving
                    ? null
                    : () {
                        _controller.clear();
                        _save();
                      },
                child: Text('Remove',
                    style: TextStyle(color: Colors.grey.shade600)),
              ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: (_saving || !_dirty) ? null : _save,
          icon: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
              : const Icon(Icons.save_rounded, size: 18),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          label: Text(_saving
              ? 'Saving…'
              : _dirty
                  ? 'Save API key'
                  : (hasSavedKey ? 'Saved' : 'Save API key')),
        ),
      ],
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.name,
    required this.email,
    required this.streak,
  });
  final String name;
  final String email;
  final int streak;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.28),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white,
            child: Text(
              name.isEmpty ? '?' : name[0].toUpperCase(),
              style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                  fontSize: 24),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  email.isEmpty ? 'Guest account' : email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.85)),
                ),
                if (streak > 0) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.local_fire_department_rounded,
                            color: Colors.white, size: 16),
                        const SizedBox(width: 4),
                        Text('$streak-day streak',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 12.5)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
