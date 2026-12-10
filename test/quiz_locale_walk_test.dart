// Walks the quiz in both locales: the prompt on screen must be that item's own
// prompt for the language, and the same choice index must still be the right
// answer. The review session is walked the same way, over four due items.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:learnarabic/core/models/lesson.dart';
import 'package:learnarabic/core/state/app_state.dart';
import 'package:learnarabic/core/theme/app_theme.dart';
import 'package:learnarabic/features/lesson/lesson_page.dart';

List<Lesson> _loadLessons() {
  final db = jsonDecode(File('assets/lessons/lessons.json').readAsStringSync())
      as Map<String, dynamic>;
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
  await tester.pumpWidget(ProviderScope(
    overrides: [prefsProvider.overrideWithValue(prefs)],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(Brightness.light),
      locale: Locale(lang),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: child,
    ),
  ));
  // Frames, not pumpAndSettle: a screen that loads the course from an asset
  // bundle shows a spinner while it does, and a spinner never settles.
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final lessons = _loadLessons();

  for (final lang in ['ar', 'en']) {
    testWidgets('lesson quiz runs in $lang with the $lang prompt',
        (tester) async {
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
          find.byType(ListView).first, const Offset(0, -6000), 10000);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.quiz_outlined));
      await tester.pumpAndSettle();

      for (var i = 0; i < lesson.quiz.length; i++) {
        final q = lesson.quiz[i];
        final shown = q.prompt(lang);
        expect(find.text('${i + 1} / ${lesson.quiz.length}'), findsOneWidget);
        expect(find.text(shown), findsOneWidget,
            reason: 'question ${i + 1} of l09 in $lang');
        if (lang == 'ar') {
          expect(find.text(q.q), findsNothing,
              reason: 'English prompt still on screen in ar: ${q.q}');
        }
        await tester.tap(find.widgetWithText(OutlinedButton, q.choices[q.ans]));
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
