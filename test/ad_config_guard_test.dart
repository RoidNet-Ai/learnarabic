import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learnarabic/core/ads/ad_config.dart';

/// Guard (Omar Work audit): empty dart-define ad units must disable the
/// format fail-closed with a clear log/assert, never silently and never
/// with a test-id fallback. CI runs flutter test without ad defines, so
/// every format must report its missing define here.
void main() {
  test('ad_config has the empty-unit guard wired for every format', () {
    final src = File('lib/core/ads/ad_config.dart').readAsStringSync();
    expect(src, contains('_checked'));
    expect(src, contains('missingDefineNames'));
    expect(src, contains('format disabled fail-closed'));
    expect(src, contains('debug assert'));
    for (final name in [
      'AD_BANNER_ANDROID',
      'AD_BANNER_IOS',
      'ADMOB_INTERSTITIAL_ANDROID',
      'ADMOB_INTERSTITIAL_IOS',
      'ADMOB_APPOPEN_ANDROID',
      'ADMOB_APPOPEN_IOS',
      'ADMOB_REWARDED_ANDROID',
      'ADMOB_REWARDED_IOS',
      'ADMOB_NATIVE_ANDROID',
      'ADMOB_NATIVE_IOS',
    ]) {
      expect(src, contains(name), reason: name);
    }
    expect(src, isNot(contains('3940256099942544')));
    final banner =
        File('lib/core/ads/banner_ad_bar.dart').readAsStringSync();
    expect(banner, contains('AdConfig.hasBanner'));
  });

  test('without defines, formats are off and missing names are reported',
      () {
    final isIos = defaultTargetPlatform == TargetPlatform.iOS;
    expect(AdConfig.bannerUnitId, isEmpty);
    expect(AdConfig.hasBanner, isFalse);
    expect(AdConfig.hasInterstitial, isFalse);
    expect(AdConfig.hasAppOpen, isFalse);
    expect(AdConfig.hasRewarded, isFalse);
    expect(AdConfig.hasNative, isFalse);
    expect(AdConfig.isConfigured, isFalse);
    expect(
      AdConfig.missingDefineNames,
      isIos
          ? [
              'AD_BANNER_IOS',
              'ADMOB_INTERSTITIAL_IOS',
              'ADMOB_APPOPEN_IOS',
              'ADMOB_REWARDED_IOS',
              'ADMOB_NATIVE_IOS',
            ]
          : [
              'AD_BANNER_ANDROID',
              'ADMOB_INTERSTITIAL_ANDROID',
              'ADMOB_APPOPEN_ANDROID',
              'ADMOB_REWARDED_ANDROID',
              'ADMOB_NATIVE_ANDROID',
            ],
    );
    expect(AdConfig.logMissingUnits, returnsNormally);
  });
}
