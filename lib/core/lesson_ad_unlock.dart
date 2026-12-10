import 'package:shared_preferences/shared_preferences.dart';

/// The one place that decides whether a rewarded video may open a lesson.
///
/// The home list and the lesson screen both go through here, so a lesson opened
/// from the list is subject to the same daily ceiling and the same last-lesson
/// rule as one opened from the lesson screen. Two copies of that rule is how the
/// list once let a user watch video after video and open the whole paid part of
/// the course for the day.
class LessonAdUnlock {
  LessonAdUnlock._();

  /// Lessons one day may open by ad.
  static const int perDay = 3;

  static const String dayKey = 'la_ad_unlock_day';
  static const String idsKey = 'la_ad_unlock_ids';

  static String today() {
    final n = DateTime.now();
    return '${n.year}-${n.month}-${n.day}';
  }

  /// The lessons an ad has opened today. Yesterday's set is not carried over.
  static Future<Set<String>> unlocked() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(dayKey) != today()) return <String>{};
    return (prefs.getStringList(idsKey) ?? const <String>[]).toSet();
  }

  /// Why an ad may not be shown, or null when it may. The last lesson of the
  /// course is never opened by an ad, so the paid part never becomes all free.
  static String? refuseReason({
    required int index,
    required int total,
    required int used,
  }) {
    if (used >= perDay) return 'used';
    if (total > 0 && index >= total - 1) return 'last';
    return null;
  }

  /// Records one unlock. Returns false when the guard says no, so a caller that
  /// races the ceiling cannot write past it.
  static Future<bool> grant({
    required String lessonId,
    required int index,
    required int total,
  }) async {
    final ids = await unlocked();
    if (refuseReason(index: index, total: total, used: ids.length) != null) {
      return false;
    }
    ids.add(lessonId);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(dayKey, today());
    await prefs.setStringList(idsKey, ids.toList());
    return true;
  }
}
