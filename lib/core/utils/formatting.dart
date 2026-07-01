import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../theme/app_colors.dart';

/// Shared formatting + display helpers.
class Fmt {
  Fmt._();

  static String time(DateTime? dt) =>
      dt == null ? '' : DateFormat.jm().format(dt);

  static String dayLabel(DateTime dt) {
    final now = DateTime.now();
    final d = DateTime(dt.year, dt.month, dt.day);
    final today = DateTime(now.year, now.month, now.day);
    final diff = d.difference(today).inDays;
    return switch (diff) {
      0 => 'Today',
      1 => 'Tomorrow',
      -1 => 'Yesterday',
      _ => DateFormat.MMMEd().format(dt),
    };
  }

  static String greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  static String duration(int? minutes) {
    if (minutes == null || minutes <= 0) return '';
    if (minutes < 60) return '${minutes}m';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m == 0 ? '${h}h' : '${h}h ${m}m';
  }

  static Color priorityColor(int priority) => switch (priority) {
        <= 1 => AppColors.priorityHigh,
        2 => AppColors.priorityMedium,
        _ => AppColors.priorityLow,
      };
}
