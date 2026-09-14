import 'package:flutter_test/flutter_test.dart';
import 'package:voca/core/datetime/arabic_when.dart';

/// These are the phrases the resolver exists for. Every row here is a phrase an
/// Egyptian student would actually say, and most of them are ones no existing
/// library resolves: `dateparser` returns null for بكرة, النهاردة, الصبح,
/// بالليل, الضهر and الأسبوع الجاي, and duckling — the only engine with real
/// Egyptian coverage — still misses النهاردة, دلوقتي, الضهر and bare الحد.
void main() {
  // A Saturday, so weekday arithmetic is exercised across a week boundary.
  final now = DateTime(2026, 9, 12, 10, 0); // Sat 12 Sep 2026, 10:00

  DateTime? at(String phrase) =>
      resolveArabicWhen(phrase, now: now)?.start;

  group('normalizeArabic', () {
    test('folds Arabic-Indic and Persian digits to ASCII', () {
      expect(normalizeArabic('٥:٣٠'), '5:30');
      expect(normalizeArabic('۸'), '8');
    });

    test('strips tashkeel and tatweel', () {
      expect(normalizeArabic('غَدًا'), 'غدا');
      expect(normalizeArabic('بكــره'), 'بكره');
    });

    test('folds alef, teh marbuta and alef maqsura variants', () {
      // The same word comes back three different ways from one ASR engine.
      expect(normalizeArabic('بكرة'), normalizeArabic('بكره'));
      expect(normalizeArabic('أمس'), 'امس');
      expect(normalizeArabic('مصطفى'), 'مصطفي');
    });
  });

  group('relative days', () {
    test('بكرة and its spellings', () {
      for (final w in ['بكرة', 'بكره', 'بكرا']) {
        expect(at(w), DateTime(2026, 9, 13), reason: w);
      }
    });

    test('بعد بكرة beats بكرة', () {
      // Longest-match ordering: "بعد بكره" contains "بكره".
      expect(at('بعد بكرة'), DateTime(2026, 9, 14));
    });

    test('النهاردة and دلوقتي — neither is in any library', () {
      expect(at('النهاردة')!.day, 12);
      expect(at('دلوقتي')!.day, 12);
    });

    test('امبارح and أول امبارح', () {
      expect(at('امبارح'), DateTime(2026, 9, 11));
      expect(at('اول امبارح'), DateTime(2026, 9, 10));
    });

    test('English equivalents', () {
      expect(at('tomorrow'), DateTime(2026, 9, 13));
      expect(at('yesterday'), DateTime(2026, 9, 11));
    });
  });

  group('weekdays resolve forward', () {
    test('الحد without the alef — duckling requires الأحد and misses this', () {
      // Saturday → Sunday is one day forward.
      expect(at('يوم الحد'), DateTime(2026, 9, 13));
    });

    test('التلات with ت, the Egyptian spelling', () {
      expect(at('التلات'), DateTime(2026, 9, 15));
    });

    test('never resolves backwards', () {
      // dateparser returns the PREVIOUS Sunday here, which would silently put
      // the task in the past.
      final sunday = at('الاحد')!;
      expect(sunday.isAfter(now), isTrue);
      expect(sunday.weekday, DateTime.sunday);
    });

    test('today\'s own weekday means today', () {
      expect(at('السبت'), DateTime(2026, 9, 12));
    });

    test('...unless they said الجاي', () {
      expect(at('السبت الجاي'), DateTime(2026, 9, 19));
    });

    test('English weekdays', () {
      expect(at('next monday')!.weekday, DateTime.monday);
      expect(at('next monday')!.isAfter(now), isTrue);
    });
  });

  group('cycles', () {
    test('الأسبوع الجاي', () {
      expect(at('الاسبوع الجاي'), DateTime(2026, 9, 19));
    });

    test('next week', () {
      expect(at('next week'), DateTime(2026, 9, 19));
    });
  });

  group('clock times', () {
    test('الساعة 5 with an Arabic-Indic numeral', () {
      // This is the case every surveyed library fails: they normalise numerals
      // but not inside their time rules.
      expect(at('الساعة ٥ العصر'), DateTime(2026, 9, 12, 17, 0));
    });

    test('و نص, و ربع, و تلت', () {
      expect(at('الساعة 5 و نص العصر'), DateTime(2026, 9, 12, 17, 30));
      expect(at('الساعة 5 و ربع العصر'), DateTime(2026, 9, 12, 17, 15));
      expect(at('الساعة 5 و تلت العصر'), DateTime(2026, 9, 12, 17, 20));
    });

    test('الا ربع borrows an hour', () {
      expect(at('الساعة 5 الا ربع العصر'), DateTime(2026, 9, 12, 16, 45));
    });

    test('colon form, Arabic-Indic', () {
      expect(at('٥:٣٠ مساء'), DateTime(2026, 9, 12, 17, 30));
    });

    test('English pm', () {
      expect(at('at 6 pm'), DateTime(2026, 9, 12, 18, 0));
    });
  });

  group('parts of day', () {
    test('الصبح defaults to 08:00', () {
      expect(at('بكرة الصبح'), DateTime(2026, 9, 13, 8, 0));
    });

    test('الضهر with ض — no library covers this spelling', () {
      expect(at('بكرة الضهر'), DateTime(2026, 9, 13, 13, 0));
    });

    test('الظهر with ظ resolves the same', () {
      expect(at('بكرة الظهر'), at('بكرة الضهر'));
    });

    test('بالليل defaults to 20:00', () {
      expect(at('بكرة بالليل'), DateTime(2026, 9, 13, 20, 0));
    });

    test('العصر defaults to 16:00', () {
      expect(at('بكرة العصر'), DateTime(2026, 9, 13, 16, 0));
    });
  });

  group('a bare time moves forward past now', () {
    test('a time already gone today means tomorrow', () {
      // now is 10:00; 8am has passed.
      expect(at('الساعة 8 الصبح'), DateTime(2026, 9, 13, 8, 0));
    });

    test('a time still to come today stays today', () {
      expect(at('الساعة 8 بالليل'), DateTime(2026, 9, 12, 20, 0));
    });

    test('an explicit day is never overridden', () {
      // Even though 8am has passed today, "بكرة" pins the day.
      final r = resolveArabicWhen('بكرة الساعة 8 الصبح', now: now)!;
      expect(r.start, DateTime(2026, 9, 13, 8, 0));
      expect(r.hasExplicitDate, isTrue);
    });
  });

  group('relative offsets from now', () {
    test('بعد ساعتين — the Arabic dual', () {
      expect(at('بعد ساعتين'), DateTime(2026, 9, 12, 12, 0));
    });

    test('بعد 20 دقيقة', () {
      expect(at('بعد 20 دقيقة'), DateTime(2026, 9, 12, 10, 20));
    });

    test('in 3 hours', () {
      expect(at('in 3 hours'), DateTime(2026, 9, 12, 13, 0));
    });
  });

  group('phrases that must NOT resolve', () {
    test('vague hedges stay unscheduled', () {
      // These are extremely common in Egyptian speech and are not normalisable
      // to a timestamp by anyone. Returning null leaves the task undated, which
      // is honest; inventing a slot would be worse than saying nothing.
      for (final w in ['بعد شويه', 'قريب', 'في اقرب وقت', 'soon']) {
        expect(resolveArabicWhen(w, now: now), isNull, reason: w);
      }
    });

    test('empty and null input', () {
      expect(resolveArabicWhen(null, now: now), isNull);
      expect(resolveArabicWhen('   ', now: now), isNull);
    });

    test('a task title with no time in it', () {
      expect(resolveArabicWhen('اشتري لبن', now: now), isNull);
    });
  });

  group('code-switched phrases', () {
    test('Arabic day with an English time', () {
      expect(at('بكرة at 6 pm'), DateTime(2026, 9, 13, 18, 0));
    });

    test('English day with an Arabic part of day', () {
      expect(at('tomorrow الصبح'), DateTime(2026, 9, 13, 8, 0));
    });
  });

  group('metadata', () {
    test('a date without a time is flagged as such', () {
      final r = resolveArabicWhen('بكرة', now: now)!;
      expect(r.hasExplicitTime, isFalse);
      expect(r.hasExplicitDate, isTrue);
      expect(r.start.hour, 0);
    });

    test('a time without a date is flagged as such', () {
      final r = resolveArabicWhen('الساعة 8 بالليل', now: now)!;
      expect(r.hasExplicitTime, isTrue);
      expect(r.hasExplicitDate, isFalse);
    });
  });
}
