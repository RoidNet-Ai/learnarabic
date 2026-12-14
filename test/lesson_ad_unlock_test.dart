import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:learnarabic/core/lesson_ad_unlock.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the day stops at three lessons however often it is asked', () async {
    SharedPreferences.setMockInitialValues({});
    for (var i = 0; i < LessonAdUnlock.perDay; i++) {
      final ok = await LessonAdUnlock.grant(
        lessonId: 'l$i',
        index: 10 + i,
        total: 31,
      );
      expect(ok, isTrue, reason: 'lesson $i is inside the day\'s three');
    }
    expect((await LessonAdUnlock.unlocked()).length, LessonAdUnlock.perDay);
    // The fourth ask, from either path, must be refused and must not write.
    final fourth = await LessonAdUnlock.grant(
      lessonId: 'l9',
      index: 20,
      total: 31,
    );
    expect(fourth, isFalse);
    expect((await LessonAdUnlock.unlocked()).length, LessonAdUnlock.perDay);
    expect(await LessonAdUnlock.unlocked(), isNot(contains('l9')));
  });

  test('the last lesson of the course is never opened by an ad', () async {
    SharedPreferences.setMockInitialValues({});
    final ok = await LessonAdUnlock.grant(
      lessonId: 'last',
      index: 30,
      total: 31,
    );
    expect(ok, isFalse);
    expect(await LessonAdUnlock.unlocked(), isEmpty);
    expect(LessonAdUnlock.refuseReason(index: 30, total: 31, used: 0), 'last');
    expect(LessonAdUnlock.refuseReason(index: 29, total: 31, used: 0), isNull);
  });

  test('yesterday\'s unlocks are not carried into today', () async {
    SharedPreferences.setMockInitialValues({
      LessonAdUnlock.dayKey: '2000-1-1',
      LessonAdUnlock.idsKey: <String>['l1', 'l2', 'l3'],
    });
    expect(await LessonAdUnlock.unlocked(), isEmpty);
    final ok = await LessonAdUnlock.grant(lessonId: 'l4', index: 12, total: 31);
    expect(ok, isTrue, reason: 'a new day starts with the full allowance');
  });
}
