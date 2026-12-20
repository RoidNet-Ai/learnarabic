import 'dart:math';

import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';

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
    this.glossAr = '',
  });

  factory Phrase.fromJson(Map<String, dynamic> j) => Phrase(
    ar: j['ar'] as String,
    tr: j['tr'] as String,
    en: j['en'] as String,
    glossTr: (j['gloss_tr'] as String?) ?? '',
    glossAr: (j['gloss_ar'] as String?) ?? '',
  );

  /// Arabic script, with short vowels.
  final String ar;

  /// Latin transliteration.
  final String tr;
  final String en;

  /// Turkish gloss, shown when the app language is Turkish.
  final String glossTr;

  /// Arabic gloss, shown when the app language is Arabic. Empty until the
  /// corpus carries gloss_ar, and an empty value falls back to English rather
  /// than to a blank line.
  final String glossAr;

  String gloss(String code) {
    if (code == 'ar' && glossAr.isNotEmpty) return glossAr;
    if (code == 'tr' && glossTr.isNotEmpty) return glossTr;
    return en;
  }
}

class GrammarNote {
  const GrammarNote({
    required this.point,
    required this.explain,
    this.pointTr = '',
    this.explainTr = '',
    this.pointAr = '',
    this.explainAr = '',
  });

  factory GrammarNote.fromJson(Map<String, dynamic> j) => GrammarNote(
    point: j['point'] as String,
    explain: j['explain'] as String,
    pointTr: (j['point_tr'] as String?) ?? '',
    explainTr: (j['explain_tr'] as String?) ?? '',
    pointAr: (j['point_ar'] as String?) ?? '',
    explainAr: (j['explain_ar'] as String?) ?? '',
  );

  final String point;
  final String explain;
  final String pointTr;
  final String explainTr;
  final String pointAr;
  final String explainAr;

  String pointFor(String code) {
    if (code == 'ar' && pointAr.isNotEmpty) return pointAr;
    if (code == 'tr' && pointTr.isNotEmpty) return pointTr;
    return point;
  }

  String explainFor(String code) {
    if (code == 'ar' && explainAr.isNotEmpty) return explainAr;
    if (code == 'tr' && explainTr.isNotEmpty) return explainTr;
    return explain;
  }
}

class LessonQuiz {
  const LessonQuiz({
    required this.q,
    required this.qAr,
    required this.choices,
    required this.ans,
    this.qTr = '',
    this.choicesTr = const [],
    this.choicesAr = const [],
  });

  factory LessonQuiz.fromJson(Map<String, dynamic> j) => LessonQuiz(
    q: j['q'] as String,
    qAr: j['q_ar'] as String,
    qTr: (j['q_tr'] as String?) ?? '',
    choices: (j['choices'] as List).cast<String>(),
    choicesTr: (j['choices_tr'] as List?)?.cast<String>() ?? const [],
    choicesAr: (j['choices_ar'] as List?)?.cast<String>() ?? const [],
    ans: j['ans'] as int,
  );

  final String q;
  final String qAr;
  final String qTr;
  final List<String> choices;
  final List<String> choicesTr;
  final List<String> choicesAr;
  final int ans;

  String prompt(String code) => _pick(code, q, qAr, qTr);

  /// Display order of the choices for one presentation, shuffled with
  /// [seed]. Returns original choice indices, so the correct answer is
  /// tracked by index (i == ans) wherever it lands; the stored ans
  /// distribution in the bank is never relied on for position.
  List<int> shuffledOrder(int seed) {
    final order = [for (var i = 0; i < choices.length; i++) i];
    order.shuffle(Random(seed));
    return order;
  }

  /// Answer options in the app language. Falls back to the English options
  /// when a Turkish list is missing or does not line up.
  List<String> options(String code) {
    if (code == 'ar' && choicesAr.length == choices.length) return choicesAr;
    if (code == 'tr' && choicesTr.length == choices.length) return choicesTr;
    return choices;
  }
}

/// One line of a lesson's short dialogue.
class DialogueLine {
  const DialogueLine({
    required this.speaker,
    required this.ar,
    required this.tr,
    required this.en,
    this.glossTr = '',
    this.glossAr = '',
  });

  factory DialogueLine.fromJson(Map<String, dynamic> j) => DialogueLine(
    speaker: (j['speaker'] as String?) ?? 'A',
    ar: j['ar'] as String,
    tr: j['tr'] as String,
    en: j['en'] as String,
    glossTr: (j['gloss_tr'] as String?) ?? '',
    glossAr: (j['gloss_ar'] as String?) ?? '',
  );

  final String speaker;
  final String ar;
  final String tr;
  final String en;
  final String glossTr;
  final String glossAr;

  String gloss(String code) {
    if (code == 'ar' && glossAr.isNotEmpty) return glossAr;
    if (code == 'tr' && glossTr.isNotEmpty) return glossTr;
    return en;
  }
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
    this.dialogue = const [],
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
    dialogue: ((j['dialogue'] as List?) ?? const [])
        .cast<Map<String, dynamic>>()
        .map(DialogueLine.fromJson)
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
  final List<DialogueLine> dialogue;

  String title(String code) => _pick(code, titleEn, titleAr, titleTr);

  /// Zero-based position in the course, filled after loading.
  int index = 0;

  /// True when this lesson is in its unit's free 35% (per-unit rule),
  /// filled after loading by [assignFreeFlags].
  bool free = false;
}

/// Marks the first 35% of lessons in every unit as free (capped at 100
/// open questions per unit), so no unit is fully locked.
void assignFreeFlags(List<Lesson> lessons) {
  final byUnit = <String, List<Lesson>>{};
  for (final lesson in lessons) {
    byUnit.putIfAbsent(lesson.unit, () => []).add(lesson);
  }
  for (final unitLessons in byUnit.values) {
    final perLesson = unitLessons.first.quiz.length;
    final free = AppConfig.freeCountFor(unitLessons.length, perLesson);
    for (var i = 0; i < unitLessons.length; i++) {
      unitLessons[i].free = i < free;
    }
  }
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

  int get freeLessonCount => lessons.where((l) => l.free).length;

  int get freeQuestionCount =>
      lessons.where((l) => l.free).fold(0, (sum, l) => sum + l.quiz.length);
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
  assignFreeFlags(lessons);
  final units = (j['units'] as List)
      .cast<Map<String, dynamic>>()
      .map(CourseUnit.fromJson)
      .toList();
  return Course(units: units, lessons: lessons);
});

/// A hash that is the same in every run.
///
/// Object.hash is salted per process on purpose, so a shuffle seeded from it
/// gives a different order on every launch. That is fine for a learner and
/// fatal for a captured frame: two runs of the same code produce two different
/// pictures, so no frame can be compared with the last one. Every shuffle seed
/// in this app is built from this instead.
int stableHash(List<Object?> parts) {
  var h = 0x811c9dc5;
  for (final part in parts) {
    for (final unit in part.toString().codeUnits) {
      h = ((h ^ unit) * 0x01000193) & 0x3fffffff;
    }
  }
  return h;
}
