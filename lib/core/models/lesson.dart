import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

String _pick(String code, String en, String ar, [String? tr]) {
  if (code == 'ar') return ar;
  if (code == 'tr' && tr != null && tr.isNotEmpty) return tr;
  return en;
}

class Phrase {
  const Phrase({
    required this.ar,
    required this.tr,
    required this.en,
    this.glossTr = '',
  });

  factory Phrase.fromJson(Map<String, dynamic> j) => Phrase(
        ar: j['ar'] as String,
        tr: j['tr'] as String,
        en: j['en'] as String,
        glossTr: (j['gloss_tr'] as String?) ?? '',
      );

  /// Arabic script, with short vowels.
  final String ar;

  /// Latin transliteration.
  final String tr;
  final String en;

  /// Turkish gloss, shown when the app language is Turkish.
  final String glossTr;

  String gloss(String code) =>
      code == 'tr' && glossTr.isNotEmpty ? glossTr : en;
}

class GrammarNote {
  const GrammarNote({
    required this.point,
    required this.explain,
    this.pointTr = '',
    this.explainTr = '',
  });

  factory GrammarNote.fromJson(Map<String, dynamic> j) => GrammarNote(
        point: j['point'] as String,
        explain: j['explain'] as String,
        pointTr: (j['point_tr'] as String?) ?? '',
        explainTr: (j['explain_tr'] as String?) ?? '',
      );

  final String point;
  final String explain;
  final String pointTr;
  final String explainTr;

  String pointFor(String code) =>
      code == 'tr' && pointTr.isNotEmpty ? pointTr : point;
  String explainFor(String code) =>
      code == 'tr' && explainTr.isNotEmpty ? explainTr : explain;
}

class LessonQuiz {
  const LessonQuiz({
    required this.q,
    required this.qAr,
    required this.choices,
    required this.ans,
    this.qTr = '',
    this.choicesTr = const [],
  });

  factory LessonQuiz.fromJson(Map<String, dynamic> j) => LessonQuiz(
        q: j['q'] as String,
        qAr: j['q_ar'] as String,
        qTr: (j['q_tr'] as String?) ?? '',
        choices: (j['choices'] as List).cast<String>(),
        choicesTr: (j['choices_tr'] as List?)?.cast<String>() ?? const [],
        ans: j['ans'] as int,
      );

  final String q;
  final String qAr;
  final String qTr;
  final List<String> choices;
  final List<String> choicesTr;
  final int ans;

  String prompt(String code) => _pick(code, q, qAr, qTr);

  /// Answer options in the app language. Falls back to the English options
  /// when a Turkish list is missing or does not line up.
  List<String> options(String code) =>
      code == 'tr' && choicesTr.length == choices.length ? choicesTr : choices;
}

class Lesson {
  Lesson({
    required this.id,
    required this.unit,
    required this.titleEn,
    required this.titleAr,
    this.titleTr = '',
    required this.phrases,
    required this.grammar,
    required this.quiz,
  });

  factory Lesson.fromJson(Map<String, dynamic> j) => Lesson(
        id: j['id'] as String,
        unit: j['unit'] as String,
        titleEn: j['title_en'] as String,
        titleAr: j['title_ar'] as String,
        titleTr: (j['title_tr'] as String?) ?? '',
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
  final String titleTr;
  final List<Phrase> phrases;
  final GrammarNote grammar;
  final List<LessonQuiz> quiz;

  String title(String code) => _pick(code, titleEn, titleAr, titleTr);

  /// Zero-based position in the course, filled after loading.
  int index = 0;
}

class CourseUnit {
  const CourseUnit({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    this.titleTr = '',
  });

  factory CourseUnit.fromJson(Map<String, dynamic> j) => CourseUnit(
        id: j['id'] as String,
        titleEn: j['title_en'] as String,
        titleAr: j['title_ar'] as String,
        titleTr: (j['title_tr'] as String?) ?? '',
      );

  final String id;
  final String titleEn;
  final String titleAr;
  final String titleTr;

  String title(String code) => _pick(code, titleEn, titleAr, titleTr);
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
