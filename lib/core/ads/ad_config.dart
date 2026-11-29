import 'package:flutter/foundation.dart';

/// AdMob IDs. Real IDs are used in release builds only when supplied at build time;
/// otherwise Google's official test IDs are used so nothing counts as real
/// impressions. Only the Banner format is used.
class AdConfig {
  AdConfig._();

  // Google's public test banner unit IDs.
  static const String _testBannerAndroid =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _testBannerIos = 'ca-app-pub-3940256099942544/2934735716';

  // Production banner unit IDs are passed at build time:
  // --dart-define=AD_BANNER_ANDROID=... --dart-define=AD_BANNER_IOS=...
  // Without them the test units are used.
  static const String _prodBannerAndroid =
      String.fromEnvironment('AD_BANNER_ANDROID');
  static const String _prodBannerIos = String.fromEnvironment('AD_BANNER_IOS');

  /// Set once the consent flow allows ads and the SDK is initialised.
  static final ValueNotifier<bool> adsReady = ValueNotifier<bool>(false);

  static bool get _ios => defaultTargetPlatform == TargetPlatform.iOS;

  static String get bannerUnitId {
    final prod = _ios ? _prodBannerIos : _prodBannerAndroid;
    if (kReleaseMode && prod.isNotEmpty) return prod;
    return _ios ? _testBannerIos : _testBannerAndroid;
  }
}
