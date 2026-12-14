import 'package:flutter_test/flutter_test.dart';
import 'package:learnarabic/core/models/lesson.dart';

void main() {
  const q = LessonQuiz(
    q: 'Which letter is ba?',
    qAr: 'x',
    choices: ['correct', 'wrong1', 'wrong2'],
    ans: 0,
  );

  test('shuffledOrder is a permutation tracking the answer index', () {
    for (var seed = 0; seed < 50; seed++) {
      final order = q.shuffledOrder(seed);
      expect(order.toSet(), {0, 1, 2});
      // The correct choice is wherever index ans landed in the order.
      expect(q.choices[order[order.indexOf(q.ans)]], 'correct');
    }
  });

  test('correct answer is not always first across seeds', () {
    final positions = {
      for (var seed = 0; seed < 50; seed++)
        q.shuffledOrder(seed).indexOf(q.ans),
    };
    expect(positions.length, greaterThan(1));
  });

  test('same seed gives the same order (stable across rebuilds)', () {
    expect(q.shuffledOrder(42), q.shuffledOrder(42));
  });
}
