import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/models/lesson.dart';
import '../../core/state/app_state.dart';
import '../../widgets/back_scope.dart';

class OnboardingPage extends ConsumerWidget {
  const OnboardingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final theme = Theme.of(context);
    return BackScope(
      message: context.tr('pressBackAgain'),
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const SizedBox(height: 24),
              Text(
                context.tr('welcomeTitle'),
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                context.tr('welcomeSub', {
                  'n':
                      '${ref.watch(courseProvider).value?.lessons.length ?? 60}',
                }),
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              _bullet(context, Icons.auto_stories, context.tr('welcomeB1')),
              _bullet(
                context,
                Icons.lightbulb_outline,
                context.tr('welcomeB2'),
              ),
              _bullet(context, Icons.quiz_outlined, context.tr('welcomeB3')),
              const SizedBox(height: 24),
              Text(
                context.tr('settingsLanguage'),
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              // Wrap of chips: a segmented control squeezed four languages
              // into one row and broke 'Device language' mid-word.
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (code, label) in [
                    ('system', context.tr('langSystem')),
                    ('ar', 'العربية'),
                    ('en', 'English'),
                    ('tr', context.tr('langTr')),
                  ])
                    ChoiceChip(
                      label: Text(label, softWrap: false),
                      selected: progress.localeCode == code,
                      onSelected: (_) =>
                          ref.read(progressProvider.notifier).setLocale(code),
                    ),
                ],
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: () async {
                  await ref.read(progressProvider.notifier).setOnboarded();
                  if (context.mounted) context.go('/disclaimer');
                },
                child: Text(context.tr('onboardingDone')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bullet(BuildContext context, IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
