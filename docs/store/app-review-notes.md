# App Review Notes (Apple)

Standing rule (Muhammad, 2026-12-13): always fill App Review Notes proactively
for every Apple submission — purpose, audience, how to access features and paid
content, external services, regional differences, and what each
IAP/subscription unlocks — so Apple does not repeatedly request a video or
explanation under Guideline 2.1.

Applied via `tools/ios/asc_review_notes.py` (workflow `asc_review_notes.yml`),
which PATCHes `appStoreReviewDetails.notes` for the current iOS version and
re-reads it. If Apple rejects the edit while a version is waiting for review,
paste the text below into App Store Connect > version > App Review Information
> Notes at the next submission.

## Notes text

Hello App Review team,

Purpose and audience: Learn Arabic: Alphabet to Talk teaches Arabic from the alphabet to everyday conversation for adult beginners (English, Arabic, and Turkish speakers). The course has 60 lessons in 5 units (script, basics, grammar, daily life, and clearly labeled Egyptian/Gulf/Levantine dialect lessons), 720 phrases, 480 quiz questions, and a short dialogue in every lesson, with matching, fill-in-the-blank, word-order, listening, and writing practice.

Access: No account, login, or demo credentials are required. All lesson content is bundled in the app and works offline. Interface languages are English, Arabic, and Turkish (changeable in Settings). Pronunciation uses the device's installed Arabic text-to-speech voice; if no Arabic voice is installed, the app shows an explanatory message and transliteration instead of playing audio.

Free vs paid content: 22 of the 60 lessons are free (the first ~35% of every unit, 176 questions) and open immediately. Locked lessons show a lock icon; tapping one offers (a) watching one rewarded ad to open that single lesson (maximum 3 ad-unlocked lessons per day; the final lesson cannot be ad-unlocked), or (b) the Pro paywall. The paywall is also reachable from the Pro entry on the home screen and in Settings.

Products (all submitted with this version; every product grants the same Pro entitlement, unlocking all 60 lessons and removing all ads):
- com.roidnet.learnarabic.pro_weekly, pro_monthly, pro_yearly, pro_yrdisc: auto-renewable subscriptions (weekly/monthly/yearly; pro_yrdisc is a discounted yearly welcome offer).
- com.roidnet.learnarabic.pro_lifetime and pro_lifetime_discount: one-time non-consumable lifetime purchases (the discount variant is the welcome offer).
Restore Purchases is available on the paywall.

External services: Google AdMob (banner, interstitial, app-open, rewarded, and native ads shown to free users only; Pro users see no ads), RevenueCat for subscription and entitlement management, and on-device text-to-speech. There is no user-generated content, no chat, and no location use.

Regional differences: none. The same content and features are available in all territories; dialect lessons are labeled by dialect and compared with Modern Standard Arabic. Prices are localized by the App Store.

Thank you.
