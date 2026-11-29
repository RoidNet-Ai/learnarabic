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
import 'package:learnarabic/core/state/app_state.dart';
import 'package:learnarabic/core/theme/app_theme.dart';
import 'package:learnarabic/features/home/home_page.dart';
import 'package:learnarabic/features/lesson/lesson_page.dart';
import 'package:learnarabic/features/settings/settings_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _loadFonts() async {
  Future<ByteData> b(String path) =>
      Future.value(File(path).readAsBytesSync().buffer.asByteData());
  final roboto = FontLoader('Roboto')
    ..addFont(b('test/fonts/Roboto-Regular.ttf'))
    ..addFont(b('test/fonts/Roboto-Medium.ttf'))
    ..addFont(b('test/fonts/Roboto-Bold.ttf'));
  await roboto.load();
  final deva = FontLoader('NotoAr')
    ..addFont(b('test/fonts/NotoNaskhArabic-Regular.ttf'))
    ..addFont(b('test/fonts/NotoNaskhArabic-Bold.ttf'));
  await deva.load();
  final ns = FontLoader('NotoSansL')..addFont(b('test/fonts/NotoSans-Regular.ttf'));
  await ns.load();
  final icons = File(
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (icons.existsSync()) {
    final l = FontLoader('MaterialIcons')
      ..addFont(Future.value(icons.readAsBytesSync().buffer.asByteData()));
    await l.load();
  }
}

ThemeData _withDeva(ThemeData t) => t.copyWith(
    textTheme: t.textTheme.apply(fontFamilyFallback: const ['NotoSansL', 'NotoAr']));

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
        theme: _withDeva(AppTheme.build(Brightness.light)),
        locale: Locale(_lang),
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: child,
      ),
    ),
  );
  await tester
      .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 900)));
  await tester.pumpAndSettle();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('generate store screenshots', (tester) async {
    if (Platform.environment['STORE_SHOTS'] != '1') return;
    await _loadFonts();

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

    final db = jsonDecode(File('assets/lessons/lessons.json')
        .readAsStringSync()) as Map<String, dynamic>;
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

    for (final lang in ['ar', 'en']) {
      _lang = lang;
      await _pumpScreen(tester, const HomePage(), prefs);
      await shot('01_home');
      await _pumpScreen(tester, LessonPage(lesson: yusuf), prefs);
      await shot('02_lesson');
      // quiz first question
      await _pumpScreen(tester, LessonPage(lesson: yusuf), prefs);
      await tester.fling(find.byType(ListView), const Offset(0, -5000), 10000);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.quiz_outlined));
      await tester.pumpAndSettle();
      await shot('03_quiz');
      await _pumpScreen(tester, const SettingsPage(), prefs);
      await shot('04_settings');
    }
  });
}
