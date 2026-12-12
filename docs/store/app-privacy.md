# App Privacy (Apple) + Data Safety (Play) decision

What the app actually does: offline lessons; AdMob ads (banner/native/interstitial/app-open/rewarded) after UMP consent; RevenueCat purchases; local progress in shared_preferences; local notifications for reminders; TTS on device. No account, no analytics SDK, no crash SDK, no location permission.

## Apple App Privacy answers (to enter in App Store Connect)
Data collected, not linked to identity, Device ID used for tracking only with ATT authorization:
- Device ID — Third-Party Advertising, Analytics, App Functionality (AdMob)
- User ID — App Functionality, Analytics (RevenueCat anonymous id)
- Purchase History — App Functionality (RevenueCat)
- Product Interaction — Third-Party Advertising, Analytics (AdMob)
- Coarse Location — Third-Party Advertising, Analytics (IP-derived, AdMob)
- Crash Data / Performance Data — Analytics, App Functionality (AdMob/RevenueCat SDKs)
PrivacyInfo.xcprivacy in ios/Runner declares the same, NSPrivacyTracking=true (ATT-gated).
Privacy policy URL: https://roidnet.com/links/app-privacy.html (must mention AdMob advertising ID and RevenueCat; verify page text before submission).
Support URL: https://roidnet.com/ — Marketing URL: https://roidnet.com/

## Play Data Safety
store/data_safety.csv is the import file: collects data, encrypted in transit, no account creation, no deletion mechanism. Declared: User IDs + Purchase history (collected), Approximate location, Diagnostics, App interactions, Device/other IDs (collected+shared for advertising/analytics/fraud prevention). Import it in Play Console (App content > Data safety > Import) and record the date here after import: NOT YET RECORDED.

## Privacy policy page mismatch (decision)
The shared page https://roidnet.com/links/app-privacy.html is generic and
mentions data collection this app does not do, which risks a Data Safety /
App Privacy mismatch at review. Decision: keep the URL for now (it is the
registered policy for RoidNet apps) but replace it with an app-specific page
or an app section naming exactly: AdMob advertising ID + diagnostics,
RevenueCat anonymous user ID + purchase history, no account, progress on
device only. Until then the declarations above describe the app itself.

## How the App Privacy label gets set (verified 2026-12-12)

Apple exposes no public App Store Connect API for the App Privacy
"nutrition label" (data-usage declarations); it can only be entered in the
App Store Connect web UI. Age rating, by contrast, is API-settable and is
handled by `.github/workflows/asc_age_rating.yml`.

Exact manual entry, once, by the account holder: App Store Connect ->
Apps -> Learn Arabic (com.roidnet.learnarabic, app 6844227987) -> App
Privacy -> Get Started -> "Yes, we collect data" -> add exactly the six
data types listed above with the purposes shown (Device ID also marked
used for tracking, ATT-gated; none linked to identity) -> Save -> Publish.
Until published, submission is blocked with APP_DATA_USAGES_REQUIRED.

## Privacy policy page ownership (verified 2026-12-12)

No repository or credential available to automation controls
roidnet.com hosting, so the shared page cannot be edited from here. Whoever
holds the roidnet.com hosting/CMS access adds either an app section on
/links/app-privacy.html or a dedicated page naming exactly: AdMob
advertising ID + diagnostics, RevenueCat anonymous user ID + purchase
history, no account, progress on device only, contact info@roidnet.com.
The store privacy URL stays https://roidnet.com/links/app-privacy.html
until that page exists; do not point one store at a different URL than the
other.
