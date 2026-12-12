# Content rating / age rating answers

App: offline Arabic language course for beginners. No violence, no sexual content, no gambling, no user-generated content, no social features, no location sharing, no web browsing. Contains ads (AdMob) and in-app purchases (Pro subscriptions/lifetime). Target audience: general / 13+ (not designed for children; Families policy not opted in).

- Play IARC questionnaire: answer No to violence/sex/language/gambling/drugs; Yes to ads and digital purchases. Expected rating: Everyone / PEGI 3 equivalent.
- Apple age rating: all content descriptors None; unrestricted web access No; gambling No. Expected 4+.
Record the actual issued ratings here after completing the questionnaires in the consoles: NOT YET RECORDED.

Apple age rating is set through the ASC API by
`.github/workflows/asc_age_rating.yml` (inspect/apply): advertising = Yes
(AdMob), every other boolean No, every content descriptor NONE. The app
targets iPhone and iPad (TARGETED_DEVICE_FAMILY = "1,2"), so 13-inch iPad
screenshots (APP_IPAD_PRO_3GEN_129) are generated in ios_publish alongside
the iPhone set.
