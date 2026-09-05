import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/routing/app_router.dart';
import 'core/utils/formatting.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';
import 'providers/app_providers.dart';

class VocaApp extends ConsumerWidget {
  const VocaApp({super.key});

  // Built once. These were previously constructed on every rebuild of this
  // widget — which happens on every change to the user document — and each
  // build does a ColorScheme.fromSeed plus several GoogleFonts text themes.
  // Worse, the new ThemeData identity invalidated every Theme.of() dependent
  // in the tree, which with the IndexedStack is all four tabs.
  static final _light = AppTheme.light();
  static final _dark = AppTheme.dark();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final settings = ref.watch(settingsProvider);
    final themeMode = switch (settings.themeMode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    // A null locale means "follow the device", which is the default. Picking
    // Arabic also flips the whole app to RTL — Flutter derives text direction
    // from the locale, so Row/Column and symmetric padding mirror themselves.
    final locale = switch (settings.languageCode) {
      'en' => const Locale('en'),
      'ar' => const Locale('ar'),
      _ => null,
    };

    return MaterialApp.router(
      title: 'RiseList',
      debugShowCheckedModeBanner: false,
      theme: _light,
      darkTheme: _dark,
      themeMode: themeMode,
      locale: locale,
      localizationsDelegates: L.localizationsDelegates,
      supportedLocales: L.supportedLocales,
      routerConfig: router,
      // Rebind the shared date formatters to whatever locale actually
      // resolved — which is the device's when the user has not chosen one.
      // `builder` wraps the Navigator, so this runs before any screen builds.
      builder: (context, child) {
        Fmt.useLocale(Localizations.localeOf(context).languageCode);
        return child!;
      },
    );
  }
}
