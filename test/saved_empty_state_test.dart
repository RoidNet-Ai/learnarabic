import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:learnarabic/core/state/app_state.dart';
import 'package:learnarabic/core/theme/app_theme.dart';
import 'package:learnarabic/features/saved/saved_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The Saved tab with nothing saved must not be a dead end: the line that
/// explains it, then lessons the user has not opened, ready to tap.
void main() {
  testWidgets('the empty Saved tab offers lessons to start', (tester) async {
    SharedPreferences.setMockInitialValues({'locale': 'ar'});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [prefsProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: AppTheme.build(Brightness.light),
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar'), Locale('en'), Locale('tr')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: const SavedPage(),
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future.delayed(const Duration(milliseconds: 200)),
      );
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.textContaining('لا توجد دروس محفوظة'), findsOneWidget);
    expect(find.text('ابدأ بهذه الدروس'), findsOneWidget);
    expect(find.byType(ListTile), findsNWidgets(4));
  });
}
