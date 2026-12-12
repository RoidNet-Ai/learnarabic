# App Privacy (Apple) + Data Safety (Play) decision

What the app actually does: offline lessons; AdMob ads (banner/native/interstitial/app-open/rewarded) after UMP consent; RevenueCat purchases; local progress in shared_preferences; local notifications for reminders; TTS on device. No account, no analytics SDK, no crash SDK, no location permission.

## Apple App Privacy answers (to enter in App Store Connect)
Data collected, not linked to identity, NOT used for tracking (no ATT prompt is shown, IDFA is not requested):
- Device ID — Third-Party Advertising, Analytics, App Functionality (AdMob)
- User ID — App Functionality, Analytics (RevenueCat anonymous id)
- Purchase History — App Functionality (RevenueCat)
- Product Interaction — Third-Party Advertising, Analytics (AdMob)
- Coarse Location — Third-Party Advertising, Analytics (IP-derived, AdMob)
- Crash Data / Performance Data — Analytics, App Functionality (AdMob/RevenueCat SDKs)
PrivacyInfo.xcprivacy in ios/Runner declares the same, NSPrivacyTracking=false.
Privacy policy URL: https://roidnet.com/links/app-privacy.html (must mention AdMob advertising ID and RevenueCat; verify page text before submission).
Support URL: https://roidnet.com/ — Marketing URL: https://roidnet.com/

## Play Data Safety
store/data_safety.csv is the import file: collects data, encrypted in transit, no account creation, no deletion mechanism. Declared: User IDs + Purchase history (collected), Approximate location, Diagnostics, App interactions, Device/other IDs (collected+shared for advertising/analytics/fraud prevention). Import it in Play Console (App content > Data safety > Import) and record the date here after import: NOT YET RECORDED.
