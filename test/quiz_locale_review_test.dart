// The review screen's four due items must read in the UI language: the list
// and the session both show the item's own prompt for that language.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:learnarabic/core/l10n/strings.dart';
import 'package:learnarabic/core/models/lesson.dart';
import 'package:learnarabic/core/review/leitner.dart';
import 'package:learnarabic/core/state/app_state.dart';
import 'package:learnarabic/core/theme/app_theme.dart';
import 'package:learnarabic/features/review/review_page.dart';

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

const reviewIds = ['l09:2', 'l05:1', 'l01:0', 'l29:1'];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final lessons = _loadLessons();

  LessonQuiz quizOf(String id) {
    final k = id.lastIndexOf(':');
    final l = lessons.firstWhere((x) => x.id == id.substring(0, k));
    return l.quiz[int.parse(id.substring(k + 1))];
  }

  // Both locales in one test: the course asset loads once, so the second pass
  // reads the same data the app would.
  testWidgets('review list and session read in the UI language', (
    tester,
  ) async {
    for (final lang in ['ar', 'en']) {
      SharedPreferences.setMockInitialValues({});
      final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;
      for (final id in reviewIds) {
        // Missed long ago, so all four are due now.
        await Leitner.record(prefs, id, false, DateTime(2020, 1, 1));
      }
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
            home: const ReviewPage(),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pump();
      await tester.pump();

      for (final id in reviewIds) {
        expect(
          find.text(quizOf(id).prompt(lang)),
          findsOneWidget,
          reason: 'review list item $id in $lang',
        );
      }

      await tester.tap(find.byKey(const Key('review_start')));
      await tester.pumpAndSettle();
      for (var i = 0; i < reviewIds.length; i++) {
        final q = quizOf(reviewIds[i]);
        expectCounterOrder(tester, i + 1, reviewIds.length);
        expect(
          find.text(q.prompt(lang)),
          findsOneWidget,
          reason: 'review question $i in $lang',
        );
        // The option text is the one the UI language selects; in ar that is
        // the Arabic list now, so the tap finder follows it.
        await tester.tap(
          find.widgetWithText(OutlinedButton, q.options(lang)[q.ans]),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byType(FilledButton).first);
        await tester.pumpAndSettle();
      }
      expect(prefs.getInt('answers_total_v1'), reviewIds.length);
      await tester.pumpWidget(const SizedBox());
    }
  });
}
