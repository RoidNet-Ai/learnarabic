import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/review/reminder_service.dart';
import '../../core/state/app_state.dart';

/// Opt-in daily study reminder. Off by default; asks for notification
/// permission only when the user turns it on.
class ReminderTile extends ConsumerStatefulWidget {
  const ReminderTile({super.key});

  @override
  ConsumerState<ReminderTile> createState() => _ReminderTileState();
}

class _ReminderTileState extends ConsumerState<ReminderTile> {
  static const _kOn = 'reminder_on';
  static const _kMin = 'reminder_minutes';

  bool get _on => ref.read(prefsProvider).getBool(_kOn) ?? false;
  int get _min => ref.read(prefsProvider).getInt(_kMin) ?? 19 * 60;

  Future<bool> _schedule() => ReminderService.instance.schedule(
    hour: _min ~/ 60,
    minute: _min % 60,
    title: context.tr('reminderNotifTitle'),
    body: context.tr('reminderNotifBody'),
    channelName: context.tr('reminderChannel'),
  );

  Future<void> _toggle(bool on) async {
    final messenger = ScaffoldMessenger.of(context);
    final denied = context.tr('reminderDenied');
    final prefs = ref.read(prefsProvider);
    if (!on) {
      await ReminderService.instance.cancel();
      await prefs.setBool(_kOn, false);
      if (mounted) setState(() {});
      return;
    }
    final ok = await ReminderService.instance.requestPermission();
    if (!ok) {
      messenger.showSnackBar(SnackBar(content: Text(denied)));
      return;
    }
    final set = mounted ? await _schedule() : false;
    await prefs.setBool(_kOn, set);
    if (mounted) setState(() {});
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _min ~/ 60, minute: _min % 60),
    );
    if (t == null) return;
    await ref.read(prefsProvider).setInt(_kMin, t.hour * 60 + t.minute);
    if (_on && mounted) await _schedule();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final hh = (_min ~/ 60).toString().padLeft(2, '0');
    final mm = (_min % 60).toString().padLeft(2, '0');
    return Card(
      child: Column(
        children: [
          SwitchListTile(
            key: const Key('reminder_switch'),
            secondary: const Icon(Icons.notifications_outlined),
            title: Text(context.tr('reminderTitle')),
            subtitle: Text(context.tr('reminderSubtitle')),
            value: _on,
            onChanged: _toggle,
          ),
          if (_on)
            ListTile(
              title: Text(context.tr('reminderTime')),
              trailing: Text('$hh:$mm'),
              onTap: _pickTime,
            ),
        ],
      ),
    );
  }
}
