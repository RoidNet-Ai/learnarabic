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

  // Monetization: AdMob banner + RevenueCat Pro.
  // Free: first 10 lessons (unit 1). Pro: all lessons.
  static const bool adsEnabled = true;
  static const int freeLessons = 10;

  // Links (all external links carry UTM tracking).
  static const String website =
      'https://roidnet.com/?utm_source=$packageSuffix';
  static const String whatsapp =
      'https://wa.me/905417121571?utm_source=$packageSuffix';
  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=$packageName&utm_source=$packageSuffix';

  // Brand color (seed for the Material 3 scheme): energetic orange,
  // paired with blue accents in the theme.
  static const int seedColorValue = 0xFF6A1B9A;
  static const int accentColorValue = 0xFFB8860B;
}
