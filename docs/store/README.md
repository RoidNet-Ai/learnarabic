# Store readiness — Learn Arabic (com.roidnet.learnarabic)

Version in repo: 1.1.0+19. Locales: en-US, ar (Play) / ar-SA (Apple), tr-TR (Play) / tr (Apple).
Category: Education. Tags: arabic, language learning, alphabet, grammar, phrases, offline, quiz, beginners.

## Products (must match code, Play, Apple, RevenueCat exactly)
| Product id | Type | Play | Apple | RevenueCat |
|---|---|---|---|---|
| com.roidnet.learnarabic.pro_monthly | subscription ONE_MONTH / base plan monthly | ACTIVE | subscription | default $rc_monthly |
| com.roidnet.learnarabic.pro_yearly | subscription ONE_YEAR / yearly | ACTIVE | subscription | default $rc_annual |
| com.roidnet.learnarabic.pro_yrdisc | subscription ONE_YEAR / yearly (welcome) | ACTIVE | subscription | welcome $rc_annual |
| com.roidnet.learnarabic.pro_lifetime | one-time / non-consumable | ACTIVE | IAP | default $rc_lifetime |
| com.roidnet.learnarabic.pro_lifetime_discount | one-time / non-consumable (welcome) | ACTIVE | IAP | welcome $rc_lifetime |
Entitlement: `pro`. Offerings: `default` (current), `welcome`. US Play prices: 6.99 / 39.99 / 26.99 / 79.99 / 52.99 (docs/price-table.md).
Code: lib/core/billing/billing.dart (BillingConfig), paywall matches by product-id contains.

## Monetization rule
Free = 35% of every unit, capped at 100 open questions per unit, whichever first. Here script 4/10, basics 4/10, grammar 5/15, daily 5/15, dialect 4/10 = 22 of 60 lessons free with 176 quiz questions; then paywall, or one rewarded ad opens one lesson for the day (max 3/day, last lesson never). Content: 720 items, 648 unique Arabic items, 480 quiz questions, 240 dialogue lines. Ads: banner, native, interstitial, app open, rewarded (AdMob, UMP consent first; Pro removes ads).

## Assets
Play: fastlane/metadata/android/{en-US,ar,tr-TR} title/short/full/changelog, featureGraphic 1024x500, 8 phone screenshots 1080x1920, icon 512x512.
Apple: fastlane/metadata/ios/{en-US,ar-SA,tr} name/subtitle/keywords/promo/description/release notes/URLs; screenshots generated in-workflow from store/frames/apple/{en,ar,tr} (8 per locale) to APP_IPHONE_67 1320x2868 by tools/ios/make_screenshots.py. iPad: device family includes iPad; add 13-inch screenshots before submission or restrict to iPhone (decision pending, see app-privacy.md).

## Workflows
- play_state.yml / admob_state.yml: read-only state checks.
- ios_publish.yml: manual only, dry_run input, never submits for review.
- asc_iap_state.yml: inspect (default) or apply product alignment, never submits.
- play_listings.yml / play_images.yml / play_discount.yml: live Play writes, require confirm=true input.
- send_apk.yml / android_release.yml (send_telegram): APK to Telegram for testing.
Nothing submits for review or publishes to production without Muhammad testing the APK first.
