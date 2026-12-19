import 'package:flutter/foundation.dart';

/// AdMob IDs. Real IDs are used in release builds only when supplied at build time;
/// otherwise Google's official test IDs are used so nothing counts as real
/// impressions. Only the Banner format is used.
class AdConfig {
  AdConfig._();

  // Production banner unit IDs are passed at build time:
  // --dart-define=AD_BANNER_ANDROID=... --dart-define=AD_BANNER_IOS=...
  // Without them the test units are used.
  static const String _prodBannerAndroid = String.fromEnvironment(
    'AD_BANNER_ANDROID',
  );
  static const String _prodBannerIos = String.fromEnvironment('AD_BANNER_IOS');

  /// Set once the consent flow allows ads and the SDK is initialised.
  static final ValueNotifier<bool> adsReady = ValueNotifier<bool>(false);

  static bool get _ios => defaultTargetPlatform == TargetPlatform.iOS;

  static String get bannerUnitId {
    final prod = _ios ? _prodBannerIos : _prodBannerAndroid;
    if (prod.isNotEmpty) return prod;
    // Release without a production id: format off, never test ads.
    return kReleaseMode ? '' : (_testBannerIos);
  }

  // Interstitial, app open and rewarded: real ids from CI secrets via
  // dart-define; debug builds use Google's test units; empty = format off.
  static const String _prodInterAndroid = String.fromEnvironment(
    'ADMOB_INTERSTITIAL_ANDROID',
  );
  static const String _prodInterIos = String.fromEnvironment(
    'ADMOB_INTERSTITIAL_IOS',
  );
  static const String _prodAppopenAndroid = String.fromEnvironment(
    'ADMOB_APPOPEN_ANDROID',
  );
  static const String _prodAppopenIos = String.fromEnvironment(
    'ADMOB_APPOPEN_IOS',
  );
  static const String _prodRewardedAndroid = String.fromEnvironment(
    'ADMOB_REWARDED_ANDROID',
  );
  static const String _prodRewardedIos = String.fromEnvironment(
    'ADMOB_REWARDED_IOS',
  );

  static String get interstitialUnitId {
    final prod = _ios ? _prodInterIos : _prodInterAndroid;
    if (prod.isNotEmpty) return prod;
    return kReleaseMode ? '' : (_testInterIos);
  }

  static String get appOpenUnitId {
    final prod = _ios ? _prodAppopenIos : _prodAppopenAndroid;
    if (prod.isNotEmpty) return prod;
    return kReleaseMode ? '' : (_testAppopenIos);
  }

  static String get rewardedUnitId {
    final prod = _ios ? _prodRewardedIos : _prodRewardedAndroid;
    if (prod.isNotEmpty) return prod;
    return kReleaseMode ? '' : (_testRewardedIos);
  }

  static bool get hasInterstitial => interstitialUnitId.isNotEmpty;
  static bool get hasAppOpen => appOpenUnitId.isNotEmpty;
  static bool get hasRewarded => rewardedUnitId.isNotEmpty;

  // Native (quiz page, below the options): real ids from CI secrets via
  // dart-define; debug builds use Google's test units; empty = format off.
  static const String _prodNativeAndroid = String.fromEnvironment(
    'ADMOB_NATIVE_ANDROID',
  );
  static const String _prodNativeIos = String.fromEnvironment(
    'ADMOB_NATIVE_IOS',
  );

  static String get nativeUnitId {
    final prod = _ios ? _prodNativeIos : _prodNativeAndroid;
    if (prod.isNotEmpty) return prod;
    return kReleaseMode ? '' : (_testNativeIos);
  }

  static bool get hasNative => nativeUnitId.isNotEmpty;

  /// True only when a real unit id is configured for this build.
  /// No test id is ever used as a fallback: without a real unit the app
  /// shows no ads at all.
  static bool get isConfigured => bannerUnitId.isNotEmpty;
}
