import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../../widgets/mic_button.dart';
import '../calendar/calendar_screen.dart';
import '../settings/settings_screen.dart';
import '../stats/stats_screen.dart';
import 'home_screen.dart';

/// Root scaffold with bottom navigation and the central mic button.
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _index = 0;

  static const _pages = [
    HomeScreen(),
    CalendarScreen(),
    StatsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Scaffold(
      // IndexedStack keeps all four tabs alive so switching is instant and
      // scroll position survives — but it also leaves their tickers running.
      // The Home streak flame and the journal emoji repeat forever, so the
      // raster thread never idled no matter which tab you were on. TickerMode
      // freezes animations on the three tabs you cannot see.
      body: IndexedStack(
        index: _index,
        children: [
          for (var i = 0; i < _pages.length; i++)
            TickerMode(enabled: i == _index, child: _pages[i]),
        ],
      ),
      floatingActionButtonLocation:
          FloatingActionButtonLocation.centerDocked,
      floatingActionButton: MicButton(
        onTap: () => context.push('/voice'),
      ),
      bottomNavigationBar: BottomAppBar(
        height: 64,
        padding: EdgeInsets.zero,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(0, Icons.home_rounded, l.navHome),
            _navItem(1, Icons.calendar_month_rounded, l.navCalendar),
            const SizedBox(width: 48),
            _navItem(2, Icons.bar_chart_rounded, l.navStats),
            _navItem(3, Icons.settings_rounded, l.navSettings),
          ],
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final selected = _index == index;
    final color =
        selected ? Theme.of(context).colorScheme.primary : Colors.grey;
    return InkWell(
      onTap: () => setState(() => _index = index),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 10,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
