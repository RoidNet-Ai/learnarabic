import 'package:flutter_test/flutter_test.dart';

import 'package:learnarabic/core/state/app_state.dart';

void main() {
  test(
    'a stored setting outside the control list falls back to the default',
    () {
      final bad = const ProgressData().copyWith(
        themeCode: 'neon',
        localeCode: 'de',
      );
      final clean = bad.sanitized();
      expect(clean.themeCode, 'system');
      expect(clean.localeCode, 'system');
    },
  );

  test('a stored setting the controls offer is kept as it is', () {
    final good = const ProgressData().copyWith(
      themeCode: 'dark',
      localeCode: 'ar',
    );
    final clean = good.sanitized();
    expect(clean.themeCode, 'dark');
    expect(clean.localeCode, 'ar');
  });
}
