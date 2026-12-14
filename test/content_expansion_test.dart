import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:learnarabic/core/models/lesson.dart';

/// Guards the expanded corpus and the per-section free tier with counts
/// taken from the shipped JSON, so store copy numbers cannot drift from
/// the content they describe.
void main() {
  late Course course;

  setUpAll(() {
    final j = jsonDecode(
      File('assets/lessons/lessons.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final lessons = (j['lessons'] as List)
        .cast<Map<String, dynamic>>()
        .map(Lesson.fromJson)
        .toList();
    for (var i = 0; i < lessons.length; i++) {
      lessons[i].index = i;
    }
    assignFreeFlags(lessons);
    final units = (j['units'] as List)
        .cast<Map<String, dynamic>>()
        .map(CourseUnit.fromJson)
        .toList();
    course = Course(units: units, lessons: lessons);
  });

  String bare(String s) => s.replaceAll(RegExp(r'[ً-ٰٓـ]'), '').trim();

  test('corpus size: 60 lessons, 720 items, 480 questions, 240 dialogue', () {
    expect(course.lessons.length, 60);
    final items = course.lessons.fold(0, (sum, l) => sum + l.phrases.length);
    final questions = course.lessons.fold(0, (sum, l) => sum + l.quiz.length);
    final dialogue = course.lessons.fold(
      0,
      (sum, l) => sum + l.dialogue.length,
    );
    expect(items, 720);
    expect(questions, 480);
    expect(dialogue, 240);
    // Unique vocabulary: distinct Arabic items across the whole course.
    final unique = <String>{
      for (final l in course.lessons)
        for (final p in l.phrases) bare(p.ar),
    };
    // ignore: avoid_print
    print('unique Arabic items: ${unique.length}');
    expect(unique.length, greaterThanOrEqualTo(550));
  });

  test('unit sizes match the plan', () {
    final sizes = {
      for (final u in course.units) u.id: course.lessonsOf(u.id).length,
    };
    expect(sizes, {
      'script': 10,
      'basics': 10,
      'grammar': 15,
      'daily': 15,
      'dialect': 10,
    });
  });

  test('free tier is 35% per section, capped at 100 questions a section', () {
    final expectedFreeLessons = {
      'script': 4,
      'basics': 4,
      'grammar': 5,
      'daily': 5,
      'dialect': 4,
    };
    for (final u in course.units) {
      final free = course.lessonsOf(u.id).where((l) => l.free).length;
      expect(free, expectedFreeLessons[u.id], reason: u.id);
      final freeQuestions = course
          .lessonsOf(u.id)
          .where((l) => l.free)
          .fold(0, (sum, l) => sum + l.quiz.length);
      expect(freeQuestions, lessThanOrEqualTo(100), reason: u.id);
      // No section is fully locked and none is fully free.
      expect(free, greaterThan(0), reason: u.id);
      expect(free, lessThan(course.lessonsOf(u.id).length), reason: u.id);
    }
    expect(course.freeLessonCount, 22);
    expect(course.freeQuestionCount, 176);
  });

  test('no duplicate items inside a lesson; gloss_ar is not circular', () {
    for (final l in course.lessons) {
      final seen = <String>{};
      for (final p in l.phrases) {
        expect(
          seen.add(p.ar),
          isTrue,
          reason: '${l.id} duplicate item ${p.ar}',
        );
        expect(
          bare(p.glossAr),
          isNot(bare(p.ar)),
          reason: '${l.id} gloss_ar copies the item ${p.ar}',
        );
        expect(p.glossTr, isNotEmpty, reason: l.id);
        expect(p.tr, isNotEmpty, reason: l.id);
      }
      for (final d in l.dialogue) {
        expect(d.ar, isNotEmpty, reason: l.id);
        expect(bare(d.glossAr), isNot(bare(d.ar)), reason: l.id);
      }
    }
  });

  test('every quiz is well formed in all three languages', () {
    final ansCounts = <int, int>{};
    for (final l in course.lessons) {
      for (final q in l.quiz) {
        expect(q.choices.length, 3, reason: '${l.id}/${q.q}');
        expect(q.choicesTr.length, 3, reason: '${l.id}/${q.q}');
        expect(q.choicesAr.length, 3, reason: '${l.id}/${q.q}');
        expect(q.choices.toSet().length, 3, reason: '${l.id}/${q.q}');
        expect(q.choicesTr.toSet().length, 3, reason: '${l.id}/${q.q}');
        expect(q.choicesAr.toSet().length, 3, reason: '${l.id}/${q.q}');
        expect(q.ans, inInclusiveRange(0, 2), reason: '${l.id}/${q.q}');
        expect(q.qTr, isNotEmpty, reason: '${l.id}/${q.q}');
        ansCounts[q.ans] = (ansCounts[q.ans] ?? 0) + 1;
      }
    }
    // Answers spread across slots (bank_bias_test checks the finer cues).
    for (var slot = 0; slot < 3; slot++) {
      expect(ansCounts[slot] ?? 0, greaterThan(100), reason: 'slot $slot');
    }
  });
}
