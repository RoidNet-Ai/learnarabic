import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
// The app builds its widgets from package:material_ui, a vendored copy of the
// material library with its own ListTile and NavigationDestination classes. A
// walker importing flutter/material.dart gets types that never match, so every
// byType lookup here found nothing and fell back to pixel guesses: that is how
// the Arabic pass photographed the review card as its lesson frame.
import 'package:material_ui/material_ui.dart';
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

// The shell's own tab bar, found by widget type: a card chevron sitting in the
// same bottom strip is never mistaken for a tab.
List<Offset> navTargets(WidgetTester t) {
  final res = <Offset>[];
  for (final bar in find.byType(NavigationBar).evaluate()) {
    for (final e in find.descendant(of: find.byElementPredicate((x) => x == bar), matching: find.byType(NavigationDestination)).evaluate()) {
      try { res.add(t.getCenter(find.byElementPredicate((x) => x == e))); } catch (_) {}
    }
  }
  // No geometry fallback and no re-sorting: the element order is the app's own
  // destination order, which is logical order and is already correct in Arabic.
  // A bar that cannot be read here returns empty, and requireNavTargets() is
  // what fails loudly at the point of use.
  return res;
}

// The tab bar, or a loud stop. A finder that cannot resolve is a broken harness,
// not a screen without tabs, and it must never fall back to geometry: the pixel
// fallback is what let the leftmost target be read as home in Arabic, in every
// repo, for weeks.
List<Offset> requireNavTargets(WidgetTester t, String where) {
  final found = navTargets(t);
  if (found.length >= 2) return found;
  final texts = find
      .byType(Text)
      .evaluate()
      .map((e) => ((e.widget as Text).data ?? '').trim())
      .where((s) => s.isNotEmpty)
      .take(10)
      .join(' | ');
  throw StateError('$where: the tab bar did not resolve - ${found.length} targets '
      'from ${find.byType(NavigationBar).evaluate().length} NavigationBar widgets; '
      'texts on screen: $texts');
}


// What the screen actually says, so a failed step explains itself in the log
// instead of needing another run to guess at.
List<String> visibleTexts(WidgetTester t, {int max = 14}) {
  final out = <String>[];
  for (final e in find.byType(Text).evaluate()) {
    final w = e.widget as Text;
    final s = (w.data ?? w.textSpan?.toPlainText() ?? '').trim();
    if (s.isEmpty) continue;
    if (out.contains(s)) continue;
    out.add(s);
    if (out.length >= max) break;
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

/// A tap target for a button carrying [labels], matched on text the user can
/// actually touch: a label sitting in an offstage tab, or on a screen behind the
/// one on top, must never be answered instead of the visible button.
Offset? labelTap(WidgetTester t, List<String> labels) {
  final size = t.view.physicalSize / t.view.devicePixelRatio;
  for (final e in find.byType(Text).hitTestable().evaluate()) {
    final w = e.widget as Text;
    final s = (w.data ?? w.textSpan?.toPlainText() ?? '').trim().toLowerCase();
    if (s.isEmpty || !labels.any((k) => s.contains(k))) continue;
    try {
      final c = t.getCenter(find.byElementPredicate((x) => x == e));
      if (c.dy < size.height * 0.08 || c.dy > size.height * 0.94) continue;
      return c;
    } catch (_) {}
  }
  return null;
}

/// Every tap target for a button carrying [labels], in tree order. labelTap answers
/// the first Text that matches, which can be a heading sitting above the button, so
/// a step that must land on the control tries the candidates in turn instead of
/// assuming the first one is the control. The lesson quiz is a FilledButton.icon
/// (lib/features/lesson/lesson_page.dart:231) and its tap changes the page's own
/// body, so a tap that misses it changes nothing at all.
List<Offset> labelTaps(WidgetTester t, List<String> labels) {
  final size = t.view.physicalSize / t.view.devicePixelRatio;
  final out = <Offset>[];
  for (final e in find.byType(Text).hitTestable().evaluate()) {
    final w = e.widget as Text;
    final s = (w.data ?? w.textSpan?.toPlainText() ?? '').trim().toLowerCase();
    if (s.isEmpty || !labels.any((k) => s.contains(k))) continue;
    try {
      final c = t.getCenter(find.byElementPredicate((x) => x == e));
      if (c.dy < size.height * 0.08 || c.dy > size.height * 0.94) continue;
      if (!out.any((o) => (o - c).distance < 8)) out.add(c);
    } catch (_) {}
  }
  return out;
}

/// The quiz counter the lesson page shows once its quiz has started, as
/// counterText builds it (lib/core/l10n/strings.dart:463): `<n> / <total>` between
/// two isolate marks. This app does not push a route for the quiz, it swaps the
/// lesson page's own body (lesson_page.dart:26 `_qi`, :140 `_quiz`), so the stack
/// stays at depth two with the same page on top. Run 48728962156 read that as no
/// arrival on both devices and the quiz went unphotographed. The counter is the
/// app's own text for the screen, and it is narrow on purpose: a marker that
/// matches anything would be the canPop mistake again in a new place.
bool isQuizCounter(String s) {
  final re = RegExp(r'^[\u2066\u2068]?\s*\d+\s*/\s*\d+\s*[\u2069\u2067]?$');
  return re.hasMatch(s.trim());
}

String? quizMarker(WidgetTester t) {
  for (final e in find.byType(Text).hitTestable().evaluate()) {
    final w = e.widget as Text;
    final s = (w.data ?? w.textSpan?.toPlainText() ?? '').trim();
    if (isQuizCounter(s)) return s;
  }
  return null;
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

// A lesson row: a ListTile whose leading is the round lesson badge. Position and
// text both lie here - in Arabic the first row in the band is the review card,
// and the tab order is mirrored - so the walk picks the row by what it is.
// A lesson row, identified by its badge: a circular avatar holding either the
// lesson number or a tick for a finished lesson. The review card at the top of
// the home screen is a ListTile with a circular avatar as well, and matching on
// "any avatar" opened the review instead of a lesson, which is why the Arabic
// pass photographed the mistakes list as its detail frame.
Offset? lessonTile(WidgetTester t) {
  final tiles = find.byType(ListTile).evaluate().toList();
  final avatars = <Offset>[];
  Offset? badged;
  for (final e in tiles) {
    final w = e.widget as ListTile;
    final lead = w.leading;
    if (lead is! CircleAvatar) continue;
    final child = lead.child;
    final badge = child is Text ||
        (child is Icon &&
            (child.icon == Icons.check_rounded || child.icon == Icons.check));
    Offset? c;
    try {
      c = t.getCenter(find.byElementPredicate((x) => x == e));
    } catch (_) {}
    if (c == null) continue;
    avatars.add(c);
    if (badge && badged == null) badged = c;
  }
  debugPrint('DBG lesson rows: ${tiles.length} tiles, ${avatars.length} with an avatar, '
      'badged=${badged != null}');
  if (badged != null) return badged;
  // No badge anywhere: the list is showing a screen whose rows are not lesson
  // rows, or this build draws the badge another way. Take the second avatar tile
  // rather than the first, because the review card at the top of the home screen
  // is a tile with a circular avatar too, and opening it is what made the detail
  // frame a photograph of the mistakes list.
  if (avatars.length >= 2) {
    debugPrint('DBG lesson rows: no badge; taking the second avatar tile');
    return avatars[1];
  }
  return null;
}

// The lessons tab, by its icon: the tab bar is mirrored in Arabic, so the
// leftmost tab is settings and "the first tab" is not home.
Offset? homeTab(WidgetTester t) {
  for (final e in find.byType(NavigationDestination).evaluate()) {
    final d = e.widget as NavigationDestination;
    final icon = d.icon;
    final home = icon is Icon &&
        (icon.icon == Icons.auto_stories_outlined ||
            icon.icon == Icons.auto_stories);
    if (!home) continue;
    try {
      return t.getCenter(find.byElementPredicate((x) => x == e));
    } catch (_) {}
  }
  // Fallback: the label, in the three languages the app ships.
  for (final e in find.byType(NavigationDestination).evaluate()) {
    final d = e.widget as NavigationDestination;
    final label = d.label.trim().toLowerCase();
    if (!(label == 'lessons' || label == '\u0627\u0644\u062f\u0631\u0648\u0633' || label == 'dersler')) continue;
    try {
      return t.getCenter(find.byElementPredicate((x) => x == e));
    } catch (_) {}
  }
  return null;
}

// The lessons tab, or a loud stop. Falling back to the leftmost target walked
// from settings in Arabic: it shot settings as tab1, then dropped the real
// lessons tab as a duplicate of the home frame, and the guard refused the
// four-frame set. A walk that cannot find its home tab has to say so in the log
// with the labels it did see, not carry on from whatever sits on the left.
Offset requireHomeTab(WidgetTester t, List<Offset> tabs) {
  final home = homeTab(t);
  if (home != null) return home;
  final labels = find
      .byType(NavigationDestination)
      .evaluate()
      .map((e) => (e.widget as NavigationDestination).label)
      .join(',');
  throw StateError('could not identify the lessons tab by its icon or its '
      'label; labels=[$labels] targets=${tabs.map((o) => o.dx.toStringAsFixed(0)).join(",")}');
}

// True once the app is in the foreground. A system sheet (share, sign-in,
// permission) takes the app out of the resumed state and would otherwise be
// photographed as a screen of this app. [dismiss] is given two rounds to close
// it, so a sheet costs a retake rather than the whole pass.
Future<bool> awaitForeground({
  required AppLifecycleState? Function() state,
  required Future<void> Function(int ms) pump,
  Future<void> Function()? dismiss,
  int tries = 3,
  int dismissRounds = 2,
}) async {
  bool up() {
    final s = state();
    return s == null || s == AppLifecycleState.resumed;
  }

  for (var i = 0; i < tries; i++) {
    if (up()) return true;
    await pump(400);
  }
  if (dismiss == null) return false;
  for (var round = 0; round < dismissRounds; round++) {
    await dismiss();
    for (var i = 0; i < tries; i++) {
      if (up()) return true;
      await pump(400);
    }
  }
  return false;
}

// The guard the shot calls: dismiss a sheet and let the frame be retaken, and
// fail only if it is still on top after that. A red capture costs a whole pass
// and says nothing a retake inside the same pass would not fix.
Future<void> requireForeground(WidgetTester t, String label) async {
  final size = t.view.physicalSize / t.view.devicePixelRatio;
  final ok = await awaitForeground(
    state: () => WidgetsBinding.instance.lifecycleState,
    pump: (ms) => pumpFor(t, ms),
    dismiss: () async {
      // The sheet covers the app, so a tap above it lands on the dimmed backdrop
      // and closes it rather than reaching a control underneath.
      debugPrint('SHEET $label: a system sheet is on top; tapping outside it');
      await t.tapAt(Offset(size.width / 2, size.height * 0.05));
      await pumpFor(t, 1500);
    },
  );
  if (!ok) {
    throw StateError('$label: a system sheet is still on top after dismissing it, '
        'so this frame would not be a screen of this app');
  }
}

// The first row of the list itself, by position in the content band rather than
// by text: a right-to-left locale reverses the tab order, so "the first tab" is
// not the lessons tab in Arabic and the walk used to end on settings.
Offset? firstListRow(WidgetTester t) {
  final size = t.view.physicalSize / t.view.devicePixelRatio;
  Offset? best;
  for (final e in find.byType(Text).evaluate()) {
    final w = e.widget as Text;
    final s = (w.data ?? w.textSpan?.toPlainText() ?? '').trim();
    if (s.length < 4) continue;
    try {
      final c = t.getCenter(find.byElementPredicate((x) => x == e));
      if (c.dy < size.height * 0.38 || c.dy > size.height * 0.82) continue;
      if (best == null || c.dy < best.dy) best = c;
    } catch (_) {}
  }
  return best;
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

/// The app's own label for its primary call to action, copied from
/// lib/core/l10n/strings.dart (key homeContinue) for each language it ships.
/// Matched before the keyword list above, because the lesson rows carry a
/// "Quiz: 10/3" status line and a bare keyword match on "quiz" tapped that
/// instead: it opened a lesson already photographed as detail, so the set came
/// out one surface short and the walker said nothing.
const _ctaPrimary = <String, List<String>>{
  'en': ['continue learning'],
  'tr': ['\u00f6\u011frenmeye devam et'],
  'ar': ['\u062a\u0627\u0628\u0639 \u0627\u0644\u062a\u0639\u0644\u0651\u0645'],
};

/// The topmost tap target carrying [primary] if there is one, otherwise the
/// topmost one carrying a keyword from [_cta]. Only text the user can actually
/// touch is considered: a label sitting behind the screen on top must never be
/// answered instead of the visible button.
Offset? ctaButton(WidgetTester t, {List<String> primary = const []}) {
  final size = t.view.physicalSize / t.view.devicePixelRatio;
  for (final labels in [primary, _cta]) {
    if (labels.isEmpty) continue;
    Offset? best;
    for (final e in find.byType(Text).hitTestable().evaluate()) {
      final w = e.widget as Text;
      final s = (w.data ?? '').trim().toLowerCase();
      if (s.isEmpty) continue;
      if (!labels.any((k) => s.contains(k))) continue;
      try {
        final c = t.getCenter(find.byElementPredicate((x) => x == e));
        if (c.dy < size.height * 0.15 || c.dy > size.height * 0.9) continue;
        if (best == null || c.dy < best.dy) best = c;
      } catch (_) {}
    }
    if (best != null) return best;
  }
  return null;
}

/// Back to the top of the current screen. The scroll step leaves the walk
/// part-way down, and the home card's call to action lives above the fold.
Future<void> scrollToTop(WidgetTester t) async {
  final sc = find.byType(Scrollable);
  if (sc.evaluate().isEmpty) return;
  try {
    final st = t.state<ScrollableState>(sc.first);
    if (st.position.pixels == 0) return;
    st.position.jumpTo(0);
    await pumpFor(t, 800);
  } catch (_) {}
}

// Where the navigation stack stands: how many routes are stacked, and which one is
// on top. Both, because neither alone is arrival. Depth alone misses a replace, which
// keeps the depth and swaps the screen. canPop alone is wrong at depth two: standing
// on the lesson page, every push is canPop-true before and after the tap, so a
// correct tap read as no navigation and the quiz screen became unphotographable.
// That is what cost capture run 48723059914.
class StackTop {
  const StackTop(this.depth, this.top);
  final int depth;
  final String top;
  @override
  String toString() => 'depth $depth, top $top';
}

// The route an element sits in, read without asking for it.
//
// ModalRoute.of(context) registers an inherited-widget dependency from the element it is
// called on, and this walker used to call it on every element in the tree - so it left a
// dependency behind from elements it only meant to read. That is not free: a route pushed
// in a widget test then trips the framework's own invariant (InheritedElement.notifyClients,
// framework.dart:6441, "check that it really is our descendant"). It is how this was found:
// the arrival test could not push a route at all, and the assertion named inherited widgets
// in MaterialApp rather than anything to do with arrival.
//
// So the route is taken off the _ModalScopeStatus ancestor's own widget field by walking
// the parent chain, which reads the tree without depending on it. _ModalScopeStatus is
// private to the framework, hence the runtimeType test and the dynamic read; both are
// inside the walker, which only ever runs under the test binding.
Route<dynamic>? _routeOf(Element e) {
  Route<dynamic>? route;
  e.visitAncestorElements((ancestor) {
    if (ancestor.widget.runtimeType.toString() != '_ModalScopeStatus') return true;
    try {
      route = (ancestor.widget as dynamic).route as Route<dynamic>;
    } catch (_) {
      route = null;
    }
    return false;
  });
  return route;
}

// The navigator's stack, or null when it cannot be read at all. The pages API comes
// first, because where a navigator has pages they are the stack and nothing else needs
// asking. When pages is empty the stack is read from the routes themselves. A route is
// on the stack while it is active, and the one on top is the current one, so counting
// the active routes is the depth and naming the current route is the top.
//
// Copied from the walkers the iOS agent landed in eight repos rather than written again
// here: a Navigator 1.0 app has no pages, this walker used to return null for it, null
// reads as unmeasured, and two screens went unphotographed and were blamed on the app.
/// Which screen the frame just taken is on: the current route, and the first
/// real title drawn near the top of it.
String screenMarker(WidgetTester t) {
  final top = stackTop(t)?.top ?? '';
  final route = top.replaceFirst(RegExp(r'#[^#]*$'), '');
  final size = t.view.physicalSize / t.view.devicePixelRatio;
  final cutoff = size.height * 0.22;
  final looksNumeric = RegExp(r'^[0-9:.,/ %+-]+$');
  var title = '';
  var bestY = double.infinity;
  for (final e in find.byType(Text).evaluate().take(40)) {
    final w = e.widget as Text;
    final s = (w.data ?? w.textSpan?.toPlainText() ?? '').trim();
    if (s.length < 4 || looksNumeric.hasMatch(s)) continue;
    final ro = e.renderObject;
    if (ro is! RenderBox || !ro.hasSize) continue;
    final y = ro.localToGlobal(Offset.zero).dy;
    if (y > cutoff || y >= bestY) continue;
    bestY = y;
    title = s.length > 48 ? s.substring(0, 48) : s;
  }
  if (title.isEmpty) return route;
  return route.isEmpty ? title : '$route :: $title';
}

StackTop? stackTop(WidgetTester t) {
  final f = find.byType(Navigator);
  if (f.evaluate().isEmpty) return null;
  try {
    final pages = t.state<NavigatorState>(f.first).widget.pages;
    if (pages.isNotEmpty) {
      final last = pages.last;
      final name = last.name == null ? '' : ':${last.name}';
      final key = last.key == null ? '' : '#${last.key}';
      return StackTop(pages.length, '${last.runtimeType}$name$key');
    }
  } catch (_) {
    // A navigator that cannot be read here is not the end of it: the routes below
    // may still be visible.
  }
  try {
    final active = <Route<dynamic>>{};
    Route<dynamic>? current;
    for (final e in t.allElements) {
      final r = _routeOf(e);
      if (r == null || !r.isActive) continue;
      active.add(r);
      if (r.isCurrent) current = r;
    }
    if (active.isEmpty || current == null) return null;
    final name = current.settings.name == null ? '' : ':${current.settings.name}';
    return StackTop(active.length, '${current.runtimeType}$name');
  } catch (_) {
    return null;
  }
}

// Which arrival fact fired, or null when neither did. Pure, so the test suite can
// hold the cases: a push at depth one, a push from depth two, a replace that keeps
// the depth, and a tap that changed nothing.
String? arrivalReason(StackTop? before, StackTop? after) {
  if (before == null || after == null) return null;
  if (after.depth > before.depth) return 'depth ${before.depth} -> ${after.depth}';
  if (after.top != before.top) return 'the top of the stack changed to ${after.top}';
  return null;
}

void _gap(String dirPath, String id, String why) {
  debugPrint('GAP $id: $why; no frame is named $id');
  File('$dirPath/manifest.txt')
      .writeAsStringSync('- $id#0 not-applicable:no-arrival\n', mode: FileMode.append);
}

// Whether the set already names this id. A step that lands on a screen the set
// already has owes no manifest row: the id is covered, and a gap row for it would
// say a screen is both photographed and absent.
bool _namedInManifest(String dirPath, String id) {
  final f = File('$dirPath/manifest.txt');
  if (!f.existsSync()) return false;
  for (final line in f.readAsLinesSync()) {
    final parts = line.split(' ');
    if (parts.length >= 2 && parts[1].split('#').first == id) return true;
  }
  return false;
}

void _already(String id, String where, String why) {
  debugPrint('NOTE $id: $where $why, so no new frame is named $id');
}

void main() {
  final b = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('store shots', (t) async {
    const dirPath = String.fromEnvironment('SHOT_DIR', defaultValue: '/tmp/shots/x');
    // The language comes from the app's own setting, not the simulator locale,
    // so an Arabic pass really renders the Arabic UI.
    const shotLang = String.fromEnvironment('SHOT_LANG', defaultValue: 'en');
    Directory(dirPath).createSync(recursive: true);
    // flutter_test checks that the test left ErrorWidget.builder alone, and the
    // app sets it in main(). Save it here and put it back when the test ends.
    final savedErrorBuilder = ErrorWidget.builder;
    addTearDown(() => ErrorWidget.builder = savedErrorBuilder);
    // A retried run writes into the same directory; start from an empty manifest
    // so no screen id is recorded twice.
    // Which device kind this set was drawn on. The verifier matches a set to a
    // table row by this line, and without it the whole set is unmeasurable: a
    // complete capture that nothing can compare, which is what happened on the
    // first dispatch. The workflow declares the kind because it booted the
    // simulator and cannot be wrong about it, and there is deliberately no
    // default here - a run that forgot to say which device writes no line at
    // all, and the verifier keeps refusing that set rather than filing it under
    // a guess.
    const shotKind = String.fromEnvironment('SHOT_KIND');
    File('$dirPath/manifest.txt')
        .writeAsStringSync(shotKind.isEmpty ? '' : '# kind: $shotKind\n');
    var n = 0;
    // Frames already captured in this pass, by their bytes. Two shots that
    // produce the same image are the same screen however the widget tree got
    // there, so the second is dropped instead of being written under a new id.
    final capturedBytes = <List<int>>[];
    var shotCalls = 0;
    bool sameAsEarlier(List<int> bytes) {
      for (final prev in capturedBytes) {
        if (prev.length != bytes.length) continue;
        var same = true;
        for (var i = 0; i < bytes.length; i++) {
          if (prev[i] != bytes[i]) { same = false; break; }
        }
        if (same) return true;
      }
      return false;
    }

    Future<bool> shot(String label) async {
      // A screenshot taken too early can return the previous surface, so an
      // image that repeats an earlier frame is retried before it is dropped.
      for (var attempt = 0; attempt < 3; attempt++) {
        await requireForeground(t, label);
        await b.convertFlutterSurfaceToImage();
        await t.pump();
        final bytes = await b.takeScreenshot('s${shotCalls++}');
        // A sheet can come up between the check and the shot, so the frame just
        // taken is thrown away and retaken rather than written.
        await requireForeground(t, label);
        if (sameAsEarlier(bytes)) {
          debugPrint('SKIP $label: identical to an earlier frame (try ${attempt + 1})');
          await pumpFor(t, 800);
          continue;
        }
        capturedBytes.add(bytes);
        final p = '$dirPath/${(++n).toString().padLeft(2, '0')}.png';
        File(p).writeAsBytesSync(bytes);
        // The guard reads this: which screen each file is. The marker is the
        // screen the walker is standing on, read from the tree at the moment the
        // frame was taken - two ids on one screen cannot be told from two
        // screens by their filenames alone.
        final mk = screenMarker(t);
        File('$dirPath/manifest.txt').writeAsStringSync(
            '$p $label#$n${mk.isEmpty ? '' : ' marker=$mk'}\n',
            mode: FileMode.append);
        debugPrint('SHOT $n $label');
        return true;
      }
      return false;
    }

    // Screens already photographed. A screen captured under one id is never
    // photographed again under another, so a tap that lands in a nested flow
    // cannot fill the set with the same screen under different names.
    // The screen's text signature is a hint, not the decision: a screen whose
    // texts repeat is still photographed, and the image comparison above drops
    // it only when the pixels really are the same. Deciding on the text alone
    // skipped real screens and missed repeats at the same time.
    final seen = <String>{};
    Future<bool> shotScreen(String label) async {
      if (!seen.add(pageSig(t))) {
        debugPrint('NOTE $label: same text signature as an earlier screen');
      }
      return shot(label);
    }

    // WHAT A STEP ASSERTS, and the rule a new step starts from.
    //
    // A step asserts the observable the user would notice. Navigation is one such
    // observable, not the default one: this app changes state without navigating, and
    // the quiz is the case that cost two captures. Tapping the lesson quiz sets _qi
    // and the lesson page swaps its own body (lib/features/lesson/lesson_page.dart:26,
    // :140, :231), so the stack stays at depth two with the same page on top. A step
    // written as "did a route appear" cannot see that screen, and no amount of work on
    // the route predicate can make it visible. The right instrument is the thing on
    // screen: here the counter, counterText (lib/core/l10n/strings.dart:463).
    //
    // So a step names its observable before it taps, and the log names the one that
    // fired. Three kinds are available:
    //   - the stack top changed          arrivalReason(before, after), the route case
    //   - a named screen marker appeared quizMarker() and isQuizCounter(), the in-place
    //                                    case, required to be absent before the tap
    //   - the frame is new               shotScreen(), always required in addition
    // A step that can show none of them is a gap or a throw, never a quiet nothing.
    // When a new step is added, ask first what a user would see change, then whether
    // this app produces that change through a route or in place.
    Future<bool> shotArrived(String id,
        {required StackTop? before, required String where}) async {
      final after = stackTop(t);
      final why = arrivalReason(before, after);
      if (why == null) {
        if (before == null || after == null) {
          _gap(dirPath, id,
              '$where: this navigator does not use the pages API, so arrival is '
              'unmeasured here and no frame is judged either way');
        } else if (_namedInManifest(dirPath, id)) {
          // The tap changed nothing, but the set already has this screen: a step that
          // lands back on a screen photographed earlier owes no gap row. Run
          // 48728962156 failed its verify with "detail is both photographed and marked
          // not applicable", because this branch never asked the manifest and the
          // mid-list row step wrote a gap for the frame it had already taken.
          _already(id, where, 'did not change the top of the stack ($after)');
        } else {
          _gap(dirPath, id,
              '$where did not change the top of the stack ($after)');
        }
        return false;
      }
      if (await shotScreen(id)) {
        debugPrint('ARRIVED $id: $why');
        return true;
      }
      if (_namedInManifest(dirPath, id)) {
        _already(id, where, 'landed on a screen the set already has');
        return false;
      }
      _gap(dirPath, id,
          '$where arrived ($why) but its frame repeats one already taken');
      return false;
    }
    final sp = await SharedPreferences.getInstance();
    // Fixture: a plausible used device, for screenshots only. Never runs in a real install.
    final now = DateTime.now();
    final todayN = DateTime.utc(now.year, now.month, now.day).millisecondsSinceEpoch ~/ 86400000;
    final day = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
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
      'lastActiveDay': day,
      'doneIds': ['l01', 'l02', 'l03', 'l04', 'l05', 'l06', 'l07', 'l08', 'l09', 'l10',
                  'l11', 'l12', 'l13', 'l14', 'l15', 'l16', 'l17', 'l18', 'l19', 'l20',
                  'l21', 'l22'],
      // Every lesson quiz has 3 questions, so a stored best is 0..3. These used
      // to be 7..10, which no install can record: the listing showed "Quiz: 10/3".
      'quizBest': {'l01': 3, 'l02': 2, 'l03': 3, 'l04': 3, 'l05': 2, 'l06': 3, 'l07': 3,
                   'l08': 2, 'l09': 3, 'l10': 3, 'l11': 2, 'l12': 3},
      'savedIds': ['l03', 'l07', 'l15', 'l21'],
    }));
    await sp.setInt('answers_total_v1', 486);
    await sp.setInt('answers_correct_v1', 419);
    await sp.setString('leitner_v1', jsonEncode({
      'l02:3': [1, todayN - 2],
      'l05:1': [2, todayN - 1],
      'l06:4': [1, todayN - 2],
      'l09:2': [3, todayN - 3],
      'l11:0': [1, todayN - 4],
      'l12:5': [2, todayN - 5],
      'l08:1': [1, todayN - 6],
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
    while (steps < 12 && navTargets(t).length < 2) {
      final p = goButton(t);
      if (p == null) break;
      debugPrint('STEP go $steps');
      await t.tapAt(p);
      await pumpFor(t, 2500);
      steps++;
    }
    await shotScreen('main');
    // The lesson detail comes from the list itself: tap the first lesson row.
    // Waiting for the tab walk to reach it failed in Arabic, where the tabs are
    // laid out right to left and the walk ended on settings instead.
    if (n < 9) {
      final row = lessonTile(t) ?? firstListRow(t) ?? goButton(t);
      if (row == null) {
        throw StateError('the shell offered no lesson row, no list row and no go '
            'button, so this device photographed no detail screen and the set is '
            'short one surface; texts=${visibleTexts(t).join(" | ")}');
      }
      {
        debugPrint('STEP lesson-row');
        final before = stackTop(t);
        await t.tapAt(row);
        await pumpFor(t, 2500);
        // A pushed route is the only proof the tap opened a screen. An identical
        // frame was the old test here and it only caught a tap that changed nothing
        // at all; a tap that scrolled changes the picture and was named detail.
        final why = arrivalReason(before, stackTop(t));
        if (why != null && await shotScreen('detail')) {
          debugPrint('ARRIVED detail: $why');
        } else {
          if (why != null) {
            _already('detail', 'the lesson row', 'landed on a screen the set already has');
          }
          // One level deeper, in case the row opens a section rather than a lesson.
          final g = goButton(t);
          final before2 = stackTop(t);
          if (g != null) {
            debugPrint('STEP lesson-open');
            await t.tapAt(g);
            await pumpFor(t, 2500);
            await shotArrived('detail',
                before: before2, where: 'the button behind the lesson row');
          } else {
            _gap(dirPath, 'detail',
                'the row did not change the top of the stack ($before) and no button follows');
          }
        }
        // The lesson page's own quiz button opens a screen the tab walk cannot
        // reach, and the store set needs the variety. Shot here, while the
        // lesson is open, before backing out.
        //
        // The quiz is not a route in this app: the button sets _qi and the page
        // swaps its own body, so nothing about the navigator changes. Arrival is
        // therefore judged by the quiz's own counter, and the log says so. The
        // candidates are tried in turn because the first Text carrying the label
        // can be a heading above the button, and a tap that misses changes nothing.
        const quizLabels = [
          'lesson quiz',
          'ders testi',
          '\u0627\u062e\u062a\u0628\u0627\u0631 \u0627\u0644\u062f\u0631\u0633',
        ];
        Future<bool> shootQuiz(String where) async {
          final m = quizMarker(t);
          if (m == null) return false;
          if (await shotScreen('quiz')) {
            debugPrint('ARRIVED quiz: the lesson page swapped its body to the quiz '
                '($where); the stack top did not change and the counter "$m" is on '
                'screen');
            return true;
          }
          _gap(dirPath, 'quiz',
              '$where reached the quiz but its frame repeats one already taken');
          return true;
        }

        var quizDone = false;
        var cands = labelTaps(t, quizLabels);
        if (cands.isEmpty) {
          // The button can sit below the fold on a phone. Scroll once and look
          // again before recording that this screen has no quiz button.
          final sc = find.byType(Scrollable);
          if (sc.evaluate().isNotEmpty) {
            await t.drag(sc.first, const Offset(0, -420));
            await pumpFor(t, 1200);
            cands = labelTaps(t, quizLabels);
          }
        }
        if (cands.isNotEmpty) {
          debugPrint('STEP quiz');
          for (final c in cands) {
            await t.tapAt(c);
            await pumpFor(t, 2500);
            if (await shootQuiz('the lesson-quiz button')) {
              quizDone = true;
              break;
            }
          }
          if (!quizDone) {
            _gap(
                dirPath,
                'quiz',
                'the lesson-quiz button was tapped at ${cands.length} candidate '
                'position(s) and the quiz counter never appeared; the stack top '
                'stayed ${stackTop(t)} and the texts on screen were '
                '${visibleTexts(t).join(" | ")}');
          }
        } else {
          // The lesson page always carries the button (lesson_page.dart:231), so no
          // label on it at all is a walker or an app regression, not a device fact.
          throw StateError('the lesson screen carries no lesson-quiz button, before '
              'or after scrolling, so this device photographed no quiz screen; '
              'texts=${visibleTexts(t).join(" | ")}');
        }
        await t.binding.handlePopRoute();
        await pumpFor(t, 1500);
      }
    }
    final tabs = requireNavTargets(t, 'tabs');
    // The tab loop is only meaningful on the home screen. If onboarding never
    // finished, fail here instead of photographing the same screen four times.
    if (tabs.length < 2) {
      throw StateError('home screen not reached: ${tabs.length} tabs after onboarding');
    }
    debugPrint('STEP tabs ${tabs.length} lang=$shotLang');
    // The lessons tab, not the leftmost one: in Arabic the bar is mirrored.
    final home = requireHomeTab(t, tabs);
    debugPrint('DBG tabs: '
        '${tabs.map((o) => o.dx.toStringAsFixed(0)).join(",")} '
        'home=${home.dx.toStringAsFixed(0)} '
        'labels=${find.byType(NavigationDestination).evaluate().map((e) => (e.widget as NavigationDestination).label).join(",")}');
    var tabNo = 0;
    for (var i = 0; i < tabs.length; i++) {
      if (n >= 9) break;
      // Positions are re-read for every tab: switching tabs can move the bar
      // (a badge, a label that only draws when selected), and a stale offset
      // then taps the tab we are already on, which is what made tab2 come back
      // identical to tab1 in the Arabic pass.
      final live = navTargets(t);
      if (live.length != tabs.length) {
        debugPrint('NOTE tabs: the bar changed shape mid-walk '
            '(${tabs.length} then ${live.length})');
      }
      final p = i < live.length ? live[i] : tabs[i];
      debugPrint('DBG tab $i: tap ${p.dx.toStringAsFixed(0)} '
          'home=${((p - home).distance < 12)}');
      // The bar's own home target is the screen already shot as `main`; tapping
      // it again can only produce a duplicate, and in Arabic it was the third
      // tab that came back identical and then failed verification for a
      // `tab3-deep` frame the walk never had.
      if ((p - home).distance < 12) {
        debugPrint('SKIP tab: that target is the home tab, already shot as main');
        continue;
      }
      // Back to the home tab before every tab shot: a tap that lands in a nested
      // flow would otherwise leave the next tab shot photographing that flow.
      await t.tapAt(home);
      await pumpFor(t, 1500);
      await t.tapAt(p);
      await pumpFor(t, 2500);
      if (navTargets(t).length < 2) {
        // That tab opens a screen of its own rather than switching tabs, and it
        // is a screen the store set wants. Shoot it, then come back.
        debugPrint('STEP tab${tabNo + 1}: the tab opens a screen of its own');
        if (await shotScreen('tab${tabNo + 1}')) tabNo++;
        await t.binding.handlePopRoute();
        await pumpFor(t, 1500);
        continue;
      }
      if (await shotScreen('tab${tabNo + 1}')) {
        tabNo++;
      } else {
        // A frame identical to an earlier one means this tab shows a screen we
        // already have. Go one level deeper through its own call to action
        // rather than accepting a short set.
        final g = goButton(t);
        if (g == null) {
          // tabN-deep is not a contract id: a tab that offers nothing to open is
          // a complete tab. Recorded rather than silent, so a short set can be
          // read from the log instead of inferred from a missing frame.
          debugPrint('NA tab${tabNo + 1}-deep: this tab opens nothing; '
              'texts=${visibleTexts(t).join(" | ")}');
        } else {
          debugPrint('STEP tab${tabNo + 1}-deep');
          final beforeDeep = stackTop(t);
          await t.tapAt(g);
          await pumpFor(t, 2500);
          final whyDeep = arrivalReason(beforeDeep, stackTop(t));
          if (whyDeep != null && await shotScreen('tab${tabNo + 1}-deep')) {
            debugPrint('ARRIVED tab${tabNo + 1}-deep: $whyDeep');
          } else {
            // Not a contract id, so no manifest row: a tab that opens nothing
            // deeper is a complete tab. Stated anyway, so a short set reads from
            // the log instead of being inferred from a missing frame.
            debugPrint('NA tab${tabNo + 1}-deep: its own button pushed no new screen '
                '($beforeDeep); texts=${visibleTexts(t).join(" | ")}');
          }
          await t.binding.handlePopRoute();
          await pumpFor(t, 1500);
        }
      }
    }
    await t.tapAt(home);
    await pumpFor(t, 2000);
    final sc = find.byType(Scrollable);
    var extent = 0.0;
    var before = 0.0;
    if (sc.evaluate().isNotEmpty) {
      try {
        final st = t.state<ScrollableState>(sc.first);
        extent = st.position.maxScrollExtent;
        before = st.position.pixels;
      } catch (_) {
        extent = -1;
      }
    }
    debugPrint('SCROLL extent=$extent before=$before');
    if (extent == 0) {
      // The content genuinely fits on this device. That is the only honest
      // reason to have no scroll screen, and it is recorded rather than left
      // to look like a walker that stopped walking.
      debugPrint('NA scroll: no scroll extent on this device');
      File('$dirPath/manifest.txt')
          .writeAsStringSync('- scroll#0 not-applicable:no-scroll-extent\n', mode: FileMode.append);
    } else if (extent < 0) {
      throw StateError('the capture could not read the scroll position on this device, so it '
          'cannot say whether this screen scrolls');
    } else if (n < 9) {
      await t.drag(sc.first, const Offset(0, -420));
      await pumpFor(t, 1500);
      var after = before;
      try {
        after = t.state<ScrollableState>(find.byType(Scrollable).first).position.pixels;
      } catch (_) {}
      debugPrint('SCROLL extent=$extent before=$before after=$after');
      if (after == before) {
        throw StateError('the scroll drag did not move the scrollable: extent=$extent '
            'before=$before after=$after; the walker never scrolled, so this is a walker '
            'defect and not a screen this device cannot produce');
      }
      if (!await shotScreen('scroll')) {
        throw StateError('the scrollable moved from $before to $after but the frame is '
            'identical to one already taken; a pinned header or a stuck scrollable');
      }
    }
    if (n < 9) {
      await scrollToTop(t);
      final cta = ctaButton(t, primary: _ctaPrimary[shotLang] ?? const []);
      if (cta != null) {
        debugPrint('STEP cta');
        final before = stackTop(t);
        await t.tapAt(cta);
        await pumpFor(t, 3000);
        await shotArrived('cta',
            before: before, where: 'the call-to-action tap');
      }
    }
    if (n < 9) {
      final row = midRow(t);
      if (row == null) {
        debugPrint('NA row: the shell shows no mid-list row to open; detail was '
            'already photographed above');
      } else {
        debugPrint('STEP row');
        final before = stackTop(t);
        await t.tapAt(row);
        await pumpFor(t, 2500);
        await shotArrived('detail',
            before: before, where: 'the mid-list row');
      }
    }
    // Leave the app on its shell before the test ends. A walk that finishes on a
    // pushed route leaves teardown waiting for the app, and the capture is then
    // reported as failed even though every frame landed.
    for (var i = 0; i < 4 && navTargets(t).length < 2; i++) {
      await t.binding.handlePopRoute();
      await pumpFor(t, 800);
    }
    // Bounded settle, then fail loud: a capture that dies in a minute naming the
    // screen it was stuck on is worth more than one killed at the job timeout
    // with no marker at all.
    for (var i = 0; i < 10 && navTargets(t).length < 2; i++) {
      await pumpFor(t, 500);
    }
    if (navTargets(t).length < 2) {
      throw StateError('the walk never came back to the shell after its last '
          'screen, so teardown would hang; the app is on: ${pageSig(t)}');
    }
    debugPrint('TEST body end shots=$n');
    // End the process here. Every frame is on disk and the app is back on its
    // shell, but flutter_test still waits for the app to settle after the last
    // test, and on this app that wait never returns: two passes finished their
    // walk, printed this marker, and the job still died at its 45-minute limit.
    // Exiting with 0 after the last frame is the honest end of a capture run.
    // Before exiting, prove the frames are on disk: every file the manifest names
    // must exist and be non-empty, and there must be as many of them as frames the
    // walk took. A process that exits before its writes land would lose exactly
    // the frames we just paid for, so a short count fails the run instead.
    final rows = File('$dirPath/manifest.txt')
        .readAsLinesSync()
        .where((l) => l.trim().isNotEmpty && !l.startsWith('-'))
        .toList();
    final missing = rows
        .map((l) => l.split(' ').first)
        .where((p) => !File(p).existsSync() || File(p).lengthSync() == 0)
        .toList();
    if (missing.isNotEmpty || rows.length != n) {
      throw StateError('the capture took $n frames but ${rows.length} manifest rows '
          'name ${missing.length} missing or empty files: ${missing.join(", ")}');
    }
    debugPrint('FLUSH ok frames=$n');
    // No exit here. `exit(0)` inside the body ends the process before the test
    // reporter sees the test finish, and the runner then prints "No tests were
    // found. 0 tests passed" and fails the job even though every frame is on
    // disk. Run 48537418126 finished its body and reported one passing test six
    // seconds later, so the body is allowed to end on its own; the job's alarm
    // still bounds a walk that never returns.
  });
}
