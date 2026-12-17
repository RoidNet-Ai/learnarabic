import 'package:flutter_test/flutter_test.dart';
import 'package:learnarabic/core/billing/billing.dart';

/// The paywall is dead without a RevenueCat key in the build: the SDK never
/// configures and no price can be shown. These are this app's own public keys,
/// read from the RevenueCat project on 2026-12-17.
void main() {
  test('the build carries this app\'s RevenueCat public keys', () {
    expect(BillingConfig.androidKey, 'goog_ERTjTKOleeJDWKmwZeeivULfALx');
    expect(BillingConfig.iosKey, 'appl_GhBqeVAsPHZayyZSxPcbEtYDvaR');
  });
}
