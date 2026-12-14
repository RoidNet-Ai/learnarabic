import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learnarabic/core/review/leitner.dart';
import 'package:learnarabic/core/review/review_store.dart';
import 'package:learnarabic/core/state/app_state.dart';
import 'package:learnarabic/features/settings/reminder_tile.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final d0 = DateTime(2026, 1, 10);
  test(
    'a miss is due next day, climbs, graduates; a hit on a new id is ignored',
    () async {
      SharedPreferences.setMockInitialValues({});
      final p = await SharedPreferences.getInstance();
      await Leitner.record(p, 'l1:0', true, d0);
      expect(Leitner.scheduledCount(p), 0);
      await Leitner.record(p, 'l1:0', false, d0);
      expect(Leitner.dueIds(p, d0), isEmpty);
      var day = d0.add(const Duration(days: 1));
      expect(Leitner.dueIds(p, day), ['l1:0']);
      for (var i = 0; i < 5; i++) {
        await Leitner.record(p, 'l1:0', true, day);
        day = day.add(const Duration(days: 20));
      }
      expect(Leitner.scheduledCount(p), 0);
    },
  );

  test('answer tally counts every answer and misses are scheduled', () async {
    SharedPreferences.setMockInitialValues({});
    final p = await SharedPreferences.getInstance();
    await ReviewStore.record(p, 'a', 0, true, d0);
    await ReviewStore.record(p, 'a', 1, false, d0);
    expect(ReviewStore.total(p), 2);
    expect(ReviewStore.correct(p), 1);
    expect(ReviewStore.missedCount(p), 1);
  });

  testWidgets('reminder is off by default and stays off without permission', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [prefsProvider.overrideWithValue(prefs)],
        child: const MaterialApp(home: Scaffold(body: ReminderTile())),
      ),
    );
    await tester.pumpAndSettle();
    final sw = find.byKey(const Key('reminder_switch'));
    expect(tester.widget<SwitchListTile>(sw).value, isFalse);
    await tester.tap(sw);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(sw).value, isFalse);
    expect(prefs.getBool('reminder_on') ?? false, isFalse);
  });
}
