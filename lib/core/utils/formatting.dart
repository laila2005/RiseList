import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';

/// Shared formatting + display helpers.
class Fmt {
  Fmt._();

  // Constructed once. `DateFormat` parses its skeleton and resolves locale
  // data on construction, and these are called per task card per list build.
  static final _time = DateFormat.jm();
  static final _monthDay = DateFormat.MMMEd();

  static String time(DateTime? dt) => dt == null ? '' : _time.format(dt);

  static String dayLabel(DateTime dt, L l) {
    final now = DateTime.now();
    final d = DateTime(dt.year, dt.month, dt.day);
    final today = DateTime(now.year, now.month, now.day);
    final diff = d.difference(today).inDays;
    return switch (diff) {
      0 => l.dayToday,
      1 => l.dayTomorrow,
      -1 => l.dayYesterday,
      _ => _monthDay.format(dt),
    };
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
