import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/banner_ad_bar.dart';
import '../../core/ads/fullscreen_ads.dart';
import '../../core/billing/billing.dart';
import '../../core/config/app_config.dart';
import '../../core/l10n/strings.dart';
import '../../core/lesson_ad_unlock.dart';
import '../../core/models/lesson.dart';
import '../../core/state/app_state.dart';
import '../review/review_card.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courseAsync = ref.watch(courseProvider);
    final billing = ref.watch(billingProvider);
    final progress = ref.watch(progressProvider);

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('appName'))),
      body: Column(
        children: [
          Expanded(
            child: courseAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (course) => ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          context.tr('homeGreeting'),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      if (progress.streakDays > 0)
                        Chip(
                          avatar: const Icon(
                            Icons.local_fire_department,
                            color: Colors.deepOrange,
                            size: 18,
                          ),
                          label: Text(
                            context.tr('streakDays', {
                              'n': '${progress.streakDays}',
                            }),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  _Hero(course: course, progress: progress, billing: billing),
                  const SizedBox(height: 12),
                  const ReviewCard(),
                  const SizedBox(height: 4),
                  for (final unit in course.units) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 16, bottom: 4),
                      child: Text(
                        unit.title(Localizations.localeOf(context).languageCode),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                    ),
                    for (final l in course.lessonsOf(unit.id)) ...[
                      _LessonTile(lesson: l),
                      const SizedBox(height: 6),
                    ],
                  ],
                  if (billing.gating)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        context.tr('customAppPitch'),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (billing.gating) const BannerAdBar(),
        ],
      ),
    );
  }
}

class _LessonTile extends ConsumerStatefulWidget {
  const _LessonTile({required this.lesson});
  final Lesson lesson;

  @override
  ConsumerState<_LessonTile> createState() => _LessonTileState();
}

class _LessonTileState extends ConsumerState<_LessonTile> {
  /// Lessons an ad has opened today. Read once and kept in step after a grant,
  /// so a lesson opened by an ad stops showing a lock straight away instead of
  /// staying locked until the screen is rebuilt from scratch.
  Set<String> _adUnlocked = {};

  Lesson get lesson => widget.lesson;

  @override
  void initState() {
    super.initState();
    LessonAdUnlock.unlocked().then((ids) {
      if (!mounted) return;
      setState(() => _adUnlocked = ids);
    });
  }

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(progressProvider);
    final billing = ref.watch(billingProvider);
    final free = lesson.index < AppConfig.freeLessons;
    final locked = billing.gating && !free && !_adUnlocked.contains(lesson.id);
    final done = progress.doneIds.contains(lesson.id);
    final best = progress.quizBest[lesson.id];
    final saved = progress.savedIds.contains(lesson.id);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        contentPadding: const EdgeInsetsDirectional.only(start: 12, end: 4),
        leading: CircleAvatar(
          radius: 22,
          backgroundColor: done
              ? Colors.green.withValues(alpha: 0.16)
              : Theme.of(context).colorScheme.primary.withValues(alpha: 0.13),
          foregroundColor: done
              ? Colors.green.shade800
              : Theme.of(context).colorScheme.primary,
          child: done
              ? const Icon(Icons.check_rounded)
              : Text(
                  '${lesson.index + 1}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
        ),
        title: Text(lesson.title(Localizations.localeOf(context).languageCode)),
        subtitle: Wrap(
          spacing: 8,
          children: [
            if (done)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.check_circle, size: 14, color: Colors.green),
                  const SizedBox(width: 3),
                  Text(
                    context.tr('lessonDone'),
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            if (best != null)
              Text(
                // A stored best can outlive the quiz it was recorded against: if a
                // lesson's quiz shrinks, the old score would print as "10/3".
                // The row describes the quiz the lesson has now, so clamp to it.
                context.tr('quizScore', {
                  'n': '${best > lesson.quiz.length ? lesson.quiz.length : best}',
                }),
                style: const TextStyle(fontSize: 12),
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (locked)
              IconButton(
                icon: const Icon(Icons.ondemand_video_rounded, size: 22),
                tooltip: context.tr('watchAdUnlock'),
                onPressed: _watchToUnlock,
              ),
            if (locked) const Icon(Icons.lock_outline),
            IconButton(
              icon: Icon(
                saved ? Icons.bookmark : Icons.bookmark_outline,
                color: saved ? Theme.of(context).colorScheme.primary : null,
                size: 22,
              ),
              onPressed: () =>
                  ref.read(progressProvider.notifier).toggleSaved(lesson.id),
            ),
          ],
        ),
        onTap: () => context.push('/lesson', extra: lesson),
      ),
    );
  }

  /// One rewarded video opens this lesson for the rest of the day, from the
  /// list. The ceiling and the last-lesson rule live in LessonAdUnlock, the same
  /// place the lesson screen asks, so the two paths cannot drift apart: a user
  /// cannot sit on the list and watch video after video past the day's three.
  Future<void> _watchToUnlock() async {
    final all = ref.read(courseProvider).value?.lessons ?? const <Lesson>[];
    final refused = LessonAdUnlock.refuseReason(
      index: lesson.index,
      total: all.length,
      used: _adUnlocked.length,
    );
    if (refused != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.tr('adBonusUsed'))));
      return;
    }
    var earned = false;
    final shown = await FullScreenAds.showRewarded(onEarned: () => earned = true);
    if (!mounted) return;
    if (!shown || !earned) {
      context.push('/paywall');
      return;
    }
    final ok = await LessonAdUnlock.grant(
      lessonId: lesson.id,
      index: lesson.index,
      total: all.length,
    );
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.tr('adBonusUsed'))));
      return;
    }
    setState(() => _adUnlocked = {..._adUnlocked, lesson.id});
    context.push('/lesson', extra: lesson);
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.course,
    required this.progress,
    required this.billing,
  });
  final dynamic course;
  final dynamic progress;
  final dynamic billing;

  @override
  Widget build(BuildContext context) {
    final List<Lesson> lessons = List<Lesson>.from(course.lessons as Iterable);
    final total = lessons.length;
    final done = lessons.where((l) => progress.doneIds.contains(l.id)).length;
    final frac = total == 0 ? 0.0 : done / total;
    final next = lessons.firstWhere(
      (l) => !progress.doneIds.contains(l.id),
      orElse: () => lessons.first,
    );
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(scheme.primary, Colors.black, 0.35)!,
            scheme.primary,
          ],
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: 88,
                height: 88,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: frac,
                        strokeWidth: 9,
                        strokeCap: StrokeCap.round,
                        backgroundColor: Colors.white24,
                        color: const Color(0xFFFFC857),
                      ),
                    ),
                    Text(
                      '${(frac * 100).round()}%',
                      style: t.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('homeLessonsDone', {
                        'done': '$done',
                        'total': '$total',
                      }),
                      style: t.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      next.title(
                          Localizations.localeOf(context).languageCode),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: t.bodyMedium?.copyWith(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: scheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.play_arrow_rounded, size: 26),
              label: Text(
                context.tr('homeContinue'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              onPressed: () => context.push('/lesson', extra: next),
            ),
          ),
        ],
      ),
    );
  }
}
