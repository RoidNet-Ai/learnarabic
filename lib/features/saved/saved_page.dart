import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/models/lesson.dart';
import '../../core/state/app_state.dart';

class SavedPage extends ConsumerWidget {
  const SavedPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courseAsync = ref.watch(courseProvider);
    final progress = ref.watch(progressProvider);
    final savedIds = progress.savedIds;
    final doneIds = progress.doneIds;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('tabSaved'))),
      body: courseAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (course) {
          final items = course.lessons
              .where((s) => savedIds.contains(s.id))
              .toList();
          if (items.isEmpty) {
            // An empty tab is a dead end, so the line that explains it stays
            // first and a short list of lessons not opened yet follows it.
            final lang = Localizations.localeOf(context).languageCode;
            final suggested = course.lessons
                .where((s) => !doneIds.contains(s.id))
                .take(4)
                .toList();
            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(context.tr('savedEmpty'), textAlign: TextAlign.center),
                if (suggested.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  Text(
                    context.tr('suggestedForYou'),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  for (final s in suggested)
                    Card(
                      child: ListTile(
                        leading: CircleAvatar(child: Text('${s.index + 1}')),
                        title: Text(s.title(lang)),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/lesson', extra: s),
                      ),
                    ),
                ],
              ],
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (_, i) {
              final s = items[i];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text('${s.index + 1}')),
                  title: Text(
                    s.title(Localizations.localeOf(context).languageCode),
                  ),
                  onTap: () => context.push('/lesson', extra: s),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
