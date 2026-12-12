/// Central app configuration. All app-wide values flow through here;
/// nothing is hardcoded in widgets.
class AppConfig {
  AppConfig._();

  // Identity
  static const String packageName = 'com.roidnet.learnarabic';
  static const String packageSuffix = 'learnarabic';
  static const String appName = 'Learn Arabic';
  static const String storeTitle = 'Learn Arabic from Zero';
  static const String developerName = 'RoidNet';

  // Monetization: AdMob ads + RevenueCat Pro.
  // RoidNet free-content rule: 35% free, capped at 100 questions, whichever
  // limit comes first; then the paywall, or one rewarded ad opens one lesson.
  // Here: 11 of 31 lessons free (35% rounded: (31*35+50)~/100, the dgsprep
  // freeCountFor formula) holding 33 quiz questions (within the 100 cap).
  // Pro: all lessons, no ads.
  static const bool adsEnabled = true;
  static const int freeLessons = 11;

  // Numeric App Store id (filled from App Store Connect; empty = unknown).
  static const String appStoreId = '6844227987';

  // Links (all external links carry UTM tracking).
  static const String website =
      'https://roidnet.com/?utm_source=$packageSuffix';
  static const String whatsapp =
      'https://wa.me/963933025098?utm_source=$packageSuffix';
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=$packageName&utm_source=$packageSuffix';

  // Brand color (seed for the Material 3 scheme): energetic orange,
  // paired with blue accents in the theme.
  static const int seedColorValue = 0xFF6A1B9A;
  static const int accentColorValue = 0xFFB8860B;

  // Standard RoidNet settings/contact config (skills: roidnet-standards)
  static const bool isReligiousApp = false;
  static const String feedbackCollection = 'feedback';
  static String get privacyPolicyUrl =>
      'https://roidnet.com/links/app-privacy.html?utm_source=$packageSuffix';
  static String get termsOfUseUrl =>
      'https://roidnet.com/links/app-terms.html?utm_source=$packageSuffix';
  static String get iqraUrl =>
      'https://roidnet.com/links/iqra.html?utm_source=$packageSuffix';
  static String get ourAppsUrl =>
      'https://roidnet.com/links/apps.html?utm_source=$packageSuffix';
  static String get whatsappChannelUrl =>
      'https://roidnet.com/l/wa-channel/?utm_source=$packageSuffix';
  static const String roidnetUrl = 'https://roidnet.com/';
  static const String supportEmail = 'info@roidnet.com';
  static const String whatsappNumber = '+963933025098';
  static const String contactPhone = '+963 933 025 098';
  static String getWhatsappUrl(String languageCode) {
    final isArabic = languageCode == 'ar';
    final waName = appName;
    final message = isArabic
        ? 'السلام عليكم، أنا قادم من تطبيق ($waName) وأرغب في الاستفسار عن خدمات تطوير التطبيقات مخصصة.'
        : 'Hello, I am coming from ($waName) app and I want to inquire about custom app development services.';
    return 'https://wa.me/${whatsappNumber.replaceAll('+', '').replaceAll(' ', '')}?text=${Uri.encodeComponent(message)}';
  }
}
