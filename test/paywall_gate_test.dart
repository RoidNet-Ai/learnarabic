import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learnarabic/core/billing/billing.dart';
import 'package:learnarabic/core/state/app_state.dart' show prefsProvider;
import 'package:learnarabic/features/paywall/paywall_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:learnarabic/core/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The free tier starts biting for fresh installs only. A device that already
/// ran this app keeps the access it has today: its stored progress blob is the
/// proof that it was here before the store key shipped, and it is the only
/// thing that separates the two cases.
class _PricedBilling extends BillingNotifier {
  _PricedBilling(this.offering);
  final Offering offering;
  @override
  BillingState build() =>
      BillingState(configured: true, current: offering, grandfathered: true);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  String progress() => jsonEncode({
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
  });

  Future<ProviderContainer> boot(Map<String, Object> seed) async {
    SharedPreferences.setMockInitialValues(seed);
    final prefs = await SharedPreferences.getInstance();
    return ProviderContainer(
      overrides: [prefsProvider.overrideWithValue(prefs)],
    );
  }

  test('a fresh install meets the gate', () async {
    final container = await boot({});
    addTearDown(container.dispose);
    final billing = container.read(billingProvider);
    // Let the provider's start-up microtask finish before the container goes
    // away, so the test judges the branch and not a disposal race.
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(billing.grandfathered, isFalse);
    expect(
      billing.gating,
      isTrue,
      reason: 'a new install with a store key is held to the free tier',
    );
  });

  testWidgets('the paywall prices the plans RevenueCat actually serves', (
    tester,
  ) async {
    // The exact identifiers the RoidNet Learnarabic project serves: bundle
    // prefixed, with Google's base plan suffix on the subscriptions.
    Package pkg(String id, String price) => Package.fromJson({
      'identifier': r'$rc_monthly',
      'packageType': 'MONTHLY',
      'product': {
        'identifier': id,
        'description': 'Pro',
        'title': 'Pro',
        'price': 19.99,
        'priceString': price,
        'currencyCode': 'USD',
        'productCategory': 'SUBSCRIPTION',
      },
      'presentedOfferingContext': {'offeringIdentifier': 'default'},
    });
    final offering = Offering(
      'default',
      'Default',
      const {},
      [
        pkg('com.roidnet.learnarabic.pro_monthly:monthly', r'$3.99'),
        pkg('com.roidnet.learnarabic.pro_yearly:yearly', r'$19.99'),
      ],
      monthly: null,
      annual: null,
    );

    SharedPreferences.setMockInitialValues({
      'learnarabic_progress_v1': progress(),
    });
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        billingProvider.overrideWith(() => _PricedBilling(offering)),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: PaywallPage(
            args: const PaywallArgs(source: PaywallSource.settings),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('3.99'), findsWidgets);
    expect(find.textContaining('19.99'), findsWidgets);
  });

  test('a device that already had the app never meets it', () async {
    final container = await boot({'learnarabic_progress_v1': progress()});
    addTearDown(container.dispose);
    final billing = container.read(billingProvider);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(billing.grandfathered, isTrue);
    expect(
      billing.gating,
      isFalse,
      reason: 'nothing is taken away from a reader who was here yesterday',
    );
  });
}
