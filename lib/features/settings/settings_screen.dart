import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../../models/app_settings.dart';
import '../../models/task_category.dart';
import '../../providers/app_providers.dart';
import '../../services/ai_quota_service.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_providers.dart';
import '../../services/firestore_service.dart';
import '../../services/notification_service.dart';
import '../../widgets/category_chip.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _save(
      BuildContext context, WidgetRef ref, AppSettings settings) async {
    // Read the localised notification body before any await — context must not
    // be used across an async gap.
    final briefingBody = L.of(context).briefingBody;
    final briefingTitle = L.of(context).notifGoodMorning;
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
        title: briefingTitle,
        body: briefingBody,
        startRecording: settings.autoStartRecording,
      );
    } else {
      await notif.cancelMorningBriefing();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = L.of(context);
    final settings = ref.watch(settingsProvider);
    final profile = ref.watch(userProfileProvider);
    final categories = ref.watch(categoriesProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(title: Text(l.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        children: [
          _ProfileHeader(
            name: profile?.name ?? 'You',
            email: profile?.email ?? '',
            streak: profile?.currentStreak ?? 0,
          ),
          const SizedBox(height: 20),
          _sectionTitle(l.settingsSectionAppearance, Icons.palette_rounded),
          Card(
            child: Column(
              children: [
                _choiceRow(
                  context,
                  icon: Icons.palette_rounded,
                  title: l.settingsTheme,
                  value: switch (settings.themeMode) {
                    'light' => l.settingsThemeLight,
                    'dark' => l.settingsThemeDark,
                    _ => l.settingsThemeSystem,
                  },
                  options: [
                    (value: 'system', label: l.settingsThemeSystem),
                    (value: 'light', label: l.settingsThemeLight),
                    (value: 'dark', label: l.settingsThemeDark),
                  ],
                  onChanged: (v) =>
                      _save(context, ref, settings.copyWith(themeMode: v)),
                ),
                _choiceRow(
                  context,
                  icon: Icons.translate_rounded,
                  title: l.settingsLanguage,
                  value: switch (settings.languageCode) {
                    'en' => 'English',
                    'ar' => 'العربية',
                    _ => l.settingsLanguageSystem,
                  },
                  // Language names stay in their own language — that is how a
                  // person scanning for their language finds it.
                  options: [
                    (value: 'system', label: l.settingsLanguageSystem),
                    (value: 'en', label: 'English'),
                    (value: 'ar', label: 'العربية'),
                  ],
                  onChanged: (v) =>
                      _save(context, ref, settings.copyWith(languageCode: v)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _sectionTitle(l.settingsSectionReminders, Icons.notifications_active_rounded),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_active_rounded),
                  title: Text(l.settingsTaskReminders),
                  subtitle: Text(l.settingsTaskRemindersBody),
                  value: settings.remindersEnabled,
                  onChanged: (v) =>
                      _save(context, ref, settings.copyWith(remindersEnabled: v)),
                ),
                Opacity(
                  opacity: settings.remindersEnabled ? 1 : 0.4,
                  child: IgnorePointer(
                    ignoring: !settings.remindersEnabled,
                    child: _choiceRow(
                      context,
                      icon: Icons.timer_rounded,
                      title: l.settingsRemindBefore,
                      value: l.settingsMinutes(settings.reminderLeadMinutes),
                      options: [
                        for (final m in const [5, 10, 15, 30, 60])
                          (value: '$m', label: l.settingsMinutes(m)),
                      ],
                      onChanged: (v) => _save(context, ref,
                          settings.copyWith(reminderLeadMinutes: int.parse(v))),
                    ),
                  ),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.wb_sunny_rounded),
                  title: Text(l.settingsMorningBriefing),
                  subtitle: Text(l.settingsMorningBriefingBody(settings.morningBriefingTime)),
                  value: settings.morningBriefingEnabled,
                  onChanged: (v) =>
                      _save(context, ref, settings.copyWith(morningBriefingEnabled: v)),
                ),
                ListTile(
                  enabled: settings.morningBriefingEnabled,
                  leading: const Icon(Icons.schedule_rounded),
                  title: Text(l.settingsBriefingTime),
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
                          // context is used after an await, so re-check it.
                          if (picked != null && context.mounted) {
                            final t =
                                '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
                            _save(context, ref,
                                settings.copyWith(morningBriefingTime: t));
                          }
                        }
                      : null,
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.emoji_emotions_rounded),
                  title: Text(l.settingsEncouraging),
                  value: settings.motivationEnabled,
                  onChanged: (v) =>
                      _save(context, ref, settings.copyWith(motivationEnabled: v)),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.bolt_rounded),
                  title: Text(l.settingsAutoStart),
                  subtitle: Text(l.settingsAutoStartSub),
                  value: settings.autoStartRecording,
                  onChanged: (v) => _save(
                      context, ref, settings.copyWith(autoStartRecording: v)),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.record_voice_over_rounded),
                  title: Text(l.settingsSpokenSummary),
                  subtitle: Text(l.settingsSpokenSummarySub),
                  value: settings.spokenSummaryEnabled,
                  onChanged: (v) => _save(
                      context, ref, settings.copyWith(spokenSummaryEnabled: v)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          // Collapsed by default. These two are management screens rather than
          // settings — they were two thirds of the scrolling, and nobody edits
          // their categories on the way to changing a reminder time.
          _collapsible(
            context,
            title: l.settingsSectionCategories,
            icon: Icons.label_rounded,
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
                          label: Text(categoryLabel(c.name, l)),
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
                    label: Text(l.settingsAddCategory),
                    onPressed: () => _addCategory(context, ref, categories.length),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          _collapsible(
            context,
            title: l.settingsSectionRoutines,
            icon: Icons.auto_awesome_rounded,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.settingsRoutinesHelp,
                      style: const TextStyle(fontSize: 12, color: Colors.grey)),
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
                                  _save(context, ref, settings.copyWith(routines: r));
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  TextButton.icon(
                    icon: const Icon(Icons.add_rounded),
                    label: Text(l.settingsAddRoutine),
                    onPressed: () => _editRoutine(context, ref, settings, null, null),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          _sectionTitle(l.settingsSectionAi, Icons.smart_toy_rounded),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ListTile(
                    leading: const Icon(Icons.widgets_rounded),
                    title: Text(l.settingsWidgetCustomization),
                    subtitle: Text(l.settingsWidgetCustomizationBody),
                    onTap: () => context.push('/settings/widgets'),
                  ),
                  const Divider(),
                  const _AiUsageMeter(),
],
              ),
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            icon: const Icon(Icons.logout_rounded, color: AppColors.danger),
            label: Text(l.settingsSignOut,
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
            child: Text(l.settingsDeleteAccount,
                style: TextStyle(color: Colors.grey.shade600)),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteAccount(BuildContext context, WidgetRef ref) async {
    final l = L.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.settingsDeleteTitle),
        content: Text(l.settingsDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.actionCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.settingsDeleteConfirm),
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
      //
      // The usage counters are not in Firestore — they live in the backend's
      // SQLite — so they need their own call, and it has to happen while the
      // account can still mint an ID token. It is best effort: if it fails,
      // the deletion still proceeds and the server's 30-day retention sweep
      // clears the rows.
      await purgeServerUsageCounters(ref.read(firebaseAuthProvider).currentUser);
      await ref.read(firestoreServiceProvider).deleteAllUserData(uid);
      await ref.read(authServiceProvider).deleteAccount();
      // Deleting the auth user signs them out; router redirects to /auth.
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        // Data is already gone; ask them to sign in again to finish.
        await ref.read(authServiceProvider).signOut();
        router.go('/auth');
        messenger.showSnackBar(SnackBar(
          content: Text(l.settingsDeleteSignInAgain),
        ));
        return;
      }
      messenger.showSnackBar(
        SnackBar(content: Text(l.settingsDeleteFailed(e.message ?? ''))),
      );
    }
  }

  Future<void> _editRoutine(BuildContext context, WidgetRef ref, AppSettings settings, String? initialName, String? initialTasks) async {
    final l = L.of(context);
    final nameController = TextEditingController(text: initialName);
    final tasksController = TextEditingController(text: initialTasks);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(initialName == null ? l.settingsNewCategory : l.actionEdit),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: l.settingsRoutineName),
              autofocus: initialName == null,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: tasksController,
              decoration: InputDecoration(labelText: l.settingsRoutineTasks),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l.actionCancel)),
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
                _save(context, ref, settings.copyWith(routines: r));
              }
              Navigator.pop(context);
            },
            child: Text(l.actionSave),
          ),
        ],
      ),
    );
  }

  Future<void> _addCategory(
      BuildContext context, WidgetRef ref, int index) async {
    final l = L.of(context);
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.settingsNewCategory),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: l.settingsCategoryHint),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: Text(l.actionCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, controller.text.trim()),
              child: Text(l.actionAdd)),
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


  /// A settings row whose value sits on the right without crushing the title.
  ///
  /// `ListTile` gives `trailing` its intrinsic width, so a `DropdownButton`
  /// showing "System default" left "Language" wrapping mid-word — and worse on
  /// a large system font scale, which is common. This caps the value, ellipses
  /// it, and moves the menu onto the whole row.
  Widget _choiceRow(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    required List<({String value, String label})> options,
    required ValueChanged<String> onChanged,
  }) =>
      ListTile(
        leading: Icon(icon),
        title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 150),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              const Icon(Icons.arrow_drop_down_rounded),
            ],
          ),
        ),
        onTap: () async {
          final picked = await showModalBottomSheet<String>(
            context: context,
            showDragHandle: true,
            builder: (ctx) => SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final o in options)
                    ListTile(
                      title: Text(o.label),
                      trailing: o.value == value
                          ? const Icon(Icons.check_rounded,
                              color: AppColors.primary)
                          : null,
                      onTap: () => Navigator.pop(ctx, o.value),
                    ),
                ],
              ),
            ),
          );
          if (picked != null) onChanged(picked);
        },
      );

  /// A section that starts closed, for the parts of settings that are really
  /// management screens.
  Widget _collapsible(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Widget child,
  }) =>
      Card(
        clipBehavior: Clip.antiAlias,
        child: ExpansionTile(
          leading: Icon(icon, size: 20, color: AppColors.primary),
          // `shape`/`collapsedShape` are what remove the divider lines that
          // otherwise fight the Card border. The previous attempt wrapped this
          // in `Theme(data: ThemeData(dividerColor: transparent))`, which built
          // a whole new *light* theme for the subtree — so the title, the
          // chevron and everything inside the expanded body fell back to
          // light-mode defaults and turned near-black on the dark card.
          shape: const Border(),
          collapsedShape: const Border(),
          collapsedTextColor: Theme.of(context).colorScheme.onSurface,
          textColor: AppColors.primary,
          collapsedIconColor: Theme.of(context).colorScheme.onSurface,
          iconColor: AppColors.primary,
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
          ),
          childrenPadding: EdgeInsets.zero,
          children: [child],
        ),
      );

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

/// Live "time left today" meter for AI planning.
///
/// Reads the allowance document the Cloud Function writes, so this always
/// reflects what the server will actually enforce rather than a local guess.
/// Replaces the old bring-your-own-key panel: that stored a third-party
/// credential in plaintext Firestore, and the backend no longer accepts one.
class _AiUsageMeter extends ConsumerWidget {
  const _AiUsageMeter();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quota = ref.watch(aiQuotaProvider);
    final l = L.of(context);

    return quota.when(
      loading: () => ListTile(
        leading: const Icon(Icons.mic_rounded),
        title: Text(l.settingsVoicePlanning),
        subtitle: Text(l.settingsAllowanceChecking),
      ),
      error: (_, _) => ListTile(
        leading: const Icon(Icons.mic_rounded),
        title: Text(l.settingsVoicePlanning),
        subtitle: Text(l.settingsAllowanceError),
      ),
      data: (q) {
        if (q.unlimited) {
          return ListTile(
            leading: const Icon(Icons.workspace_premium_rounded,
                color: AppColors.success),
            title: Text(l.settingsVoicePlanning),
            subtitle: Text(l.settingsAllowanceUnlimited),
          );
        }
        final usedMin = (q.usedSeconds / 60).floor();
        final totalMin = (q.limitSeconds / 60).round();
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.mic_rounded, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(l.settingsVoicePlanningToday,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                  Text(
                    L.of(context).settingsAllowanceUsed(usedMin, totalMin),
                    style: TextStyle(
                      color:
                          q.exhausted ? AppColors.danger : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: q.fractionUsed,
                  minHeight: 6,
                  backgroundColor: Colors.grey.withValues(alpha: 0.2),
                  valueColor: AlwaysStoppedAnimation(
                    q.exhausted ? AppColors.danger : AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                q.exhausted
                    ? L.of(context).settingsAllowanceResets
                    : L.of(context).settingsAllowanceLeft(q.remainingMinutes),
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        );
      },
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
                  email.isEmpty ? L.of(context).settingsGuestAccount : email,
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
                        Text(L.of(context).settingsStreakPill(streak),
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
