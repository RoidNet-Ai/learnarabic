// Proves the capture walker identifies the lessons tab by what the widget is,
// not by where it sits.
//
// The Arabic bar is mirrored, so a walker that falls back to the leftmost
// target starts from settings: it skipped the real lessons tab as a duplicate
// of the home frame and the run came back with four frames instead of five.
// The guard refused that set, which is why the Arabic and iPhone sets do not
// exist. These tests pin the identification the walker now depends on, against
// the same material library the app builds its widgets from.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../.github/ci/shots_test.dart' as walker;

Widget shell({required bool rtl, bool withLessonsTab = true}) {
  return MaterialApp(
    home: Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: const SizedBox.expand(),
        bottomNavigationBar: NavigationBar(
          selectedIndex: 0,
          destinations: [
            if (withLessonsTab)
              const NavigationDestination(
                icon: Icon(Icons.auto_stories_outlined),
                selectedIcon: Icon(Icons.auto_stories),
                label: '\u0627\u0644\u062f\u0631\u0648\u0633',
              ),
            const NavigationDestination(
              icon: Icon(Icons.bookmark_outline),
              selectedIcon: Icon(Icons.bookmark),
              label: '\u0627\u0644\u0645\u062d\u0641\u0648\u0638\u0629',
            ),
            const NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: '\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a',
            ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('the bar is read as widgets, not as pixels', (t) async {
    await t.pumpWidget(shell(rtl: true));
    await t.pumpAndSettle();
    expect(find.byType(NavigationDestination), findsNWidgets(3),
        reason: 'a walker importing another material library finds none of '
            'these and silently falls back to guessing from pixels');
    expect(walker.navTargets(t).length, 3);
  });

  testWidgets('in Arabic the lessons tab is the rightmost, and is found',
      (t) async {
    await t.pumpWidget(shell(rtl: true));
    await t.pumpAndSettle();
    final tabs = walker.navTargets(t);
    final home = walker.requireHomeTab(t, tabs);
    expect(home.dx, greaterThan(tabs[1].dx),
        reason: 'the Arabic bar is mirrored; the leftmost target is settings');
  });

  testWidgets('in English the lessons tab is the leftmost, and is found',
      (t) async {
    await t.pumpWidget(shell(rtl: false));
    await t.pumpAndSettle();
    final tabs = walker.navTargets(t);
    final home = walker.requireHomeTab(t, tabs);
    expect(home.dx, lessThan(tabs[1].dx));
  });

  testWidgets('an unreadable bar stops the walk instead of walking from the left',
      (t) async {
    await t.pumpWidget(shell(rtl: true, withLessonsTab: false));
    await t.pumpAndSettle();
    final tabs = walker.navTargets(t);
    expect(walker.homeTab(t), isNull);
    expect(() => walker.requireHomeTab(t, tabs), throwsStateError,
        reason: 'the old fallback walked from the leftmost tab, shot settings '
            'as tab1 and dropped the lessons tab as a duplicate frame');
  });
}
