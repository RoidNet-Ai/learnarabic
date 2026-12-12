import 'package:flutter_test/flutter_test.dart';
import 'package:learnarabic/core/config/app_config.dart';
import 'package:learnarabic/core/models/lesson.dart';

Lesson _lesson(String id, String unit) => Lesson(
      id: id,
      unit: unit,
      titleEn: id,
      titleAr: id,
      phrases: const [],
      grammar: const GrammarNote(point: '', explain: ''),
      quiz: const [
        LessonQuiz(q: 'q', qAr: 'q', choices: ['a'], ans: 0),
        LessonQuiz(q: 'q', qAr: 'q', choices: ['a'], ans: 0),
        LessonQuiz(q: 'q', qAr: 'q', choices: ['a'], ans: 0),
        LessonQuiz(q: 'q', qAr: 'q', choices: ['a'], ans: 0),
        LessonQuiz(q: 'q', qAr: 'q', choices: ['a'], ans: 0),
        LessonQuiz(q: 'q', qAr: 'q', choices: ['a'], ans: 0),
        LessonQuiz(q: 'q', qAr: 'q', choices: ['a'], ans: 0),
        LessonQuiz(q: 'q', qAr: 'q', choices: ['a'], ans: 0),
      ],
    );

void main() {
  test('freeCountFor is 35% per unit, capped at 100 questions', () {
    expect(AppConfig.freeCountFor(10, 8), 4);
    expect(AppConfig.freeCountFor(15, 8), 5);
    // 200 lessons x 8 questions: 35% would be 70 lessons / 560 questions,
    // the 100-question cap holds it to 12 lessons.
    expect(AppConfig.freeCountFor(200, 8), 12);
  });

  test('every unit has free lessons, none fully locked', () {
    final units = {'script': 10, 'basics': 10, 'grammar': 15, 'daily': 15, 'dialect': 10};
    final lessons = <Lesson>[
      for (final e in units.entries)
        for (var i = 0; i < e.value; i++) _lesson('${e.key}$i', e.key),
    ];
    assignFreeFlags(lessons);
    for (final e in units.entries) {
      final free = lessons.where((l) => l.unit == e.key && l.free).length;
      expect(free, AppConfig.freeCountFor(e.value, 8), reason: e.key);
      expect(free, greaterThan(0), reason: e.key);
    }
    expect(lessons.where((l) => l.free).length, AppConfig.freeLessons);
  });
}
