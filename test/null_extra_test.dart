import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:learnarabic/app.dart';
import 'package:learnarabic/core/state/app_state.dart';
import 'package:learnarabic/features/home/home_page.dart';
import 'package:learnarabic/features/lesson/lesson_page.dart';

/// A route re-resolved without its extra (restore after the app was killed, a
/// deep link, a shell rebuild) must land on the subject list, not throw while
/// the page builds.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> boot() async {
    SharedPreferences.setMockInitialValues({
      'progress_v1': jsonEncode({
        'attempts': <String, int>{},
        'correct': <String, int>{},
        'missedStreak': <String, int>{},
        'bookmarks': <String>[],
        'exams': <dynamic>[],
        'daily': <String, int>{},
        'themeCode': 'system',
        'dailyGoal': 20,
        'localeCode': 'tr',
        'onboarded': true,
        'track': 'learnarabic',
        'disclaimerAccepted': true,
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    return ProviderContainer(
      overrides: [prefsProvider.overrideWithValue(prefs)],
    );
  }

  testWidgets('/lesson with no extra lands on home instead of throwing',
      (tester) async {
    final container = await boot();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const SpokenEnglishApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    GoRouter.of(tester.element(find.byType(HomePage))).go('/lesson');
    await tester.pumpAndSettle(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull, reason: 'no exception on /lesson');
    expect(find.byType(LessonPage), findsNothing, reason: 'lesson page not built');
    expect(find.byType(HomePage), findsOneWidget, reason: 'home is shown');
  });
}
