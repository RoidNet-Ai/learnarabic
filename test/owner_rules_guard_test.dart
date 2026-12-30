import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:learnarabic/core/config/app_config.dart';

/// Owner rules guard (contact by market, 2026-12-18; Latin digits,
/// 2026-12-15): no development-services promo or RoidNet branding on
/// home, onboarding or paywall in any language; Arabic UI gets the
/// WhatsApp button only in settings, other languages get support
/// email first with WhatsApp secondary; the phone number is never
/// shown as text; digits are always Latin 0-9.
void main() {
  String read(String path) => File(path).readAsStringSync();

  List<File> libFiles() {
    return Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .toList();
  }

  test('no promo or RoidNet branding on home, onboarding, paywall', () {
    for (final path in [
      'lib/features/home/home_page.dart',
      'lib/features/onboarding/onboarding_page.dart',
      'lib/features/paywall/paywall_page.dart',
    ]) {
      final source = read(path);
      expect(source.contains('customAppPitch'), isFalse, reason: path);
      expect(source.contains('RoidNet'), isFalse, reason: path);
      expect(source.contains('developedBy'), isFalse, reason: path);
      expect(source.contains('getWhatsappUrl'), isFalse, reason: path);
    }
    final strings = read('lib/core/l10n/strings.dart');
    expect(strings.contains('customAppPitch'), isFalse);
  });

  test('contact by market is wired in settings', () {
    final settings = read('lib/features/settings/settings_page.dart');
    // Support email exists, is first for non-Arabic, and actually
    // opens a mailto link through AppConfig.
    expect(settings.contains("context.tr('contactEmail')"), isTrue);
    expect(settings.contains('AppConfig.getSupportEmailUrl()'), isTrue);
    expect(
      settings.indexOf('contactEmail') < settings.indexOf('contactWhatsapp'),
      isTrue,
    );
    expect(settings.contains('if (!isArabic)'), isTrue);
    // WhatsApp goes through the language-aware URL, never a bare
    // number link, and the number is never rendered as text.
    expect(settings.contains('AppConfig.getWhatsappUrl(languageCode)'), isTrue);
    expect(settings.contains('whatsappNumber'), isFalse);
    expect(settings.contains('963'), isFalse);
  });

  test('whatsapp and email urls follow the market rule', () {
    final arabic = Uri.decodeComponent(AppConfig.getWhatsappUrl('ar'));
    expect(arabic, contains('wa.me/963933025098'));
    expect(arabic, contains('خدمات تطوير التطبيقات المخصصة'));
    for (final code in ['en', 'tr']) {
      final url = Uri.decodeComponent(AppConfig.getWhatsappUrl(code));
      expect(url, contains('wa.me/963933025098'), reason: code);
      expect(url, contains('I need help with the'), reason: code);
      expect(url.toLowerCase(), isNot(contains('development')));
      expect(url.toLowerCase(), isNot(contains('custom app')));
    }
    expect(
      AppConfig.getSupportEmailUrl(),
      startsWith('mailto:info@roidnet.com?subject='),
    );
    expect(AppConfig.supportEmail, 'info@roidnet.com');
  });

  test('latin digits only, no turkish number in lib', () {
    final arabicIndic = RegExp(r'[٠-٩۰-۹]');
    for (final file in libFiles()) {
      final source = file.readAsStringSync();
      expect(
        arabicIndic.hasMatch(source),
        isFalse,
        reason: '${file.path} has Arabic-Indic digits',
      );
      expect(
        source.contains('905510185488'),
        isFalse,
        reason: '${file.path} has the Turkish number',
      );
    }
  });
}
