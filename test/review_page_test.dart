import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:learnarabic/core/review/leitner.dart';
import 'package:learnarabic/core/state/app_state.dart';
import 'package:learnarabic/features/review/review_page.dart';

void main() {
  testWidgets('review page lists a missed question and runs the session', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    // Missed long ago, so it is due now.
    await Leitner.record(prefs, 'l01:0', false, DateTime(2020, 1, 1));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [prefsProvider.overrideWithValue(prefs)],
        child: const MaterialApp(home: ReviewPage()),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('review_start')), findsOneWidget);
    expect(find.textContaining('(1)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('review_start')));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 / 1'), findsOneWidget);
    await tester.tap(find.byType(OutlinedButton).first);
    await tester.pumpAndSettle();
    expect(prefs.getInt('answers_total_v1'), 1);
  });
}
