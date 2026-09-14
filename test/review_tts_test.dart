import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:voca/features/review/review_args.dart';
import 'package:voca/features/review/review_screen.dart';
import 'package:voca/l10n/app_localizations.dart';
import 'package:voca/models/parsed_task_draft.dart';
import 'package:voca/providers/app_providers.dart';
import 'package:voca/services/firebase_providers.dart';

void main() {
  testWidgets('ReviewScreen builds without a Localizations error', (t) async {
    await t.pumpWidget(ProviderScope(
      overrides: [
        currentUidProvider.overrideWithValue('u'),
        categoriesProvider.overrideWith((ref) => Stream.value(const [])),
        userDocProvider.overrideWith((ref) => Stream.value(const {})),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: L.localizationsDelegates,
        supportedLocales: L.supportedLocales,
        home: ReviewScreen(
          args: ReviewArgs('', [
            ParsedTaskDraft.fromJson(const {'title': 'Gym'}),
          ]),
        ),
      ),
    ));
    await t.pump();
    expect(t.takeException(), isNull);
  });
}
