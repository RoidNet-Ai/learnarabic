import 'package:shared_preferences/shared_preferences.dart';

import 'leitner.dart';

/// On-device answer tally plus the Leitner schedule for missed quiz questions.
class ReviewStore {
  ReviewStore._();

  static const _kTotal = 'answers_total_v1';
  static const _kCorrect = 'answers_correct_v1';

  static String idOf(String lessonId, int qIndex) => '$lessonId:$qIndex';

  static Future<void> record(
    SharedPreferences p,
    String lessonId,
    int qIndex,
    bool correct, [
    DateTime? now,
  ]) async {
    await p.setInt(_kTotal, total(p) + 1);
    if (correct) await p.setInt(_kCorrect, ReviewStore.correct(p) + 1);
    await Leitner.record(p, idOf(lessonId, qIndex), correct, now);
  }

  static int total(SharedPreferences p) => p.getInt(_kTotal) ?? 0;
  static int correct(SharedPreferences p) => p.getInt(_kCorrect) ?? 0;
  static int dueCount(SharedPreferences p) => Leitner.dueIds(p).length;
  static int missedCount(SharedPreferences p) => Leitner.scheduledCount(p);
}
