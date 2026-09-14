/// Resolves a spoken time phrase into a concrete [DateTime], in Dart.
///
/// The model never emits a timestamp. It emits the words the user actually said
/// — `"بكرة الصبح"`, `"الساعة ٥ العصر"`, `"next Monday at 6"` — and this file
/// turns them into a date.
///
/// That split exists because small models are bad at date arithmetic in a way
/// that hides: they get it wrong roughly 60% of the time even in English on the
/// Gregorian calendar, and a constrained-decoding schema happily certifies a
/// perfectly-formed timestamp that is simply the wrong day. Syntax guarantees
/// are not truth guarantees. Resolution here is deterministic and testable.
///
/// The Arabic patterns are ported from Facebook's `duckling`
/// (`Duckling/Time/AR/Rules.hs`, BSD-licensed), which is the only engine with
/// real Egyptian dialect coverage, plus the forms it misses: النهاردة، دلوقتي،
/// الضهر spelled with ض، بالليل، and bare الحد without the alef.
library;

/// A resolved phrase. [start] is null when nothing in the phrase named a time —
/// which is the correct outcome for "بعد شوية" or "قريب", and leaves the task
/// unscheduled rather than inventing a slot for it.
class ResolvedWhen {
  const ResolvedWhen({
    required this.start,
    required this.hasExplicitTime,
    required this.hasExplicitDate,
  });

  final DateTime start;

  /// True when the user named a clock time or a part of the day. When false,
  /// [start] is midnight and the caller should treat it as a date, not a time.
  final bool hasExplicitTime;

  /// True when the user named a day. When false the day was inferred as today
  /// (or tomorrow, if the named time had already passed).
  final bool hasExplicitDate;

  @override
  String toString() => 'ResolvedWhen($start, '
      'time: $hasExplicitTime, date: $hasExplicitDate)';
}

// ---------------------------------------------------------------------------
// Normalisation
// ---------------------------------------------------------------------------

const int _arabicIndicZero = 0x0660; // ٠
const int _extendedArabicIndicZero = 0x06F0; // ۰ (Persian; some Android IMEs)
const int _tatweel = 0x0640; // ـ
const int _superscriptAlef = 0x0670;

/// Folds the orthographic variation that voice transcripts are full of.
///
/// This runs before every pattern below, and it is the reason those patterns
/// can stay simple. Every library surveyed that failed on `٥:٣٠` failed here:
/// they normalise numerals in their *numeral* rules but not in their *time*
/// rules, so an Arabic-Indic clock time never matches.
///
/// ASR output is the specific motivation for the letter folding — the same word
/// comes back as بكره / بكرا / بكرة across utterances from the same engine.
String normalizeArabic(String input) {
  final out = StringBuffer();
  for (final rune in input.runes) {
    // Arabic-Indic and Extended Arabic-Indic digits → ASCII.
    if (rune >= _arabicIndicZero && rune <= _arabicIndicZero + 9) {
      out.writeCharCode(0x30 + (rune - _arabicIndicZero));
      continue;
    }
    if (rune >= _extendedArabicIndicZero &&
        rune <= _extendedArabicIndicZero + 9) {
      out.writeCharCode(0x30 + (rune - _extendedArabicIndicZero));
      continue;
    }
    // Tashkeel (harakat) and tatweel carry no meaning here and only break
    // matches. U+064B..U+0652 is the diacritic block.
    if ((rune >= 0x064B && rune <= 0x0652) ||
        rune == _superscriptAlef ||
        rune == _tatweel) {
      continue;
    }
    out.writeCharCode(rune);
  }

  return out
      .toString()
      .replaceAll(RegExp(r'[أإآٱ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .replaceAll('ؤ', 'و')
      .replaceAll('ئ', 'ي')
      .replaceAll('٫', '.')
      .replaceAll('٬', ',')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim()
      .toLowerCase();
}

// ---------------------------------------------------------------------------
// Vocabulary
// ---------------------------------------------------------------------------

/// Day offsets relative to today. Keys are already normalised.
///
/// duckling covers بكرة/امبارح; النهاردة and دلوقتي are Egyptian forms it has
/// no rule for at all, and they are among the most common words in the target
/// dialect.
const Map<String, int> _relativeDays = {
  // Longest first — matching order matters, see _findDayOffset.
  'اول امبارح': -2,
  'اول امبارحه': -2,
  'بعد بكره': 2,
  'بعد بكرا': 2,
  'بعد غد': 2,
  'النهارده': 0,
  'النهاردا': 0,
  'دلوقتي': 0,
  'دلوقت': 0,
  'حالا': 0,
  'اليوم': 0,
  'امبارح': -1,
  'امبارحه': -1,
  'البارحه': -1,
  'امس': -1,
  'بكره': 1,
  'بكرا': 1,
  'غدا': 1,
  'الغد': 1,
};

/// Weekday names → `DateTime.weekday` (Mon = 1 … Sun = 7).
///
/// Egyptian spellings are included deliberately: duckling requires the alef in
/// `(ال)?[اأ]حد`, so bare `الحد` — which is how it is actually said — does not
/// match, and `التلات` uses ت where MSA uses ث.
const Map<String, int> _weekdays = {
  'الاتنين': DateTime.monday,
  'الاثنين': DateTime.monday,
  'اتنين': DateTime.monday,
  'التلات': DateTime.tuesday,
  'الثلاثاء': DateTime.tuesday,
  'الثلاث': DateTime.tuesday,
  'الاربع': DateTime.wednesday,
  'الاربعاء': DateTime.wednesday,
  'الخميس': DateTime.thursday,
  'الجمعه': DateTime.friday,
  'السبت': DateTime.saturday,
  'الحد': DateTime.sunday,
  'الاحد': DateTime.sunday,
};

/// Part-of-day → (default hour, hour the part stops being "now").
///
/// The window matters. Said at 20:48, "بالليل" means *tonight* — but a bare
/// time that has already passed is normally pushed to tomorrow, which would
/// file it a day late. If the current hour is still inside the part's window,
/// the day stays today even though the default hour has gone. "الصبح" said at
/// 20:48 is outside the morning window, so that one does roll to tomorrow.
const Map<String, ({int hour, int until})> _partsOfDay = {
  'الفجر': (hour: 5, until: 7),
  'الصبح': (hour: 8, until: 12),
  'الصباح': (hour: 8, until: 12),
  'صباحا': (hour: 8, until: 12),
  'الضهر': (hour: 13, until: 16), // Egyptian ض spelling — no library covers this one
  'الظهر': (hour: 13, until: 16),
  'الظهيره': (hour: 13, until: 16),
  'العصر': (hour: 16, until: 18),
  'المغرب': (hour: 18, until: 20),
  'بالليل': (hour: 20, until: 24),
  'الليل': (hour: 20, until: 24),
  'المسا': (hour: 20, until: 24),
  'المساء': (hour: 20, until: 24),
  'مساء': (hour: 20, until: 24),
};

/// "After that" — a time relative to the PREVIOUS task, not to the clock.
///
/// Extremely common in a spoken brain-dump: "وبعدها أروح الدكتور", "بعدين
/// أذاكر". None of these can resolve on their own, and returning null for them
/// was leaving a third of a real recording unscheduled. Resolution needs the
/// task before it, which the caller threads in.
final RegExp _sequential = RegExp(
  r'^بعدها$|^بعدين$|^بعد كده$|^بعد ذلك$|^بعديها$|'
  r'^after that$|^afterwards$|^then$|^after$',
);

/// "بعد [something we could not parse]" — "بعد المحاضرة", "بعد الشغل". The
/// noun is an event we know nothing about, but in a spoken list it is almost
/// always the task just mentioned, so it chains the same way.
final RegExp _afterSomething = RegExp(r'^بعد \S+$|^after the \S+$');

/// Gap inserted after the previous task when a phrase only says "after it".
const Duration _sequentialGap = Duration(hours: 1);

/// Words that mean "the coming one", used with weekdays and cycles.
final RegExp _nextMarker = RegExp(r'الجاي|الجايه|القادم|القادمه|اللي جاي');

const Map<String, int> _englishWeekdays = {
  'monday': DateTime.monday,
  'tuesday': DateTime.tuesday,
  'wednesday': DateTime.wednesday,
  'thursday': DateTime.thursday,
  'friday': DateTime.friday,
  'saturday': DateTime.saturday,
  'sunday': DateTime.sunday,
};

const Map<String, ({int hour, int until})> _englishParts = {
  'morning': (hour: 8, until: 12),
  'noon': (hour: 13, until: 16),
  'afternoon': (hour: 16, until: 18),
  'evening': (hour: 20, until: 24),
  'tonight': (hour: 20, until: 24),
  'night': (hour: 20, until: 24),
};

// ---------------------------------------------------------------------------
// Resolution
// ---------------------------------------------------------------------------

/// Turns a spoken phrase into a [DateTime], or null when it names no time.
///
/// Resolution is always **forward**. `dateparser` resolves a bare weekday to the
/// *previous* one, which for a planning app means a task silently lands in the
/// past; that is a bug worth not inheriting. A bare clock time that has already
/// passed today moves to tomorrow for the same reason.
ResolvedWhen? resolveArabicWhen(String? raw, {DateTime? now, DateTime? after}) {
  if (raw == null) return null;
  final text = normalizeArabic(raw);
  if (text.isEmpty) return null;

  final current = now ?? DateTime.now();

  // "بعد ساعتين" / "in 2 hours" are relative to the instant, not the calendar,
  // so they resolve on their own and skip the date/time machinery entirely.
  final relative = _findRelativeOffset(text, current);
  if (relative != null) {
    return ResolvedWhen(
      start: relative,
      hasExplicitTime: true,
      hasExplicitDate: false,
    );
  }

  final dayOffset = _findDayOffset(text, current);
  final timeOfDay = _findTimeOfDay(text);

  if (dayOffset == null && timeOfDay == null) {
    // Nothing absolute in the phrase. If it only says "after that" — and we
    // know what "that" was — chain off the previous task. Checked last so
    // "بعد بكرة" and "بعد ساعتين", which are absolute, are matched first.
    if (after != null &&
        (_sequential.hasMatch(text) || _afterSomething.hasMatch(text))) {
      return ResolvedWhen(
        start: after.add(_sequentialGap),
        hasExplicitTime: true,
        hasExplicitDate: false,
      );
    }
    return null;
  }

  final today = DateTime(current.year, current.month, current.day);

  if (timeOfDay == null) {
    return ResolvedWhen(
      start: today.add(Duration(days: dayOffset!)),
      hasExplicitTime: false,
      hasExplicitDate: true,
    );
  }

  var candidate = today
      .add(Duration(days: dayOffset ?? 0))
      .add(Duration(hours: timeOfDay.hour, minutes: timeOfDay.minute));

  // "بعد المغرب" is after maghrib, not at it. Only nudge a part-of-day
  // default — a stated clock time ("بعد الساعة ٦") already means what it says.
  // NB: a `` word boundary is useless here — Dart's `\w` is ASCII-only, so
  // it never matches around Arabic. Plain containment is what works.
  if (timeOfDay.until != null && text.contains('بعد ')) {
    candidate = candidate.add(const Duration(hours: 1));
  }

  // No day was named and the time has already gone: they mean tomorrow —
  // unless it came from a part of day we are still inside. "بالليل" said at
  // 20:48 means tonight, not tomorrow night.
  final stillInWindow =
      timeOfDay.until != null && current.hour < timeOfDay.until!;
  if (dayOffset == null && !candidate.isAfter(current) && !stillInWindow) {
    candidate = candidate.add(const Duration(days: 1));
  }

  return ResolvedWhen(
    start: candidate,
    hasExplicitTime: true,
    hasExplicitDate: dayOffset != null,
  );
}

/// "بعد ساعتين", "بعد 20 دقيقه", "in 3 hours".
DateTime? _findRelativeOffset(String text, DateTime now) {
  // Arabic dual: ساعتين = two hours, دقيقتين = two minutes.
  if (RegExp(r'بعد ساعتين').hasMatch(text)) {
    return now.add(const Duration(hours: 2));
  }
  if (RegExp(r'بعد دقيقتين').hasMatch(text)) {
    return now.add(const Duration(minutes: 2));
  }
  if (RegExp(r'بعد ساعه').hasMatch(text)) {
    return now.add(const Duration(hours: 1));
  }

  final arabicHours = RegExp(r'بعد (\d{1,2}) ساع').firstMatch(text);
  if (arabicHours != null) {
    return now.add(Duration(hours: int.parse(arabicHours.group(1)!)));
  }
  final arabicMinutes = RegExp(r'بعد (\d{1,3}) (دقيق|دقاي)').firstMatch(text);
  if (arabicMinutes != null) {
    return now.add(Duration(minutes: int.parse(arabicMinutes.group(1)!)));
  }

  final englishHours = RegExp(r'in (\d{1,2}) hour').firstMatch(text);
  if (englishHours != null) {
    return now.add(Duration(hours: int.parse(englishHours.group(1)!)));
  }
  final englishMinutes = RegExp(r'in (\d{1,3}) min').firstMatch(text);
  if (englishMinutes != null) {
    return now.add(Duration(minutes: int.parse(englishMinutes.group(1)!)));
  }
  return null;
}

/// Days from today, or null when the phrase names no day.
int? _findDayOffset(String text, DateTime now) {
  // Longest key first, so "بعد بكره" wins over "بكره" and "اول امبارح" over
  // "امبارح". Map literal order is insertion order in Dart, but sorting makes
  // the guarantee explicit rather than incidental.
  final keys = _relativeDays.keys.toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  for (final key in keys) {
    if (text.contains(key)) return _relativeDays[key];
  }

  if (RegExp(r'\btomorrow\b').hasMatch(text)) return 1;
  if (RegExp(r'\byesterday\b').hasMatch(text)) return -1;
  if (RegExp(r'\btoday\b|\btonight\b').hasMatch(text)) return 0;

  // Cycles.
  final wantsNext = _nextMarker.hasMatch(text) || text.contains('next ');
  if (text.contains('الاسبوع') || text.contains('week')) {
    if (wantsNext) return 7;
  }

  final weekdayOffset = _findWeekdayOffset(text, now, wantsNext: wantsNext);
  if (weekdayOffset != null) return weekdayOffset;

  return null;
}

int? _findWeekdayOffset(String text, DateTime now, {required bool wantsNext}) {
  int? target;
  final arabicKeys = _weekdays.keys.toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  for (final key in arabicKeys) {
    if (text.contains(key)) {
      target = _weekdays[key];
      break;
    }
  }
  if (target == null) {
    for (final entry in _englishWeekdays.entries) {
      if (RegExp('\\b${entry.key}\\b').hasMatch(text)) {
        target = entry.value;
        break;
      }
    }
  }
  if (target == null) return null;

  var delta = (target - now.weekday) % 7;
  if (delta < 0) delta += 7;
  // Saying today's own weekday means today, unless they said "الجاي".
  if (delta == 0 && wantsNext) delta = 7;
  return delta;
}

/// A clock time, or a part-of-day default, or null.
({int hour, int minute, int? until})? _findTimeOfDay(String text) {
  final meridiem = _findMeridiem(text);

  // "5:30", "١٧:٤٥" (already folded to ASCII by normalizeArabic).
  final colon = RegExp(r'\b(\d{1,2})[:.](\d{2})\b').firstMatch(text);
  if (colon != null) {
    final h = int.parse(colon.group(1)!);
    final m = int.parse(colon.group(2)!);
    if (h <= 23 && m <= 59) {
      return (hour: _applyMeridiem(h, meridiem), minute: m, until: null);
    }
  }

  // "الساعه 5 و نص" / "الساعه 5 الا ربع" — duckling's fraction rules.
  final arabicHour =
      RegExp(r'(?:الساعه|الساعة|الساع)\s*(\d{1,2})').firstMatch(text);
  final englishHour = RegExp(r'\bat\s+(\d{1,2})\b').firstMatch(text);
  final bareHour = arabicHour ?? englishHour;

  if (bareHour != null) {
    var h = int.parse(bareHour.group(1)!);
    if (h > 23) return null;
    var m = 0;
    if (text.contains('و نص') || text.contains('ونص')) {
      m = 30;
    } else if (text.contains('و ربع') || text.contains('وربع')) {
      m = 15;
    } else if (text.contains('و تلت') || text.contains('وتلت')) {
      m = 20;
    } else if (text.contains('الا ربع')) {
      m = 45;
      h = h == 0 ? 23 : h - 1;
    } else if (text.contains('الا تلت')) {
      m = 40;
      h = h == 0 ? 23 : h - 1;
    }
    // A bare hour carries no meridiem, and people do not speak in 24-hour
    // time. 1-7 said without qualification is the afternoon or evening —
    // "الجيم الساعة ٦" is 6 PM, and someone who means dawn says "الصبح". 8-11
    // stay morning, which is when lectures and work actually start.
    final pm = meridiem ?? (h >= 1 && h <= 7);
    return (hour: _applyMeridiem(h, pm), minute: m, until: null);
  }

  // "قبل ٥" / "before 5" — a deadline. Very common, and matched by nothing
  // above because there is no الساعة and no colon. Bare "قبل" with a digit is
  // unambiguous enough; "قبل ما" and similar carry no number and are skipped.
  final deadline = RegExp(r'قبل\s*(\d{1,2})|before\s+(\d{1,2})').firstMatch(text);
  if (deadline != null) {
    final raw = deadline.group(1) ?? deadline.group(2)!;
    final h = int.parse(raw);
    if (h <= 23) {
      // Bare hours in a deadline are afternoon far more often than dawn:
      // "قبل ٥" is 5pm. Only treat it as morning if they said so.
      final pm = meridiem ?? (h >= 1 && h <= 7);
      return (hour: _applyMeridiem(h, pm), minute: 0, until: null);
    }
  }

  // "5pm", "5 pm".
  final englishMeridiemHour =
      RegExp(r'\b(\d{1,2})\s*(am|pm)\b').firstMatch(text);
  if (englishMeridiemHour != null) {
    final h = int.parse(englishMeridiemHour.group(1)!);
    if (h <= 12) {
      return (
        hour: _applyMeridiem(h, englishMeridiemHour.group(2) == 'pm'),
        minute: 0,
        until: null,
      );
    }
  }

  // No clock time — fall back to a part-of-day default.
  final partKeys = _partsOfDay.keys.toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  for (final key in partKeys) {
    final part = _partsOfDay[key];
    if (part != null && text.contains(key)) {
      return (hour: part.hour, minute: 0, until: part.until);
    }
  }
  for (final entry in _englishParts.entries) {
    if (RegExp('\\b${entry.key}\\b').hasMatch(text)) {
      return (hour: entry.value.hour, minute: 0, until: entry.value.until);
    }
  }

  return null;
}

/// True for PM, false for AM, null when unstated.
bool? _findMeridiem(String text) {
  if (RegExp(r'\bpm\b').hasMatch(text)) return true;
  if (RegExp(r'\bam\b').hasMatch(text)) return false;
  // العصر/المغرب/بالليل/المسا all imply afternoon or later; الفجر/الصبح imply
  // morning. These double as the part-of-day defaults above.
  if (RegExp(r'العصر|المغرب|بالليل|المسا|مساء|الليل').hasMatch(text)) {
    return true;
  }
  if (RegExp(r'الصبح|الصباح|صباحا|الفجر').hasMatch(text)) return false;
  if (RegExp(r'الضهر|الظهر').hasMatch(text)) return true;
  return null;
}

int _applyMeridiem(int hour, bool? pm) {
  if (pm == null) return hour;
  if (pm) return hour < 12 ? hour + 12 : hour;
  return hour == 12 ? 0 : hour;
}
