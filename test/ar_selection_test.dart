// Pins how the Arabic UI picks its text before the Arabic corpus exists.
//
// The model now carries gloss_ar, point_ar, explain_ar and choices_ar. Until a
// lesson has them, an Arabic reader must fall back to the English value rather
// than to a blank line, and once a lesson has them the Arabic value must win.
// The content gate (test/ar_content_test.dart) comes with the corpus; this file
// only proves the selection, so the plumbing can land on its own.
import 'package:flutter_test/flutter_test.dart';
import 'package:learnarabic/core/models/lesson.dart';

void main() {
  test('an Arabic value wins over English and Turkish', () {
    final p = Phrase.fromJson({
      'ar': 'بَاب',
      'tr': 'bāb',
      'en': 'door',
      'gloss_tr': 'kapı',
      'gloss_ar': 'باب',
    });
    expect(p.gloss('ar'), 'باب');
    expect(p.gloss('tr'), 'kapı');
    expect(p.gloss('en'), 'door');

    final g = GrammarNote.fromJson({
      'point': 'Writing direction',
      'explain': 'Arabic is written right to left.',
      'point_tr': 'Yazı yönü',
      'explain_tr': 'Arapça sağdan sola yazılır.',
      'point_ar': 'اتجاه الكتابة',
      'explain_ar': 'العربية تُكتب من اليمين إلى اليسار.',
    });
    expect(g.pointFor('ar'), 'اتجاه الكتابة');
    expect(g.explainFor('ar'), 'العربية تُكتب من اليمين إلى اليسار.');
    expect(g.pointFor('tr'), 'Yazı yönü');
    expect(g.explainFor('en'), 'Arabic is written right to left.');

    final q = LessonQuiz.fromJson({
      'q': 'What do you answer to ṣabāḥ al-khayr?',
      'q_ar': 'بماذا ترد على «صَبَاح الخَيْر»؟',
      'q_tr': "ṣabāḥ al-khayr'a ne cevap verilir?",
      'choices': ['ṣabāḥ an-nūr', 'masā’ al-khayr', 'shukran'],
      'choices_ar': ['صَبَاح النُّور', 'مَسَاء الخَيْر', 'شُكْرًا'],
      'ans': 0,
    });
    expect(q.prompt('ar'), 'بماذا ترد على «صَبَاح الخَيْر»؟');
    expect(q.options('ar').first, 'صَبَاح النُّور');
    expect(q.options('en').first, 'ṣabāḥ an-nūr');
  });

  test('a missing Arabic value falls back to English, never to a blank line', () {
    final p = Phrase.fromJson({'ar': 'بَاب', 'tr': 'bāb', 'en': 'door'});
    expect(p.gloss('ar'), 'door');

    final g = GrammarNote.fromJson({
      'point': 'Writing direction',
      'explain': 'Arabic is written right to left.',
    });
    expect(g.pointFor('ar'), 'Writing direction');
    expect(g.explainFor('ar'), 'Arabic is written right to left.');

    final q = LessonQuiz.fromJson({
      'q': 'What does masā’ al-khayr mean?',
      'q_ar': 'ما معنى «مَسَاء الخَيْر»؟',
      'choices': ['good morning', 'thank you', 'good evening'],
      'ans': 2,
    });
    // An option list of the wrong length is a half-translated list, and half a
    // list would misalign the answer index, so it falls back whole.
    expect(q.options('ar'), q.choices);
    expect(q.options('ar').length, q.choices.length);
  });
}
