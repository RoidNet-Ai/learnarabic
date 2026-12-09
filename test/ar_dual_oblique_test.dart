import 'package:flutter_test/flutter_test.dart';
import 'package:learnarabic/core/l10n/strings.dart';

void main() {
  test('dual after idafa head uses oblique form', () {
    final ar = Strings('ar');
    // streakDays ar: 'سلسلة: {n}' - سلسلة is an idafa head, so the dual
    // is genitive: يومين متتاليين, not يومان متتاليان.
    final s = ar.t('streakDays', {'n': '2'});
    expect(s.contains('يومين متتاليين'), isTrue, reason: s);
    expect(s.contains('يومان'), isFalse, reason: s);
  });
}
