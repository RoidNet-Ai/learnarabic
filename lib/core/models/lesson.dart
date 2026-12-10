import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

String _pick(String code, String en, String ar) => code == 'ar' ? ar : en;

class Phrase {
  const Phrase({required this.ar, required this.tr, required this.en});

  factory Phrase.fromJson(Map<String, dynamic> j) => Phrase(
        ar: j['ar'] as String,
        tr: j['tr'] as String,
        en: j['en'] as String,
      );

  /// Arabic script, with short vowels.
  final String ar;

  /// Latin transliteration.
  final String tr;
  final String en;
}

class GrammarNote {
  const GrammarNote({required this.point, required this.explain});

  factory GrammarNote.fromJson(Map<String, dynamic> j) => GrammarNote(
        point: j['point'] as String,
        explain: j['explain'] as String,
      );

  final String point;
  final String explain;
}

class LessonQuiz {
  const LessonQuiz({
    required this.q,
    required this.qAr,
    required this.choices,
    required this.ans,
  });

  factory LessonQuiz.fromJson(Map<String, dynamic> j) => LessonQuiz(
        q: j['q'] as String,
        qAr: j['q_ar'] as String,
        choices: (j['choices'] as List).cast<String>(),
        ans: j['ans'] as int,
      );

  final String q;
  final String qAr;
  final List<String> choices;
  final int ans;

  String prompt(String code) => _pick(code, q, qAr);
}

class Lesson {
  Lesson({
    required this.id,
    required this.unit,
    required this.titleEn,
    required this.titleAr,
    required this.phrases,
    required this.grammar,
    required this.quiz,
  });

  factory Lesson.fromJson(Map<String, dynamic> j) => Lesson(
        id: j['id'] as String,
        unit: j['unit'] as String,
        titleEn: j['title_en'] as String,
        titleAr: j['title_ar'] as String,
        phrases: (j['phrases'] as List)
            .cast<Map<String, dynamic>>()
            .map(Phrase.fromJson)
            .toList(),
        grammar: GrammarNote.fromJson(j['grammar'] as Map<String, dynamic>),
        quiz: (j['quiz'] as List)
            .cast<Map<String, dynamic>>()
            .map(LessonQuiz.fromJson)
            .toList(),
      );

  final String id;
  final String unit;
  final String titleEn;
  final String titleAr;
  final List<Phrase> phrases;
  final GrammarNote grammar;
  final List<LessonQuiz> quiz;

  String title(String code) => _pick(code, titleEn, titleAr);

  /// Zero-based position in the course, filled after loading.
  int index = 0;
}

class CourseUnit {
  const CourseUnit({
    required this.id,
    required this.titleEn,
    required this.titleAr,
  });

  factory CourseUnit.fromJson(Map<String, dynamic> j) => CourseUnit(
        id: j['id'] as String,
        titleEn: j['title_en'] as String,
        titleAr: j['title_ar'] as String,
      );

  final String id;
  final String titleEn;
  final String titleAr;
}

class Course {
  const Course({required this.units, required this.lessons});

  final List<CourseUnit> units;
  final List<Lesson> lessons;

  List<Lesson> lessonsOf(String unitId) =>
      lessons.where((l) => l.unit == unitId).toList();
}

final courseProvider = FutureProvider<Course>((ref) async {
  final raw = await rootBundle.loadString('assets/lessons/lessons.json');
  final j = json.decode(raw) as Map<String, dynamic>;
  final lessons = (j['lessons'] as List)
      .cast<Map<String, dynamic>>()
      .map(Lesson.fromJson)
      .toList();
  for (var i = 0; i < lessons.length; i++) {
    lessons[i].index = i;
  }
  final units = (j['units'] as List)
      .cast<Map<String, dynamic>>()
      .map(CourseUnit.fromJson)
      .toList();
  return Course(units: units, lessons: lessons);
});
