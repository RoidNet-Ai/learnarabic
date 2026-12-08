// Android back on the onboarding screen: asks first, a second press within
// 2 s exits.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:learnarabic/app.dart';
import 'package:learnarabic/core/state/app_state.dart';
import 'package:learnarabic/features/onboarding/onboarding_page.dart';
import 'package:learnarabic/widgets/back_scope.dart';

void main() {
  testWidgets('onboarding: back asks, then exits on a second press', (t) async {
    var exits = 0;
    BackScope.exit = () => exits++;
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [prefsProvider.overrideWithValue(prefs)],
        child: const SpokenEnglishApp(),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byType(OnboardingPage), findsOneWidget);

    Future<void> back() async {
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
    }

    await back();
    expect(find.byType(SnackBar), findsOneWidget);
    expect(exits, 0);
    await back();
    expect(exits, 1);
    await t.pump(const Duration(seconds: 3));
    await t.pumpAndSettle();
    await back();
    expect(exits, 1);
    await t.pump(const Duration(seconds: 3));
  });
}
