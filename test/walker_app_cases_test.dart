// learnarabic's own observables. NOT distributed: this file is listed in
// exam-gates/tools/sync_gates.py under NOT_DISTRIBUTED, because the marker it asserts
// exists in this app and no other.
//
// The quiz is not a route here: the lesson page swaps its own body
// (lib/features/lesson/lesson_page.dart:26 `_qi`, :140 `_quiz`), so the stack stays at
// depth two and the arrival predicate cannot see the screen. Run 48728962156 read that
// as no arrival on both devices. The observable is the quiz's own counter, built by
// counterText (lib/core/l10n/strings.dart:463), and it has to be narrow: a marker that
// matches anything is the canPop mistake again in a new place.
import 'package:flutter_test/flutter_test.dart';

import '../.github/ci/shots_test.dart' as walker;

void main() {
  void checkBool(String name, bool actual, bool expected) {
    // Printed beside the verdict, so a reader sees what was asserted rather than
    // only that it passed.
    // ignore: avoid_print
    print('$name: actual=$actual expected=$expected');
    expect(actual, expected, reason: name);
  }

  test('the quiz counter is recognised, and nothing else is', () {
    checkBool(
      'counter as the app builds it',
      walker.isQuizCounter('\u20661 / 3\u2069'),
      true,
    );
    checkBool(
      'counter without the isolates',
      walker.isQuizCounter('2 / 3'),
      true,
    );
    checkBool(
      'the lesson quiz button label',
      walker.isQuizCounter('Lesson quiz'),
      false,
    );
    checkBool('the quiz score line', walker.isQuizCounter('Quiz: 2/3'), false);
    checkBool('a bare number', walker.isQuizCounter('31'), false);
    checkBool('empty', walker.isQuizCounter(''), false);
  });
}
