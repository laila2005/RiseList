import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:voca/core/utils/formatting.dart';
import 'package:voca/l10n/app_localizations_ar.dart';
import 'package:voca/l10n/app_localizations_en.dart';

void main() {
  // The app gets this for free from GlobalMaterialLocalizations.
  setUpAll(() => initializeDateFormatting());

  final en = LEn();
  final ar = LAr();

  group('Fmt.duration', () {
    test('formats minutes into human-readable text in English', () {
      expect(Fmt.duration(45, en), '45m');
      expect(Fmt.duration(60, en), '1h');
      expect(Fmt.duration(90, en), '1h 30m');
      expect(Fmt.duration(0, en), '');
      expect(Fmt.duration(null, en), '');
    });

    test('follows the chosen language', () {
      // The unit suffixes used to be baked into this function as `m` and `h`,
      // so an Arabic UI showed "45m" next to Arabic labels.
      expect(Fmt.duration(45, ar), '45 د');
      expect(Fmt.duration(90, ar), '1 س 30 د');
    });
  });

  group('digits', () {
    // On-device, intl renders Arabic times with Arabic-Indic digits (٦:٠٠ م)
    // while every count in the UI stays Western, so a calendar cell showed
    // day "5" directly above "٦:٠٠ م". Dates are normalised to Western.
    test('an Arabic time carries no Arabic-Indic digits', () {
      Fmt.useLocale('ar');
      final out = Fmt.time(DateTime(2026, 9, 5, 18, 0));
      expect(out, isNot(matches(RegExp(r'[٠-٩۰-۹]'))));
      expect(out, contains('6'));
      Fmt.useLocale('en');
    });
  });

  group('Fmt.weekdayNarrow', () {
    // Sun 6 Sep 2026 through Sat 12 Sep 2026.
    final week = List.generate(7, (i) => DateTime(2026, 9, 6 + i));

    test('gives the English single letters', () {
      Fmt.useLocale('en');
      expect(week.map(Fmt.weekdayNarrow).toList(),
          ['S', 'M', 'T', 'W', 'T', 'F', 'S']);
    });

    test('gives seven distinguishable Arabic letters', () {
      // Taking substring(0, 1) of the *short* name — which is what the week
      // strips used to do — yields "ا" seven times in Arabic, because every
      // Arabic day name begins with "ال". The narrow skeleton does not.
      Fmt.useLocale('ar');
      final letters = week.map(Fmt.weekdayNarrow).toList();
      expect(letters, ['ح', 'ن', 'ث', 'ر', 'خ', 'ج', 'س']);
      expect(letters.toSet().length, 7);
      Fmt.useLocale('en');
    });
  });
}
