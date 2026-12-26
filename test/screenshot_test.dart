// Screenshot generator. Run with:
//   STORE_SHOTS=1 flutter test test/screenshot_test.dart --update-goldens
// Goldens land in test/screenshots/<lang>/*.png. Skipped in normal test runs.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:learnarabic/core/models/lesson.dart';
import 'package:learnarabic/core/review/review_store.dart';
import 'package:learnarabic/core/state/app_state.dart';
import 'package:learnarabic/core/theme/app_theme.dart';
import 'package:learnarabic/features/home/home_page.dart';
import 'package:learnarabic/features/lesson/lesson_page.dart';
import 'package:learnarabic/features/settings/settings_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _loadFonts() async {
  Future<ByteData> b(String path) =>
      Future.value(File(path).readAsBytesSync().buffer.asByteData());
  final fira = FontLoader('Fira Sans')
    ..addFont(b('assets/fonts/firasans/FiraSans-Regular.ttf'))
    ..addFont(b('assets/fonts/firasans/FiraSans-Bold.ttf'));
  await fira.load();
  final alm = FontLoader('Almarai')
    ..addFont(b('assets/fonts/almarai/Almarai-Regular.ttf'))
    ..addFont(b('assets/fonts/almarai/Almarai-Bold.ttf'))
    ..addFont(b('assets/fonts/almarai/Almarai-ExtraBold.ttf'));
  await alm.load();
  // A missing icon font is fatal, not skipped. Without it every icon in every
  // frame is an empty box and the capture still passes, which is the one
  // outcome worse than a red run: a set that ships.
  final root = Platform.environment['FLUTTER_ROOT'];
  final icons = root == null || root.isEmpty
      ? null
      : File(
          '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
        );
  if (icons == null || !icons.existsSync()) {
    throw StateError('MaterialIcons font not found under FLUTTER_ROOT: $root');
  }
  final l = FontLoader('MaterialIcons')
    ..addFont(Future.value(icons.readAsBytesSync().buffer.asByteData()));
  await l.load();
}

String _lang = 'ar';

Future<void> _pumpScreen(
  WidgetTester tester,
  Widget child,
  SharedPreferences prefs,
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
        locale: Locale(_lang),
        supportedLocales: const [Locale('en'), Locale('ar'), Locale('tr')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: child,
      ),
    ),
  );
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 900)),
  );
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // The body used to start `if (Platform.environment['STORE_SHOTS'] != '1')
  // return;`, which reports as a pass with no frame compared. A skip is the
  // same decision, reported.
  testWidgets('generate store screenshots', (tester) async {
    await _loadFonts();

    await _loadDeclaredFonts();
    SharedPreferences.setMockInitialValues({
      'learnarabic_progress_v1': jsonEncode({
        'themeCode': 'system',
        'localeCode': 'system',
        'onboarded': true,
        'disclaimerAccepted': true,
        'showPron': true,
        'streakDays': 5,
        'lastActiveDay': '2026-01-01',
        'savedIds': <String>['l09'],
        'doneIds': <String>['l01', 'l02', 'l03'],
        'quizBest': <String, int>{'l01': 3, 'l03': 2},
      }),
    });
    final prefs = (await tester.runAsync(SharedPreferences.getInstance))!;

    // The rows below say "Done - Quiz: 3/8" and "Quiz: 2/8", so the
    // review card has to have those answers behind it. Without this the
    // card read "Review: 0 due today - No answers recorded yet" two rows
    // under a finished quiz, the demo contradicting itself in one frame.
    // 16 answers, 5 right, missed ones scheduled from two days back.
    final seededAt = DateTime.now().subtract(const Duration(days: 2));
    for (var i = 0; i < 8; i++) {
      await ReviewStore.record(prefs, 'l01', i, i < 3, seededAt);
      await ReviewStore.record(prefs, 'l03', i, i < 2, seededAt);
    }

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
    final yusuf = lessons.firstWhere((s) => s.id == 'l09');

    Future<void> shot(String name) => expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('screenshots/$_lang/$name.png'),
    );

    await _pumpScreen(tester, const HomePage(), prefs);
    await _pumpScreen(tester, const HomePage(), prefs);

    final l01 = lessons.firstWhere((s) => s.id == 'l01');
    final l20 = lessons.firstWhere((s) => s.id == 'l20');
    Future<void> scroll(double dy) async {
      await tester.fling(find.byType(ListView).first, Offset(0, -dy), 10000);
      await tester.pumpAndSettle();
    }

    for (final lang
        in (Platform.environment['SHOT_LANGS']?.split(',') ??
            const ['ar', 'en', 'tr'])) {
      _lang = lang;
      await _pumpScreen(tester, const HomePage(), prefs);
      await shot('01_home');
      await _pumpScreen(tester, LessonPage(lesson: l01, seed: 7), prefs);
      await shot('02_letters');
      await _pumpScreen(tester, LessonPage(lesson: yusuf, seed: 7), prefs);
      await shot('03_greetings');
      await _pumpScreen(tester, LessonPage(lesson: yusuf, seed: 7), prefs);
      await scroll(700);
      await shot('04_greetings_more');
      await _pumpScreen(tester, LessonPage(lesson: l20, seed: 7), prefs);
      await shot('05_grammar_lesson');
      await _pumpScreen(tester, LessonPage(lesson: l20, seed: 7), prefs);
      await scroll(900);
      await shot('06_grammar_note');
      await _pumpScreen(tester, LessonPage(lesson: yusuf, seed: 7), prefs);
      await tester.fling(find.byType(ListView), const Offset(0, -5000), 10000);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.quiz_outlined));
      await tester.pumpAndSettle();
      await shot('07_quiz');
      await _pumpScreen(tester, LessonPage(lesson: yusuf, seed: 7), prefs);
      await scroll(1700);
      await shot('09_practice');
      await _pumpScreen(tester, const HomePage(), prefs);
      await scroll(1300);
      await shot('10_units');
      await _pumpScreen(tester, const SettingsPage(), prefs);
      await shot('08_settings');
    }
  }, skip: Platform.environment['STORE_SHOTS'] != '1');
}

/// Register every family the app declares in pubspec.yaml.
///
/// The loader above lists families by hand, so a family the theme names but that
/// list never mentions renders as Ahem in a headless capture: a solid block where
/// the text should be, with nothing failing. This walks pubspec instead.
Future<void> _loadDeclaredFonts() async {
  final lines = File('pubspec.yaml').readAsLinesSync();
  String? family;
  for (final line in lines) {
    final fam = RegExp(r'^\s*-\s*family:\s*(\S+)').firstMatch(line);
    if (fam != null) {
      family = fam.group(1);
      continue;
    }
    final asset = RegExp(r'^\s*-\s*asset:\s*(\S+)').firstMatch(line);
    if (asset != null && family != null) {
      final loader = FontLoader(family);
      loader.addFont(
        Future.value(
          File(asset.group(1)!).readAsBytesSync().buffer.asByteData(),
        ),
      );
      await loader.load();
    }
  }
}
