import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:learnarabic/main.dart' as app;

Future<void> pumpFor(WidgetTester t, int ms) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

const _go = [
  'next', 'continue', 'start', 'get started', 'begin', 'done', "let's go", 'ok', 'got it', 'accept',
  'ileri', 'i\u0307leri', 'devam', 'ba\u015fla', 'basla', 'bitti', 'tamam', 'kabul',
  '\u0627\u0644\u062a\u0627\u0644\u064a', '\u0645\u062a\u0627\u0628\u0639\u0629', '\u0627\u0628\u062f\u0623', '\u062a\u0645', '\u0645\u0648\u0627\u0641\u0642',
];

List<Offset> bottomIcons(WidgetTester t) {
  final size = t.view.physicalSize / t.view.devicePixelRatio;
  final res = <Offset>[];
  for (final e in find.byType(Icon).evaluate()) {
    try {
      final c = t.getCenter(find.byElementPredicate((x) => x == e));
      if (c.dy > size.height * 0.86 && c.dy < size.height - 4) res.add(c);
    } catch (_) {}
  }
  res.sort((a, b) => a.dx.compareTo(b.dx));
  final out = <Offset>[];
  for (final o in res) {
    if (out.isEmpty || (o.dx - out.last.dx).abs() > 20) out.add(o);
  }
  return out;
}

Offset? goButton(WidgetTester t) {
  Offset? best;
  for (final e in find.byType(Text).evaluate()) {
    final w = e.widget as Text;
    final s = (w.data ?? w.textSpan?.toPlainText() ?? '').trim().toLowerCase();
    if (s.isEmpty) continue;
    if (!(_go.contains(s) || _go.any((k) => k.length > 3 && s.startsWith(k)) || s.startsWith('start ') || s.startsWith('ba\u015fla') || s.startsWith('\u0627\u0628\u062f\u0623'))) continue;
    try {
      final c = t.getCenter(find.byElementPredicate((x) => x == e));
      if (best == null || c.dy > best.dy) best = c;
    } catch (_) {}
  }
  if (best != null) return best;
  final size = t.view.physicalSize / t.view.devicePixelRatio;
  for (final e in find.byType(Text).evaluate()) {
    final w = e.widget as Text;
    final s = (w.data ?? '').trim().toLowerCase();
    if (s.isEmpty || s == 'back' || s == 'skip' || s == 'geri' || s.startsWith('skip')) continue;
    try {
      final c = t.getCenter(find.byElementPredicate((x) => x == e));
      if (c.dy > size.height * 0.85 && c.dy < size.height - 4 && (best == null || c.dx > best.dx)) best = c;
    } catch (_) {}
  }
  return best;
}

Offset? closeIcon(WidgetTester t) {
  final size = t.view.physicalSize / t.view.devicePixelRatio;
  Offset? best;
  for (final e in find.byType(Icon).evaluate()) {
    final w = e.widget as Icon;
    if (w.icon != Icons.close && w.icon != Icons.cancel) continue;
    try {
      final c = t.getCenter(find.byElementPredicate((x) => x == e));
      if (c.dy < size.height * 0.25 && (best == null || c.dy < best.dy)) best = c;
    } catch (_) {}
  }
  return best;
}

String pageSig(WidgetTester t) {
  final parts = <String>[];
  for (final e in find.byType(Text).evaluate().take(40)) {
    final w = e.widget as Text;
    final s = (w.data ?? w.textSpan?.toPlainText() ?? '').trim();
    if (s.isNotEmpty) parts.add(s);
  }
  return parts.join('|');
}

List<Offset> navBar(WidgetTester t) {
  final size = t.view.physicalSize / t.view.devicePixelRatio;
  final pts = <Offset>[];
  for (final e in find.byType(Icon).evaluate()) {
    try {
      final c = t.getCenter(find.byElementPredicate((x) => x == e));
      if (c.dy > size.height * 0.78) pts.add(c);
    } catch (_) {}
  }
  if (pts.length < 2) return const [];
  final buckets = <List<Offset>>[];
  for (final p in pts) {
    var placed = false;
    for (final b in buckets) {
      if ((b.first.dy - p.dy).abs() < 14) {
        b.add(p);
        placed = true;
        break;
      }
    }
    if (!placed) buckets.add(<Offset>[p]);
  }
  buckets.removeWhere((b) => b.length < 2);
  if (buckets.isEmpty) return const [];
  buckets.sort((a, b) {
    final c = b.length.compareTo(a.length);
    if (c != 0) return c;
    return b.first.dy.compareTo(a.first.dy);
  });
  final row = buckets.first;
  row.sort((a, b) => a.dx.compareTo(b.dx));
  final out = <Offset>[];
  for (final o in row) {
    if (out.isEmpty || (o.dx - out.last.dx).abs() > 30) out.add(o);
  }
  return out.length >= 2 ? out : const [];
}

Offset? midRow(WidgetTester t) {
  final size = t.view.physicalSize / t.view.devicePixelRatio;
  Offset? best;
  var bestD = 1e9;
  for (final e in find.byType(Text).evaluate()) {
    final w = e.widget as Text;
    final s = (w.data ?? '').trim();
    if (s.length < 4) continue;
    try {
      final c = t.getCenter(find.byElementPredicate((x) => x == e));
      if (c.dy < size.height * 0.22 || c.dy > size.height * 0.85) continue;
      final d = (c.dy - size.height * 0.5).abs();
      if (d < bestD) {
        bestD = d;
        best = c;
      }
    } catch (_) {}
  }
  return best;
}


const _cta = [
  'mock exam', 'exam simulator', 'full exam', 'practice test', 'deneme s\u0131nav\u0131',
  'quick', 'flashcards', 'quiz', 'study plan', '\u00e7al\u0131\u015fma plan\u0131',
];

Offset? ctaButton(WidgetTester t) {
  final size = t.view.physicalSize / t.view.devicePixelRatio;
  Offset? best;
  for (final e in find.byType(Text).evaluate()) {
    final w = e.widget as Text;
    final s = (w.data ?? '').trim().toLowerCase();
    if (s.isEmpty) continue;
    if (!_cta.any((k) => s.contains(k))) continue;
    try {
      final c = t.getCenter(find.byElementPredicate((x) => x == e));
      if (c.dy < size.height * 0.15 || c.dy > size.height * 0.9) continue;
      if (best == null || c.dy < best.dy) best = c;
    } catch (_) {}
  }
  return best;
}

void main() {
  final b = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('store shots', (t) async {
    const dirPath = String.fromEnvironment('SHOT_DIR', defaultValue: '/tmp/shots/x');
    // The language comes from the app's own setting, not the simulator locale,
    // so an Arabic pass really renders the Arabic UI.
    const shotLang = String.fromEnvironment('SHOT_LANG', defaultValue: 'en');
    Directory(dirPath).createSync(recursive: true);
    var n = 0;
    Future<void> shot(String label) async {
      await b.convertFlutterSurfaceToImage();
      await t.pump();
      final bytes = await b.takeScreenshot('s$n');
      final p = '$dirPath/${(++n).toString().padLeft(2, '0')}.png';
      File(p).writeAsBytesSync(bytes);
      // The guard reads this: which screen each file is.
      File('$dirPath/manifest.txt').writeAsStringSync('$p $label#$n\n', mode: FileMode.append);
      debugPrint('SHOT $n $label');
    }

    // Screens already photographed. A screen captured under one id is never
    // photographed again under another, so a tap that lands in a nested flow
    // cannot fill the set with the same screen under different names.
    final seen = <String>{};
    Future<bool> shotScreen(String label) async {
      if (!seen.add(pageSig(t))) {
        debugPrint('SKIP $label: screen already captured');
        return false;
      }
      await shot(label);
      return true;
    }
    final sp = await SharedPreferences.getInstance();
    // Fixture: a plausible used device, for screenshots only. Never runs in a real install.
    final _now = DateTime.now();
    final _todayN = DateTime.utc(_now.year, _now.month, _now.day).millisecondsSinceEpoch ~/ 86400000;
    final _day = '${_now.year}-${_now.month.toString().padLeft(2, '0')}-${_now.day.toString().padLeft(2, '0')}';
    await sp.setString('learnarabic_progress_v1', jsonEncode({
      'themeCode': 'system',
      'localeCode': shotLang,
      'onboarded': true,
      'disclaimerAccepted': true,
      'firstPaywallShown': true,
      'resultPaywallShown': true,
      'welcomeShown': true,
      'testWindow': '',
      'showPron': true,
      'streakDays': 16,
      'lastActiveDay': _day,
      'doneIds': ['l01', 'l02', 'l03', 'l04', 'l05', 'l06', 'l07', 'l08', 'l09', 'l10',
                  'l11', 'l12', 'l13', 'l14', 'l15', 'l16', 'l17', 'l18', 'l19', 'l20',
                  'l21', 'l22'],
      'quizBest': {'l01': 10, 'l02': 9, 'l03': 8, 'l04': 10, 'l05': 7, 'l06': 9, 'l07': 10,
                   'l08': 8, 'l09': 10, 'l10': 9, 'l11': 8, 'l12': 10},
      'savedIds': ['l03', 'l07', 'l15', 'l21'],
    }));
    await sp.setInt('answers_total_v1', 486);
    await sp.setInt('answers_correct_v1', 419);
    await sp.setString('leitner_v1', jsonEncode({
      'l02:3': [1, _todayN - 2],
      'l05:1': [2, _todayN - 1],
      'l06:4': [1, _todayN - 2],
      'l09:2': [3, _todayN - 3],
      'l11:0': [1, _todayN - 4],
      'l12:5': [2, _todayN - 5],
      'l08:1': [1, _todayN - 6],
    }));
    await Future.any([app.main(), Future<void>.delayed(const Duration(seconds: 45))]);
    await pumpFor(t, 7000);

    for (var k = 0; k < 3; k++) {
      final c = closeIcon(t);
      if (c == null) break;
      debugPrint('STEP close');
      await t.tapAt(c);
      await pumpFor(t, 2000);
    }

    var steps = 0;
    while (steps < 12 && navBar(t).length < 2) {
      final p = goButton(t);
      if (p == null) break;
      debugPrint('STEP go $steps');
      await t.tapAt(p);
      await pumpFor(t, 2500);
      steps++;
    }
    await shotScreen('main');
    final tabs = navBar(t);
    // The tab loop is only meaningful on the home screen. If onboarding never
    // finished, fail here instead of photographing the same screen four times.
    if (tabs.length < 2) {
      throw StateError('home screen not reached: ${tabs.length} tabs after onboarding');
    }
    debugPrint('STEP tabs ${tabs.length} lang=$shotLang');
    final home = tabs.first;
    var tabNo = 0;
    for (final p in tabs) {
      if (n >= 9) break;
      // Back to the home tab before every tab shot: a tap that lands in a nested
      // flow would otherwise leave the next tab shot photographing that flow.
      await t.tapAt(home);
      await pumpFor(t, 1500);
      await t.tapAt(p);
      await pumpFor(t, 2500);
      if (await shotScreen('tab${tabNo + 1}')) tabNo++;
    }
    await t.tapAt(home);
    await pumpFor(t, 2000);
    final sc = find.byType(Scrollable);
    if (sc.evaluate().isNotEmpty && n < 9) {
      await t.drag(sc.first, const Offset(0, -420));
      await pumpFor(t, 1500);
      await shotScreen('scroll');
    }
    if (n < 9) {
      final cta = ctaButton(t);
      if (cta != null) {
        debugPrint('STEP cta');
        await t.tapAt(cta);
        await pumpFor(t, 3000);
        await shotScreen('cta');
      }
    }
    if (n < 9) {
      final row = midRow(t);
      if (row != null) {
        debugPrint('STEP row');
        await t.tapAt(row);
        await pumpFor(t, 2500);
        await shotScreen('detail');
      }
    }
  });
}
