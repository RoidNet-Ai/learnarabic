import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:learnarabic/app.dart';
import 'package:learnarabic/core/billing/billing.dart';
import 'package:learnarabic/core/state/app_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Billing configured, not Pro: gating applies exactly as for a free user.
class _FreeBilling extends BillingNotifier {
  @override
  BillingState build() => const BillingState(configured: true);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('free tour: onboarding count, free lesson, lock, paywall',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'learnarabic_progress_v1': jsonEncode({
        'themeCode': 'light',
        'localeCode': 'en',
        'onboarded': false,
        'disclaimerAccepted': false,
        'firstPaywallShown': true,
        'welcomeShown': true,
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        billingProvider.overrideWith(_FreeBilling.new),
      ],
      child: const LearnArabicApp(),
    ));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    // Onboarding: real lesson count, language chips intact.
    expect(find.textContaining('60 offline lessons'), findsOneWidget);
    expect(find.text('Auto'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);

    // Finish onboarding -> home with locked lessons visible.
    await tester.tap(find.byType(FilledButton).last);
    await tester.pumpAndSettle(const Duration(seconds: 2));
    await tester.scrollUntilVisible(find.text('I understand'), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('I understand'));
    await tester.pumpAndSettle(const Duration(seconds: 2));

    // First (free) lesson opens with phrases and a quiz entry.
    // (ListTile 0 is the review card.)
    await tester.tap(find.byType(ListTile).at(1));
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('Phrases'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Lesson quiz'), 300,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Lesson quiz'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle(const Duration(seconds: 1));

    // A locked lesson (5th in script unit: 4 free of 10) shows the lock
    // screen with rewarded-ad and Pro entries.
    for (var i = 0;
        i < 12 && find.byIcon(Icons.lock_outline).evaluate().isEmpty;
        i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));
    }
    expect(find.byIcon(Icons.lock_outline), findsWidgets);
    final lockedTile = find
        .ancestor(
            of: find.byIcon(Icons.lock_outline).first,
            matching: find.byType(ListTile))
        .first;
    await tester.ensureVisible(lockedTile);
    await tester.pumpAndSettle();
    await tester.tap(lockedTile);
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('Pro lesson'), findsOneWidget);
    expect(find.textContaining('22 of 60 lessons'), findsOneWidget);
    expect(find.text('Watch an ad to open this lesson today'), findsOneWidget);
    expect(find.text('Unlock all lessons'), findsOneWidget);

    // Paywall opens from the lock screen.
    await tester.tap(find.text('Unlock all lessons'));
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.textContaining('lesson'), findsWidgets);
    // Comparison table needs loaded offerings; legal links always show.
    for (var i = 0;
        i < 8 && find.text('Privacy policy').evaluate().isEmpty;
        i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pumpAndSettle(const Duration(milliseconds: 500));
    }
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(find.text('Terms of use'), findsOneWidget);

    // Settings: theme/language pickers are wrap chips, no segmented
    // control anywhere, labels never break mid-word.
    await tester.pageBack();
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await tester.pageBack();
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await tester.tap(find.byIcon(Icons.settings_outlined).last);
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.byType(SegmentedButton<String>), findsNothing);
    expect(find.text('System'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
  });
}
