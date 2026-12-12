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
      ],
    );

void main() {
  test('freeCountFor is 35% per unit, capped at 100 questions', () {
    expect(AppConfig.freeCountFor(8, 3), 3);
    expect(AppConfig.freeCountFor(6, 3), 2);
    expect(AppConfig.freeCountFor(10, 3), 4);
    expect(AppConfig.freeCountFor(4, 3), 1);
    expect(AppConfig.freeCountFor(3, 3), 1);
    // 200 lessons x 3 questions: 35% would be 70 lessons / 210 questions,
    // the 100-question cap holds it to 33 lessons.
    expect(AppConfig.freeCountFor(200, 3), 33);
  });

  test('every unit has free lessons, none fully locked', () {
    final units = {'script': 8, 'basics': 6, 'grammar': 10, 'daily': 4, 'dialect': 3};
    final lessons = <Lesson>[
      for (final e in units.entries)
        for (var i = 0; i < e.value; i++) _lesson('${e.key}$i', e.key),
    ];
    assignFreeFlags(lessons);
    for (final e in units.entries) {
      final free = lessons.where((l) => l.unit == e.key && l.free).length;
      expect(free, AppConfig.freeCountFor(e.value, 3), reason: e.key);
      expect(free, greaterThan(0), reason: e.key);
    }
    expect(lessons.where((l) => l.free).length, AppConfig.freeLessons);
  });
}
