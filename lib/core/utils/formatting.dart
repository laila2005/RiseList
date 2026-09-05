import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';

/// Shared formatting + display helpers.
class Fmt {
  Fmt._();

  // `DateFormat` parses its skeleton and resolves locale data on construction,
  // and these are called once per task card per list build — so they are built
  // once and rebuilt only when the language actually changes.
  //
  // They must be locale-aware: without an explicit locale `intl` falls back to
  // en_US, which showed English weekday letters (S M T W T F S) on the stats
  // and calendar strips while the rest of the UI was in Arabic.
  static String _locale = 'en';
  static DateFormat _time = DateFormat.jm('en');
  static DateFormat _monthDay = DateFormat.MMMEd('en');
  static DateFormat _fullDate = DateFormat.yMMMMd('en');
  static DateFormat _weekdayNarrow = DateFormat('EEEEE', 'en');
  static DateFormat _weekdayShort = DateFormat('EEE', 'en');

  /// Rebinds the formatters to [locale]. Called from the app's `builder` with
  /// the resolved locale, so it also follows the device when the user has not
  /// picked a language explicitly.
  static void useLocale(String locale) {
    if (locale == _locale) return;
    // `DateFormat` throws if `intl` has no symbol data for the locale yet.
    // This runs inside the app's `builder`, so an escaping exception would
    // render a blank screen; English formatting is a far better failure.
    // Everything is built before anything is assigned, so a partial failure
    // cannot leave the cache half-swapped or the locale falsely marked done.
    try {
      final time = DateFormat.jm(locale);
      final monthDay = DateFormat.MMMEd(locale);
      final fullDate = DateFormat.yMMMMd(locale);
      final narrow = DateFormat('EEEEE', locale);
      final short = DateFormat('EEE', locale);
      _time = time;
      _monthDay = monthDay;
      _fullDate = fullDate;
      _weekdayNarrow = narrow;
      _weekdayShort = short;
      _locale = locale;
    } catch (_) {
      // Keep the previous formatters.
    }
  }

  // `intl` formats Arabic dates with Arabic-Indic digits (٦:٠٠ م), but every
  // other number in the app — task counts, streaks, calendar day numbers,
  // durations — is interpolated straight from an int and so stays Western.
  // The two sat side by side on the calendar (day "5" above "٦:٠٠ م"), which
  // reads as a rendering bug. Western digits throughout is the cheaper half
  // of that choice and is what most Egyptian apps use; flipping the whole UI
  // to Arabic-Indic instead would mean routing every count through
  // NumberFormat.
  static final _easternDigits = RegExp(r'[٠-٩۰-۹]');

  static String _latinDigits(String s) => s.contains(_easternDigits)
      ? s.replaceAllMapped(
          _easternDigits,
          // Both blocks are contiguous runs of 0-9, so the low nibble is
          // the digit's value.
          (m) => String.fromCharCode(0x30 + (m[0]!.codeUnitAt(0) & 0xF)))
      : s;

  static String time(DateTime? dt) =>
      dt == null ? '' : _latinDigits(_time.format(dt));

  static String fullDate(DateTime dt) => _latinDigits(_fullDate.format(dt));

  /// Single-letter weekday for the week strips. Taking `substring(0, 1)` of the
  /// short name is wrong in Arabic — every day name starts with "ال", so all
  /// seven columns would read "ا". The narrow skeleton gives ح ن ث ر خ ج س.
  static String weekdayNarrow(DateTime dt) => _weekdayNarrow.format(dt);

  /// Abbreviated weekday for the calendar header.
  static String weekdayShort(DateTime dt) => _weekdayShort.format(dt);

  static String dayLabel(DateTime dt, L l) {
    final now = DateTime.now();
    final d = DateTime(dt.year, dt.month, dt.day);
    final today = DateTime(now.year, now.month, now.day);
    final diff = d.difference(today).inDays;
    return switch (diff) {
      0 => l.dayToday,
      1 => l.dayTomorrow,
      -1 => l.dayYesterday,
      _ => _latinDigits(_monthDay.format(dt)),
    };
  }

  /// "Today, 6:00 PM" / "اليوم، ٦:٠٠ م" — Arabic uses its own comma (U+060C).
  static String dayAndTime(DateTime dt, L l) =>
      '${dayLabel(dt, l)}${l.dateTimeSeparator}${time(dt)}';

  static String duration(int? minutes, L l) {
    if (minutes == null || minutes <= 0) return '';
    if (minutes < 60) return l.durationMinutes(minutes);
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m == 0 ? l.durationHours(h) : l.durationHoursMinutes(h, m);
  }

  static Color priorityColor(int priority) => switch (priority) {
        <= 1 => AppColors.priorityHigh,
        2 => AppColors.priorityMedium,
        _ => AppColors.priorityLow,
      };
}
