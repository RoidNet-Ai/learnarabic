// The arrival predicate, held to the cases that matter.
//
// Capture run 48723059914 lost the quiz screen because the predicate was a canPop
// boolean: standing on the lesson page, every push is canPop-true before and after
// the tap, so a correct tap read as no navigation. The case below at depth two is
// that run; the depth-one case is the one that always worked, and the replace case
// is why depth alone is not enough either.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../.github/ci/shots_test.dart' as walker;

void main() {
  const shell = walker.StackTop(1, 'HomeShell');
  const lesson = walker.StackTop(2, 'LessonPage');
  const replaced = walker.StackTop(2, 'QuizPage');
  const quiz = walker.StackTop(3, 'QuizPage');

  void check(String name, String? actual, String? expected) {
    // Printed beside the verdict, so a reader sees what was asserted rather than
    // only that it passed.
    // ignore: avoid_print
    print('$name: actual=$actual expected=$expected');
    expect(actual, expected, reason: name);
  }

  test('a push at depth one arrives', () {
    check('depth 1 -> 2', walker.arrivalReason(shell, lesson), 'depth 1 -> 2');
  });

  test('a push from depth two arrives - the case that cost a capture run', () {
    check('depth 2 -> 3', walker.arrivalReason(lesson, quiz), 'depth 2 -> 3');
  });

  test('a replace keeps the depth and still arrives', () {
    check(
      'depth 2 replace',
      walker.arrivalReason(lesson, replaced),
      'the top of the stack changed to QuizPage',
    );
  });

  test('a tap that changed nothing does not arrive', () {
    check('no change', walker.arrivalReason(lesson, lesson), null);
  });

  test('a navigator with no pages is unmeasured, not a failed tap', () {
    // stackTop returns null when the navigator has no pages at all, which is the
    // shape a walker meets before its first push. It has to read as unmeasured -
    // the walker records a named gap - and never as arrival, or a tap that never
    // moved would pass its own check and the missing frame would go unreported.
    check('no pages', walker.arrivalReason(null, null), null);
  });

  // This case was parked for a while, and the reason it could not run turned out to be
  // in the walker rather than in the test: stackTop asked each element for its route with
  // ModalRoute.of, which registers an inherited-widget dependency from the element it is
  // called on. Sweeping the whole tree therefore left dependencies behind, and the next
  // push tripped the framework's own invariant - InheritedElement.notifyClients,
  // framework.dart:6441, "check that it really is our descendant" - while building the
  // inherited widgets above the Navigator. stackTop now reads the route off the
  // _ModalScopeStatus ancestor without depending on it, and the case runs again.
  testWidgets('a Navigator 1.0 push arrives, where the pages API is empty', (
    t,
  ) async {
    // The shape the predicate could not see: a plain Navigator, so widget.pages stays
    // empty however deep the stack goes. stackTop returned null, null reads as
    // unmeasured, and a tap that had worked was recorded as a gap - which is how a
    // capture lost two screens and blamed the app for them.
    //
    // The tree is a MaterialApp, which is what the app itself builds (lib/app.dart).
    // A hand-built Directionality wrapping a bare Navigator trips a framework
    // assertion on the second push - InheritedElement.notifyClients, framework.dart:6441,
    // "check that it really is our descendant" - so that harness was measuring a shape
    // the app never has. The assertions below are unchanged: the stack must be readable
    // before and after, and the push must read as arrival.
    Widget page(String label) => Center(child: Text(label));
    await t.pumpWidget(MaterialApp(home: page('home')));
    final nav = t.state<NavigatorState>(find.byType(Navigator).first);
    final before = walker.stackTop(t);
    nav.push(
      PageRouteBuilder<void>(
        settings: const RouteSettings(name: '/detail'),
        pageBuilder: (context, a1, a2) => page('detail'),
      ),
    );
    await t.pumpAndSettle();
    final after = walker.stackTop(t);
    // ignore: avoid_print
    print(
      'navigator 1.0 push: before=$before after=$after '
      'reason=${walker.arrivalReason(before, after)}',
    );
    expect(
      before,
      isNotNull,
      reason: 'the stack must be readable on a Navigator 1.0 app',
    );
    expect(after, isNotNull, reason: 'a pushed route must be readable too');
    expect(
      after!.depth,
      before!.depth + 1,
      reason: 'a push deepens the stack by one',
    );
    expect(
      walker.arrivalReason(before, after),
      isNotNull,
      reason: 'the push arrived',
    );
  });

  test('an unmeasured navigator does not arrive', () {
    check('no before', walker.arrivalReason(null, lesson), null);
    check('no after', walker.arrivalReason(lesson, null), null);
  });
}
