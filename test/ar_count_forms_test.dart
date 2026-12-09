import 'package:flutter_test/flutter_test.dart';
import 'package:learnarabic/core/l10n/strings.dart';

void main() {
  final ar = Strings('ar');

  test('lesson counts use the Arabic lesson forms', () {
    final one = ar.t('homeLessonsDone', {'done': '1', 'total': '1'});
    expect(one.contains('درس واحد'), isTrue, reason: one);
    final two = ar.t('homeLessonsDone', {'done': '2', 'total': '2'});
    expect(two.contains('درسين'), isTrue, reason: two);
    final many = ar.t('homeLessonsDone', {'done': '5', 'total': '12'});
    expect(many.contains('5 دروس'), isTrue, reason: many);
    expect(many.contains('12 درسًا'), isTrue, reason: many);
    final bank = ar.t('homeOfBank', {'total': '1'});
    expect(bank.contains('درس واحد'), isTrue, reason: bank);
    final review = ar.t('reviewCardTitle', {'n': '3'});
    expect(review.contains('3 أسئلة'), isTrue, reason: review);
    final quiz = ar.t('quizResult', {'n': '2'});
    expect(quiz.contains('إجابتين'), isTrue, reason: quiz);
  });
}
