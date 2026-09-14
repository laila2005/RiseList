import 'package:flutter_test/flutter_test.dart';
import 'package:voca/core/datetime/arabic_when.dart';

/// Fed with the *actual* strings a model produced, not clean ones.
///
/// Captured from an A/B run against Llama-3.1-8B (hermes3) on 14 Sept 2026,
/// on the transcript recorded on the device that day. The model was asked for
/// the time expression verbatim and instead copied surrounding words — "أكلم
/// ماما بالليل" rather than "بالليل". That is the realistic input, so the
/// resolver has to tolerate it: it scans for patterns rather than requiring an
/// exact phrase, and these tests hold it to that.
void main() {
  // Mon 14 Sep 2026, 20:48 — the moment of the recording.
  final now = DateTime(2026, 9, 14, 20, 48);
  DateTime? at(String s) => resolveArabicWhen(s, now: now)?.start;

  test('a whole clause still resolves to the time inside it', () {
    // Model emitted the verb and object too.
    expect(at('أكلم ماما بالليل'), DateTime(2026, 9, 14, 20, 0));
  });

  test('an English task phrase with an Arabic time still resolves', () {
    expect(at('pay the electricity bill الأسبوع الجاي'),
        DateTime(2026, 9, 21));
  });

  test('a leading conjunction does not break the clock', () {
    // "والجيم الساعة ٦" — the model kept the "و". A bare 6 is the evening:
    // nobody goes to the gym at 6 a.m. without saying "الصبح".
    expect(at('والجيم الساعة ٦'), DateTime(2026, 9, 15, 18, 0));
  });

  test('a mangled deadline still finds the hour, and reads it as PM', () {
    // The model emitted "بقبل ٥" in one run — a typo'd "قبل ٥". A bare hour in
    // a deadline is overwhelmingly afternoon: a student finishing an assignment
    // "before 5" does not mean 5 a.m.
    expect(at('بقبل ٥')?.hour, 17);
    expect(at('قبل ٥')?.hour, 17);
    // ...unless they said morning.
    expect(at('قبل ٥ الصبح')?.hour, 5);
  });

  test('day plus part-of-day plus clock resolves to the clock', () {
    expect(at('بكرة الصبح الساعة ٩'), DateTime(2026, 9, 15, 9, 0));
  });

  test('a task phrase with no time resolves to nothing', () {
    // The model put the task text in rawWhen and marked it none; the resolver
    // must not hallucinate a time out of it.
    expect(resolveArabicWhen('buy milk', now: now), isNull);
    expect(resolveArabicWhen('شراء الحليب', now: now), isNull);
  });
}
