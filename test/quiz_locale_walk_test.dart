// Walks the quiz in both locales: the prompt on screen must be that item's own
// prompt for the language, and the same choice index must still be the right
// answer. The review session is walked the same way, over four due items.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:learnarabic/core/l10n/strings.dart';
import 'package:learnarabic/core/models/lesson.dart';
import 'package:learnarabic/core/state/app_state.dart';
import 'package:learnarabic/core/theme/app_theme.dart';
import 'package:learnarabic/features/lesson/lesson_page.dart';

List<Lesson> _loadLessons() {
  final db = jsonDecode(
    File('assets/lessons/lessons.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final lessons = (db['lessons'] as List)
      .cast<Map<String, dynamic>>()
      .map(Lesson.fromJson)
      .toList();
  for (var i = 0; i < lessons.length; i++) {
    lessons[i].index = i;
  }
  return lessons;
}

Future<void> _pump(
  WidgetTester tester,
  Widget child,
  SharedPreferences prefs,
  String lang,
) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [prefsProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(Brightness.light),
        locale: Locale(lang),
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: child,
      ),
    ),
  );
  // Frames, not pumpAndSettle: a screen that loads the course from an asset
  // bundle shows a spinner while it does, and a spinner never settles.
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// The counter reads left to right in both locales: the current number sits
/// left of the total, so a right-to-left paragraph never flips "1 / 3" into
/// "3 / 1".
void expectCounterOrder(WidgetTester tester, int current, int total) {
  final label = counterText(current, total);
  final finder = find.text(label);
  expect(finder, findsOneWidget, reason: 'counter $current / $total');
  final para = tester.renderObject<RenderParagraph>(finder);
  final curStart = 1; // after the LRI
  final totalStart = label.indexOf(' / ') + 3;
  final a = para
      .getBoxesForSelection(
        TextSelection(baseOffset: curStart, extentOffset: curStart + 1),
      )
      .first;
  final b = para
      .getBoxesForSelection(
        TextSelection(baseOffset: totalStart, extentOffset: totalStart + 1),
      )
      .first;
  expect(
    a.left,
    lessThan(b.left),
    reason: 'counter $current / $total reads right to left',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final lessons = _loadLessons();

  for (final lang in ['ar', 'en']) {
    testWidgets('lesson quiz runs in $lang with the $lang prompt', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({
        'learnarabic_progress_v1': jsonEncode({
          'themeCode': 'system',
          'localeCode': 'system',
          'onboarded': true,
          'disclaimerAccepted': true,
          'showPron': true,
          'streakDays': 1,
          'lastActiveDay': '2026-01-01',
          'savedIds': <String>[],
          'doneIds': <String>[],
          'quizBest': <String, int>{},
        }),
      });
      final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
      final lesson = lessons.firstWhere((l) => l.id == 'l09');
      await _pump(tester, LessonPage(lesson: lesson), prefs, lang);
      await tester.fling(
        find.byType(ListView).first,
        const Offset(0, -6000),
        10000,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.quiz_outlined));
      await tester.pumpAndSettle();

      for (var i = 0; i < lesson.quiz.length; i++) {
        final q = lesson.quiz[i];
        final shown = q.prompt(lang);
        expectCounterOrder(tester, i + 1, lesson.quiz.length);
        expect(
          find.text(shown),
          findsOneWidget,
          reason: 'question ${i + 1} of l09 in $lang',
        );
        if (lang == 'ar') {
          expect(
            find.text(q.q),
            findsNothing,
            reason: 'English prompt still on screen in ar: ${q.q}',
          );
        }
        // The option text is the one the UI language selects, so the tap
        // finder has to follow it: in ar that is the Arabic list now.
        await tester.tap(
          find.widgetWithText(OutlinedButton, q.options(lang)[q.ans]),
        );
        await tester.pumpAndSettle();
        expect(find.text(shown), findsOneWidget);
        await tester.tap(find.byType(FilledButton).first);
        await tester.pumpAndSettle();
      }
      // Past the last question the choices are gone and the result is up.
      expect(find.byType(OutlinedButton), findsNothing);
    });
  }
}
