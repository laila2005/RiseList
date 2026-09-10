import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:voca/features/home/home_screen.dart';
import 'package:voca/l10n/app_localizations.dart';
import 'package:voca/models/enums.dart';
import 'package:voca/models/task.dart';
import 'package:voca/models/task_category.dart';
import 'package:voca/providers/app_providers.dart';
import 'package:voca/services/firebase_providers.dart';

/// Renders real screens in both languages.
///
/// The unit tests cover the formatters and the ARB files, but neither would
/// catch a screen that throws under `Directionality.rtl`, a `Row` that
/// overflows once a label is three times longer in Arabic, or a widget
/// reaching for a localization that is not in scope. Those only show up when
/// something is actually laid out.
///
/// A render-time overflow is a test failure here: `FlutterError.onError` fires
/// for "A RenderFlex overflowed", and `flutter_test` fails the test on it.
void main() {
  Task task({
    required String id,
    required String title,
    String category = 'Personal',
    int priority = 2,
    int? minutes,
    DateTime? at,
    bool done = false,
  }) =>
      Task(
        id: id,
        title: title,
        category: category,
        priority: priority,
        estimatedMinutes: minutes,
        scheduledStart: at,
        status: done ? TaskStatus.done : TaskStatus.pending,
        createdAt: DateTime(2026, 9, 1),
      );

  final today = DateTime.now();
  DateTime at(int h, int m) =>
      DateTime(today.year, today.month, today.day, h, m);

  final tasks = <Task>[
    task(id: 't1', title: 'Go to gym', minutes: 60, at: at(18, 0)),
    task(id: 't2', title: 'مذاكرة التفاضل', category: 'University',
        priority: 1, minutes: 90, at: at(9, 0)),
    task(id: 't3', title: 'Call Mom', at: at(20, 0), done: true),
    // No time and no duration: exercises the "nothing scheduled" branch.
    task(id: 't4', title: 'Buy milk', category: 'Work', priority: 3),
  ];

  final categories = <TaskCategory>[
    const TaskCategory(id: 'c1', name: 'Personal', colorHex: '#FF7675'),
    const TaskCategory(id: 'c2', name: 'University', colorHex: '#6C5CE7'),
    const TaskCategory(id: 'c3', name: 'Work', colorHex: '#00B894'),
  ];

  Widget harness(Locale locale, Widget child) => ProviderScope(
        overrides: [
          // Everything downstream reads from these three, so overriding them
          // keeps Firestore entirely out of the test.
          currentUidProvider.overrideWithValue('test-uid'),
          tasksProvider.overrideWith((ref) => Stream.value(tasks)),
          categoriesProvider.overrideWith((ref) => Stream.value(categories)),
          userDocProvider.overrideWith((ref) => Stream.value({
                'displayName': 'Laila',
                'currentStreak': 12,
                'longestStreak': 30,
                'settings': {'motivationEnabled': true},
              })),
        ],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: L.localizationsDelegates,
          supportedLocales: L.supportedLocales,
          home: child,
        ),
      );

  for (final (code, name) in [('en', 'English'), ('ar', 'Arabic')]) {
    group('Home in $name', () {
      testWidgets('renders without throwing or overflowing', (tester) async {
        await tester.pumpWidget(harness(Locale(code), const HomeScreen()));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        // The user's own content is never translated.
        expect(find.text('Go to gym'), findsOneWidget);
        expect(find.text('مذاكرة التفاضل'), findsOneWidget);
      });

      testWidgets('uses the chosen language for chrome', (tester) async {
        await tester.pumpWidget(harness(Locale(code), const HomeScreen()));
        await tester.pumpAndSettle();

        // Category chips are translated for display; the stored key is not.
        final expected = code == 'ar' ? 'شخصي' : 'Personal';
        final wrong = code == 'ar' ? 'Personal' : 'شخصي';
        expect(find.text(expected), findsWidgets);
        expect(find.text(wrong), findsNothing);
      });

      testWidgets('lays out in the right direction', (tester) async {
        await tester.pumpWidget(harness(Locale(code), const HomeScreen()));
        await tester.pumpAndSettle();

        // Arabic must flip the whole tree, which is what mirrors the nav bar,
        // the padding and the task rows.
        expect(
          Directionality.of(tester.element(find.text('Go to gym'))),
          code == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        );
      });
    });
  }

  testWidgets('a very long title does not overflow the card', (tester) async {
    // Arabic renders wider than English for the same meaning, so the layout
    // has to survive a title that does not fit. If a Row here is unbounded
    // this fails with "A RenderFlex overflowed".
    final long = List.filled(12, 'مهمة طويلة جدًا').join(' ');
    await tester.pumpWidget(ProviderScope(
      overrides: [
        currentUidProvider.overrideWithValue('test-uid'),
        tasksProvider.overrideWith(
            (ref) => Stream.value([task(id: 'long', title: long)])),
        categoriesProvider.overrideWith((ref) => Stream.value(categories)),
        userDocProvider.overrideWith((ref) => Stream.value(const {})),
      ],
      child: MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: L.localizationsDelegates,
        supportedLocales: L.supportedLocales,
        home: const HomeScreen(),
      ),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
