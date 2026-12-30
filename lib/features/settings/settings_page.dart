import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../core/billing/billing.dart';
import '../../core/l10n/strings.dart';
import '../paywall/paywall_page.dart';
import '../../core/state/app_state.dart';
import 'reminder_tile.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // No handler available; ignore.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(progressProvider);
    final billing = ref.watch(billingProvider);
    final languageCode = Localizations.localeOf(context).languageCode;
    final isArabic = languageCode == 'ar';
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('settingsTitle'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const ReminderTile(),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.brightness_6_outlined),
                  title: Text(context.tr('settingsTheme')),
                  // Wrap of chips: the segmented control broke 'System'
                  // mid-word (Syste/m) on narrow screens.
                  subtitle: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (code, label, icon) in [
                        (
                          'system',
                          context.tr('themeSystem'),
                          Icons.brightness_auto_outlined,
                        ),
                        (
                          'light',
                          context.tr('themeLight'),
                          Icons.light_mode_outlined,
                        ),
                        (
                          'dark',
                          context.tr('themeDark'),
                          Icons.dark_mode_outlined,
                        ),
                      ])
                        ChoiceChip(
                          avatar: Icon(icon, size: 18),
                          label: Text(label, softWrap: false),
                          selected: progress.themeCode == code,
                          onSelected: (_) => ref
                              .read(progressProvider.notifier)
                              .setTheme(code),
                        ),
                    ],
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(context.tr('settingsLanguage')),
                  subtitle: DropdownButton<String>(
                    value: progress.localeCode,
                    isExpanded: true,
                    underline: const SizedBox.shrink(),
                    items: [
                      DropdownMenuItem(
                        value: 'system',
                        child: Text(context.tr('langSystem')),
                      ),
                      const DropdownMenuItem(
                        value: 'en',
                        child: Text('English'),
                      ),
                      const DropdownMenuItem(
                        value: 'ar',
                        child: Text('العربية'),
                      ),
                      DropdownMenuItem(
                        value: 'tr',
                        child: Text(context.tr('langTr')),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        ref.read(progressProvider.notifier).setLocale(v);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.share_outlined),
                  title: Text(context.tr('settingsShare')),
                  onTap: () {
                    // iPad needs an anchor rect or the share sheet crashes.
                    final box = context.findRenderObject() as RenderBox?;
                    final origin = box == null
                        ? null
                        : box.localToGlobal(Offset.zero) & box.size;
                    SharePlus.instance.share(
                      ShareParams(
                        text: AppConfig.playStoreUrl,
                        sharePositionOrigin: origin,
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.star_outline),
                  title: Text(context.tr('settingsRate')),
                  onTap: () async {
                    try {
                      final r = InAppReview.instance;
                      if (await r.isAvailable()) {
                        await r.requestReview();
                      } else {
                        await r.openStoreListing(
                          appStoreId: AppConfig.appStoreId,
                          microsoftStoreId: '',
                        );
                      }
                    } catch (_) {
                      // Store not available yet.
                    }
                  },
                ),
                if (billing.configured) ...[
                  ListTile(
                    leading: const Icon(Icons.workspace_premium_outlined),
                    title: Text(
                      billing.pro
                          ? context.tr('proActive')
                          : context.tr('proUpgrade'),
                    ),
                    onTap: billing.pro
                        ? null
                        : () => context.push(
                            '/paywall',
                            extra: const PaywallArgs(),
                          ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.restore),
                    title: Text(context.tr('restorePurchases')),
                    onTap: () => ref.read(billingProvider.notifier).restore(),
                  ),
                ],
                ListTile(
                  leading: const Icon(Icons.verified_user_outlined),
                  title: Text(context.tr('settingsAbout')),
                  onTap: () => context.push('/disclaimer'),
                ),
                ListTile(
                  leading: const Icon(Icons.lock_outline),
                  title: Text(context.tr('settingsPrivacy')),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text(ctx.tr('settingsPrivacy')),
                      content: Text(ctx.tr('settingsPrivacyBody')),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text(ctx.tr('ok')),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.public),
                  title: Text(context.tr('website')),
                  onTap: () => _openUrl(AppConfig.website),
                ),
                // Contact by market (owner rule, 2026-12-18): Arabic UI
                // gets the WhatsApp button only; other languages get
                // support email first, WhatsApp secondary. The number
                // is never shown as text.
                if (!isArabic)
                  ListTile(
                    leading: const Icon(Icons.mail_outline),
                    title: Text(context.tr('contactEmail')),
                    onTap: () => _openUrl(AppConfig.getSupportEmailUrl()),
                  ),
                ListTile(
                  leading: const Icon(Icons.chat_outlined),
                  title: Text(context.tr('contactWhatsapp')),
                  onTap: () => _openUrl(AppConfig.getWhatsappUrl(languageCode)),
                ),
                ListTile(
                  leading: const Icon(Icons.delete_forever_outlined),
                  title: Text(context.tr('settingsReset')),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      content: Text(ctx.tr('settingsResetConfirm')),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text(ctx.tr('cancel')),
                        ),
                        FilledButton(
                          onPressed: () async {
                            Navigator.pop(ctx);
                            await ref
                                .read(progressProvider.notifier)
                                .resetAll();
                            if (context.mounted) context.go('/onboarding');
                          },
                          child: Text(ctx.tr('settingsResetYes')),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              context.tr('developedBy'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
