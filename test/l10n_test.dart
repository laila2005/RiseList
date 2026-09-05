import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:voca/l10n/app_localizations.dart';
import 'package:voca/l10n/app_localizations_ar.dart';
import 'package:voca/l10n/app_localizations_en.dart';

/// Guards the two ways a bilingual UI rots quietly:
///
/// 1. A key is added to `app_en.arb` and never translated, so Arabic users
///    silently fall back to English (gen-l10n only warns, it does not fail).
/// 2. A string is translated but the widget still holds the literal — which is
///    how `e.g. Fitness`, `sub-tasks` and the journal date line stayed English
///    long after their keys existed.
///
/// (2) cannot be fully automated, but an unreferenced key is a strong signal,
/// so this also flags keys nothing in `lib/` uses.
void main() {
  Map<String, dynamic> arb(String name) =>
      jsonDecode(File('lib/l10n/$name').readAsStringSync())
          as Map<String, dynamic>;

  Set<String> keys(Map<String, dynamic> m) =>
      m.keys.where((k) => !k.startsWith('@')).toSet();

  final en = arb('app_en.arb');
  final ar = arb('app_ar.arb');

  test('every English string has an Arabic translation', () {
    expect(keys(en).difference(keys(ar)), isEmpty,
        reason: 'untranslated keys in app_ar.arb');
  });

  test('Arabic has no keys English does not', () {
    expect(keys(ar).difference(keys(en)), isEmpty,
        reason: 'orphaned keys in app_ar.arb');
  });

  test('no Arabic value was left as the English source text', () {
    // Placeholder-only values ("{count}") and shared symbols are legitimately
    // identical; prose is not.
    final same = <String>[];
    for (final k in keys(en)) {
      final e = en[k], a = ar[k];
      if (e is! String || a is! String) continue;
      // The product name is deliberately the same in both languages.
      final prose = e.replaceAll('RiseList', '');
      if (e == a && RegExp(r'[A-Za-z]{4,}').hasMatch(prose)) same.add(k);
    }
    expect(same, isEmpty, reason: 'Arabic still reads as English');
  });

  test('every key is actually referenced from lib/', () {
    final source = StringBuffer();
    for (final f in Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart') && !f.path.contains('l10n'))) {
      source.write(f.readAsStringSync());
    }
    final text = source.toString();
    final unused = keys(en).where((k) => !text.contains(k)).toList()..sort();
    expect(unused, isEmpty,
        reason: 'translated but never shown — the widget likely still holds '
            'the literal');
  });

  test('both languages are offered and reachable', () {
    expect(L.supportedLocales.map((l) => l.languageCode),
        containsAll(['en', 'ar']));
    expect(lookupL(const Locale('ar')), isA<LAr>());
    expect(lookupL(const Locale('en')), isA<LEn>());
  });
}
