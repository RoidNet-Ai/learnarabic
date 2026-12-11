// The observables a step can assert, held to the cases that matter.
//
// The rule these cases serve: a step asserts the observable the user would notice, and
// navigation is one such observable rather than the default. The stack cases below are
// the route kind; the counter cases are the in-place kind, which is what the quiz
// actually is (the lesson page swaps its own body). A predicate that only knows about
// routes is the wrong instrument for a screen that never moves the stack.
//
// Capture run 48723059914 lost the quiz screen because the predicate was a canPop
// boolean: standing on the lesson page, every push is canPop-true before and after
// the tap, so a correct tap read as no navigation. The case below at depth two is
// that run; the depth-one case is the one that always worked, and the replace case
// is why depth alone is not enough either.
import 'package:flutter_test/flutter_test.dart';

import '../.github/ci/shots_test.dart' as walker;

void main() {
  const shell = walker.StackTop(1, 'HomeShell');
  const lesson = walker.StackTop(2, 'LessonPage');
  const replaced = walker.StackTop(2, 'QuizPage');
  const quiz = walker.StackTop(3, 'QuizPage');

  // Object?, not String?: the counter cases assert bools beside their verdicts too.
  void check(String name, Object? actual, Object? expected) {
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
    check('depth 2 replace', walker.arrivalReason(lesson, replaced),
        'the top of the stack changed to QuizPage');
  });

  test('a tap that changed nothing does not arrive', () {
    check('no change', walker.arrivalReason(lesson, lesson), null);
  });

  test('an unmeasured navigator does not arrive', () {
    check('no before', walker.arrivalReason(null, lesson), null);
    check('no after', walker.arrivalReason(lesson, null), null);
  });

  // Run 48728962156: the quiz is not a route in this app. The lesson page swaps its
  // own body (lesson_page.dart:26, :140), so the stack stayed at depth two and the
  // stack predicate said no arrival. The third fact is this app's own counter text,
  // and it has to be narrow: a marker that matches anything is the canPop mistake
  // again in a new place.
  test('the quiz counter is recognised, and nothing else is', () {
    check('counter as the app builds it', walker.isQuizCounter('\u20661 / 3\u2069'), true);
    check('counter without the isolates', walker.isQuizCounter('2 / 3'), true);
    check('the lesson quiz button label', walker.isQuizCounter('Lesson quiz'), false);
    check('the quiz score line', walker.isQuizCounter('Quiz: 2/3'), false);
    check('a bare number', walker.isQuizCounter('31'), false);
    check('empty', walker.isQuizCounter(''), false);
  });
}
