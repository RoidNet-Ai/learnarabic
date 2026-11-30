import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/banner_ad_bar.dart';
import '../../core/billing/billing.dart';
import '../../core/config/app_config.dart';
import '../../core/l10n/strings.dart';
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
    final hi = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('appName'))),
      bottomNavigationBar: billing.gating ? const BannerAdBar() : null,
      body: courseAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (course) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(children: [
              Expanded(
                child: Text(context.tr('homeGreeting'),
                    style: Theme.of(context).textTheme.titleLarge),
              ),
              if (progress.streakDays > 0)
                Chip(
                  avatar: const Icon(Icons.local_fire_department,
                      color: Colors.deepOrange, size: 18),
                  label: Text(context
                      .tr('streakDays', {'n': '${progress.streakDays}'})),
                ),
            ]),
            const SizedBox(height: 8),
            const ReviewCard(),
            const SizedBox(height: 4),
            Text(
                context.tr('homeOfBank', {'total': '${course.lessons.length}'}),
                style: Theme.of(context).textTheme.bodySmall),
            for (final unit in course.units) ...[
              Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 4),
                child: Text(hi ? unit.titleAr : unit.titleEn,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary)),
              ),
              for (final l in course.lessonsOf(unit.id)) _LessonTile(lesson: l),
            ],
            if (billing.gating)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(context.tr('customAppPitch'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall),
              ),
          ],
        ),
      ),
    );
  }
}

class _LessonTile extends ConsumerWidget {
  const _LessonTile({required this.lesson});
  final Lesson lesson;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final billing = ref.watch(billingProvider);
    final free = lesson.index < AppConfig.freeLessons;
    final locked = billing.gating && !free;
    final done = progress.doneIds.contains(lesson.id);
    final best = progress.quizBest[lesson.id];
    final saved = progress.savedIds.contains(lesson.id);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: CircleAvatar(child: Text('${lesson.index + 1}')),
        title: Text(lesson.title(Localizations.localeOf(context).languageCode)),
        subtitle: Wrap(spacing: 8, children: [
          if (done)
            Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.check_circle, size: 14, color: Colors.green),
              const SizedBox(width: 3),
              Text(context.tr('lessonDone'),
                  style: const TextStyle(fontSize: 12)),
            ]),
          if (best != null)
            Text(context.tr('quizScore', {'n': '$best'}),
                style: const TextStyle(fontSize: 12)),
          if (free && billing.gating)
            Text(context.tr('freeTag'),
                style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.primary)),
        ]),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          if (locked) const Icon(Icons.lock_outline),
          IconButton(
            icon: Icon(saved ? Icons.bookmark : Icons.bookmark_outline,
                color: saved ? Theme.of(context).colorScheme.primary : null,
                size: 22),
            onPressed: () =>
                ref.read(progressProvider.notifier).toggleSaved(lesson.id),
          ),
        ]),
        onTap: () => context.push('/lesson', extra: lesson),
      ),
    );
  }
}
