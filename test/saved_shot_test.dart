// SAVED_SHOT=1 flutter test test/saved_shot_test.dart -> build/pw/saved_ar.png
// Renders the Saved tab with nothing saved, in Arabic, to see the empty state
// and its suggested lessons as a reader sees them. Skipped in normal runs.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:learnarabic/core/state/app_state.dart';
import 'package:learnarabic/core/theme/app_theme.dart';
import 'package:learnarabic/features/saved/saved_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'saved empty shot',
    skip: Platform.environment['SAVED_SHOT'] == null,
    (tester) async {
      final sdk = Platform.environment['FLUTTER_ROOT']!;
      Future<ByteData> bytes(String n) async =>
          File('$sdk/bin/cache/artifacts/material_fonts/$n')
              .readAsBytesSync()
              .buffer
              .asByteData();
      Future<ByteData> f(String p) async =>
          File(p).readAsBytesSync().buffer.asByteData();
      final main = FontLoader('Fira Sans')
        ..addFont(f('assets/fonts/firasans/FiraSans-Regular.ttf'))
        ..addFont(f('assets/fonts/firasans/FiraSans-Bold.ttf'));
      await main.load();
      final alm = FontLoader('Almarai')
        ..addFont(f('assets/fonts/almarai/Almarai-Regular.ttf'))
        ..addFont(f('assets/fonts/almarai/Almarai-Bold.ttf'));
      await alm.load();
      final icons = FontLoader('MaterialIcons')
        ..addFont(bytes('MaterialIcons-Regular.otf'));
      await icons.load();

      tester.view.physicalSize = const Size(1170, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({'locale': 'ar'});
      final prefs = await SharedPreferences.getInstance();

      final key = GlobalKey();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [prefsProvider.overrideWithValue(prefs)],
          child: RepaintBoundary(
            key: key,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.build(Brightness.light),
              locale: const Locale('ar'),
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              supportedLocales: const [
                Locale('ar'),
                Locale('en'),
                Locale('tr'),
              ],
              home: const SavedPage(),
            ),
          ),
        ),
      );
      // The course comes from an asset bundle, so the isolate has to be let
      // through before the page can leave its spinner.
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(
          () => Future.delayed(const Duration(milliseconds: 200)),
        );
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(find.byType(SavedPage), findsOneWidget);
      await tester.runAsync(() async {
        final b =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await b.toImage(pixelRatio: 2);
        final data = await img.toByteData(format: ui.ImageByteFormat.png);
        File('build/pw/saved_ar.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(data!.buffer.asUint8List());
      });
    },
  );
}
