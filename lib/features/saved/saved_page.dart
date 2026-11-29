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
    final savedIds = ref.watch(progressProvider).savedIds;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('tabSaved'))),
      body: courseAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (course) {
          final items =
              course.lessons.where((s) => savedIds.contains(s.id)).toList();
          if (items.isEmpty) {
            return Center(
                child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(context.tr('savedEmpty'),
                  textAlign: TextAlign.center),
            ));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            itemBuilder: (_, i) {
              final s = items[i];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text('${s.index + 1}')),
                  title: Text(s.title(Localizations.localeOf(context).languageCode)),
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
