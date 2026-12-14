// The Arabic corpus is only visible if the screens draw it right to left.
//
// This pumps the real lesson page in the ar locale and reads the rendered
// paragraphs: the phrase gloss and the grammar explanation must be the Arabic
// values from the corpus, and both must lay out right to left. Arabic forced
// left to right moves a question mark and a comma to the wrong end of the
// sentence, which is the defect this guards.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// The paragraph that draws [text] must lay it out right to left.
void expectRtl(WidgetTester tester, String text, String what) {
  final finder = find.text(text);
  expect(finder, findsOneWidget, reason: what);
  final para = tester.renderObject<RenderParagraph>(finder);
  expect(
    para.textDirection,
    TextDirection.rtl,
    reason: '$what is drawn left to right',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final lessons = _loadLessons();

  testWidgets('the ar lesson page draws its Arabic gloss and explanation rtl', (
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
    final lesson = lessons.firstWhere((l) => l.id == 'l01');
    await _pump(tester, LessonPage(lesson: lesson), prefs, 'ar');

    final phrase = lesson.phrases.first;
    expect(phrase.glossAr, isNotEmpty);
    expectRtl(tester, phrase.glossAr, 'the phrase gloss "${phrase.en}"');
    expect(
      find.text(phrase.en),
      findsNothing,
      reason: 'the English gloss is still on screen in ar: ${phrase.en}',
    );

    // The grammar card sits below the phrase list, so scroll it in.
    await tester.fling(
      find.byType(ListView).first,
      const Offset(0, -6000),
      10000,
    );
    await tester.pumpAndSettle();
    expect(lesson.grammar.explainAr, isNotEmpty);
    expectRtl(tester, lesson.grammar.explainAr, 'the grammar explanation');
    expect(
      find.text(lesson.grammar.explain),
      findsNothing,
      reason: 'the English explanation is still on screen in ar',
    );
  });
  testWidgets('the ar quiz draws its Arabic options rtl', (tester) async {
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
    await _pump(tester, LessonPage(lesson: lesson), prefs, 'ar');
    await tester.fling(
      find.byType(ListView).first,
      const Offset(0, -6000),
      10000,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.quiz_outlined));
    await tester.pumpAndSettle();

    final q = lesson.quiz.first;
    expect(q.choicesAr.length, q.choices.length);
    expectRtl(tester, q.choicesAr.first, 'the first quiz option');
    expect(
      find.text(q.choices.first),
      findsNothing,
      reason: 'the English option is still on screen in ar: ${q.choices.first}',
    );
  });
}
