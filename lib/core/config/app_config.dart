import '../ads/ad_config.dart';

/// Central app configuration. All app-wide values flow through here;
/// nothing is hardcoded in widgets.
class AppConfig {
  AppConfig._();

  // Identity
  static const String packageName = 'com.roidnet.learnarabic';
  static const String packageSuffix = 'learnarabic';
  static const String appName = 'Learn Arabic';
  static const String appNameAr = 'تعلم العربية';
  static const String storeTitle = 'Learn Arabic from Zero';
  static const String developerName = 'RoidNet';

  // Monetization: AdMob ads + RevenueCat Pro.
  // RoidNet free-content rule (per section, Muhammad 2026-12-12): in every
  // unit, 35% of the lessons are free, capped at 100 open questions per
  // unit, whichever limit comes first; then the paywall, or one rewarded
  // ad opens one lesson. Units here: script 4/10, basics 4/10, grammar 5/15,
  // daily 5/15, dialect 4/10 free lessons = 22 of 60 (176 of 480 questions).
  // Pro: all lessons, no ads.
  static bool get adsEnabled => AdConfig.isConfigured;
  static const int freePercent = 35;
  static const int freeQuestionCapPerUnit = 100;

  /// Free lessons in a unit of [unitLessons] lessons with
  /// [questionsPerLesson] quiz questions each (dgsprep rounding formula,
  /// then the per-unit question cap).
  static int freeCountFor(int unitLessons, int questionsPerLesson) {
    if (unitLessons <= 0) return 0;
    var free = (unitLessons * freePercent + 50) ~/ 100;
    if (free < 1) free = 1;
    if (questionsPerLesson > 0) {
      final cap = freeQuestionCapPerUnit ~/ questionsPerLesson;
      if (free > cap) free = cap;
    }
    return free > unitLessons ? unitLessons : free;
  }

  /// Total free lessons across the current course, for paywall copy.
  static const int freeLessons = 22;

  // Numeric App Store id (filled from App Store Connect; empty = unknown).
  static const String appStoreId = '6844227987';

  // Links (all external links carry UTM tracking).
  static const String website =
      'https://roidnet.com/?utm_source=$packageSuffix';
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

  /// Contact by market (owner rule, 2026-12-18): the Arabic UI gets a
  /// WhatsApp button with the development-services message; every other
  /// UI language gets support email first and WhatsApp only as a
  /// secondary app-support channel, never selling development services.
  /// The number itself is never shown as text in the UI.
  static String getWhatsappUrl(String languageCode) {
    final isArabic = languageCode == 'ar';
    final message = isArabic
        ? 'السلام عليكم، أنا قادم من تطبيق ($appNameAr) وأرغب في الاستفسار عن خدمات تطوير التطبيقات المخصصة.'
        : 'Hello, I need help with the ($appName) app.';
    return 'https://wa.me/${whatsappNumber.replaceAll('+', '').replaceAll(' ', '')}?text=${Uri.encodeComponent(message)}';
  }

  /// Support email link for the non-Arabic UI (primary contact there).
  static String getSupportEmailUrl() {
    final subject = Uri.encodeComponent('$appName support');
    return 'mailto:$supportEmail?subject=$subject';
  }
}
