import 'package:material_ui/material_ui.dart';

/// String table. All user-facing text goes through here so a locale
/// can be added later by adding one more map.
class Strings {
  Strings(this.code);
  final String code;

  static Strings of(BuildContext context) =>
      Strings(Localizations.localeOf(context).languageCode);

  String t(String key, [Map<String, String> args = const {}]) {
    var value =
        (_table[code] ?? _table['en']!)[key] ?? _table['en']![key] ?? key;
    args.forEach((k, v) {
      final formMap = code == 'ar' ? _arCountForms[key] : null;
      final forms = formMap == null ? null : formMap[k];
      final n = forms == null ? null : int.tryParse(v);
      if (forms != null && n != null) {
        var f = n == 1
            ? forms[0]
            : n == 2
            ? forms[1]
            : (n >= 3 && n <= 10)
            ? forms[2]
            : forms[3];
        if (n == 2 && forms.length > 4 && _arObliqueContext(value, '{$k}')) {
          f = forms[4];
        }
        value = value.replaceAll('{$k}', f.replaceAll('N', '$n'));
      } else {
        value = value.replaceAll('{$k}', v);
      }
    });
    return value;
  }

  /// Arabic prepositions and construct (idafa) heads that put a following
  /// dual into the oblique form (في يومين / سلسلة يومين / مراجعة سؤالين,
  /// not يومان/سؤالان).
  static const Set<String> _arPrepositions = {
    'في', 'من', 'إلى', 'الى', 'على', 'عن', 'ب', 'ل', 'خلال', 'نحو', 'مع',
    'حتى', 'مذ', 'منذ', 'بعد', 'قبل', 'بين', 'لدى', 'ضمن',
    // construct (idafa) heads also govern the genitive: سلسلة يومين
    'سلسلة', 'مراجعة',
  };

  /// True when [placeholder] in [value] directly follows an Arabic
  /// preposition, so a dual count form must use its oblique variant.
  static bool _arObliqueContext(String value, String placeholder) {
    final i = value.indexOf(placeholder);
    if (i <= 0) return false;
    final before = value.substring(0, i).trimRight();
    final sp = before.lastIndexOf(' ');
    var word = sp < 0 ? before : before.substring(sp + 1);
    // Strip attached punctuation (e.g. 'سلسلة:' before the placeholder).
    word = word.replaceAll(RegExp(r'[:،.!؟?;]+$'), '');
    return _arPrepositions.contains(word);
  }

  /// Arabic count phrases per key+arg: [one, two, few (3-10), many (11+),
  /// oblique two].
  static const Map<String, Map<String, List<String>>> _arCountForms = {
    'streakDays': {
      'n': [
        'يوم واحد متتالٍ',
        'يومان متتاليان',
        'N أيام متتالية',
        'N يومًا متتاليًا',
        'يومين متتاليين',
      ],
    },
    'homeLessonsDone': {'done': lesson, 'total': lesson},
    'homeOfBank': {'total': lesson},
    'reviewCardTitle': {'n': question},
    'quizResult': {'n': answer},
  };
  static const List<String> lesson = [
    'درس واحد',
    'درسان',
    'N دروس',
    'N درسًا',
    'درسين',
  ];
  static const List<String> question = [
    'سؤال واحد',
    'سؤالان',
    'N أسئلة',
    'N سؤالًا',
    'سؤالين',
  ];
  static const List<String> answer = [
    'إجابة واحدة',
    'إجابتان',
    'N إجابات',
    'N إجابة',
    'إجابتين',
  ];

  /// The whole table, for the shared locale-completeness guard.
  /// Test-facing only; nothing in the app reads it.
  static Map<String, Map<String, String>> get debugTables => _table;

  static const Map<String, Map<String, String>> _table = {
    'en': {
      'appName': 'Learn Arabic',
      'tabHome': 'Lessons',
      'tabSaved': 'Saved',
      'tabSettings': 'Settings',
      'pressBackAgain': 'Press back again to exit',
      'back': 'Back',
      'continue': 'Continue',
      'cancel': 'Cancel',
      'close': 'Close',
      'ok': 'OK',
      'retry': 'Retry',
      // onboarding
      'welcomeTitle': 'Learn Arabic step by step',
      'welcomeSub': '{n} offline lessons: the alphabet and writing first, then everyday phrases, core grammar, daily life and Egyptian, Gulf and Levantine speech.',
      'welcomeB1': 'The full alphabet and letter writing in 10 short lessons',
      'welcomeB2': 'Every phrase in Arabic script with transliteration',
      'welcomeB3':
          'Dialogue, varied practice and an 8-question quiz in every lesson',
      'onboardingDone': 'Start learning',
      'settingsLanguage': 'Language',
      'langTr': 'Türkçe',
      'langSystem': 'Auto',
      // home
      'homeGreeting': 'What will you learn today?',
      'homeContinue': 'Continue learning',
      'homeLessonsDone': '{done} of {total} lessons done',
      'homeOfBank': '{total} lessons from the alphabet to everyday Arabic',
      'lessonDone': 'Done',
      'quizScore': 'Quiz: {n}/8',
      'quizStart': 'Lesson quiz',
      'dialogueTitle': 'Dialogue',
      'practiceStart': 'Practice exercises',
      'practiceTitle': 'Practice',
      'exMatch': 'Match each Arabic word with its meaning',
      'exFill': 'Complete the sentence',
      'exOrder': 'Put the words in order',
      'exListen': 'Listen and choose the meaning',
      'exWrite': 'Write the Arabic word for: {n}',
      'exCheck': 'Check',
      'exCorrect': 'Correct!',
      'exWrong': 'Not quite. The answer is: {n}',
      'exDone': 'Practice done: {c} of {t} correct',
      'exTapWord': 'Tap a word, then its meaning',
      'lessonN': 'Lesson {n}',
      'streakDays': '{n} day streak',
      'phrasesTitle': 'Phrases',
      'pronShow': 'Show pronunciation',
      'pronHide': 'Hide pronunciation',
      'grammarTitle': 'Grammar tip',
      'nextLesson': 'Next lesson',
      'lessonComplete': 'Well done! Lesson complete',
      'markDone': 'Mark lesson as done',
      'quizResult': 'You got {n} of 8',
      'quizRetry': 'Try again',
      'quizGood': 'Great! You know this lesson well',
      'quizTry': 'Read the lesson again and retry',
      'lockedTitle': 'Pro lesson',
      'lockedBody': 'The first part of every unit is free ({free} of {total} lessons). Unlock all {total} lessons with Pro.',
      'viewPro': 'Unlock all lessons',
      'watchAdUnlock': 'Watch an ad to open this lesson today',
      'adBonusUsed':
          'The daily bonus is used up. It comes back after midnight.',
      'freeTag': 'Free',
      // saved
      'savedEmpty': 'No saved lessons yet. Tap the bookmark on any lesson to keep it here.',
      'suggestedForYou': 'Start with these',
      'reviewTitle': 'Review missed questions',
      'reviewCardTitle': 'Review: {n} due today',
      'answersNone': 'No answers recorded yet. Take a lesson quiz to start.',
      'answersTally':
          '{c} of {t} quiz answers correct so far (on this device only).',
      'reviewStart': 'Review {n} due today',
      'reviewNote': 'Missed questions come back after 1, 2, 4, 8 and 16 days. This is a study aid, not a prediction of any result.',
      'missedList': 'Missed questions ({n})',
      'missedEmpty': 'Nothing missed yet.',
      'reviewDone': 'Review done: {c} of {t} correct',
      'reminderTitle': 'Daily reminder',
      'reminderSubtitle':
          'Optional. Asks for notification permission when you turn it on.',
      'reminderTime': 'Reminder time',
      'reminderNotifTitle': 'Time to study',
      'reminderNotifBody': 'A short lesson and your due review are waiting.',
      'reminderChannel': 'Study reminders',
      'reminderDenied':
          'Notifications are not allowed, so the reminder stays off.',
      // disclaimer
      'disclaimerTitle': 'Before we start',
      'adLabel': 'Ad',
      'listen': 'Listen',
      'ttsUnavailable': 'No Arabic voice found on this device. Install an Arabic text-to-speech voice in the system settings to hear pronunciation.',
      'disclaimerBody': 'This app teaches Modern Standard Arabic to English speakers with 60 original lessons written for RoidNet. Every lesson has Arabic phrases with short vowels, a Latin transliteration and a meaning, a short dialogue, varied practice exercises, a grammar note and an 8-question quiz. App screens and lesson text are in English, Arabic and Turkish.\n\nThe speaker button reads phrases with the device Arabic text-to-speech voice, which can mispronounce words; transliteration is only an aid. Listen to native speakers every day and practice speaking out loud. The dialect section gives short notes on Egyptian, Gulf and Levantine speech; spoken dialects vary a lot between regions.\n\nQuiz results are for self-assessment only. The app is not affiliated with any exam body.\n\nThe Arabic interface text has not been reviewed by an independent native Arabic reviewer.',
      'disclaimerAccept': 'I understand',
      // settings
      'settingsTitle': 'Settings',
      'settingsTheme': 'Theme',
      'themeSystem': 'System',
      'themeLight': 'Light',
      'themeDark': 'Dark',
      'settingsAbout': 'About this course',
      'settingsRate': 'Rate the app',
      'settingsShare': 'Share the app',
      'settingsPrivacy': 'Privacy',
      'settingsPrivacyBody': 'The app shows ads (Google AdMob), which may use your device advertising ID, and offers optional Pro purchases handled by the store; any purchase removes all ads. Lessons work offline; ads and purchases need a connection. Your progress, streak and saved lessons stay on this device only. No account is needed.',
      'settingsReset': 'Reset everything',
      'settingsResetConfirm': 'This clears your progress, streak, saved lessons and settings on this device. Continue?',
      'settingsResetYes': 'Reset',
      'developedBy': 'Developed by RoidNet',
      'website': 'Website',
      'contactWhatsapp': 'Contact us on WhatsApp',
      // paywall
      'paywallTitle': 'Unlock all 60 lessons',
      'paywallLimitTitle': 'Free lessons finished',
      'pwColFree': 'Free',
      'pwColPro': 'Pro',
      'pwRowLessons': 'Lessons',
      'pwLFree': '{n} free lessons',
      'pwLPro': 'All',
      'pwRowAds': 'Ads',
      'pwAFree': 'Shown',
      'pwAPro': 'All removed',
      'paywallResultTitle': 'Keep your streak going',
      'paywallSub': 'Pro opens all 60 lessons, dialogues, practice and quizzes. Choose a subscription or a one-time purchase.',
      'welcomeOffer': 'Welcome offer for new learners',
      'plansUnavailable': 'Plans are unavailable right now. Check your connection and try again.',
      'planRenewsMonthly': 'Renews every month until you cancel',
      'perMonth': 'About {price} per month, renews every year until you cancel',
      'planLifetimeNote': 'One payment, forever',
      'legalSub': 'Monthly and yearly plans renew automatically at the price shown by the store until you cancel. Payment is charged to your store account. Manage or cancel any time in your store account settings, at least 24 hours before the renewal date.',
      'legalOneOff':
          'The lifetime option is a one-time purchase with no renewal.',
      'ctaContinue': 'Continue',
      'purchaseFailed': 'Purchase did not complete. You were not charged.',
      'restorePurchases': 'Restore purchases',
      'proActive': 'Pro is active. Happy learning!',
      'proUpgrade': 'Upgrade to Pro',
      'sampleTag': 'Free',
      'customAppPitch':
          'Pro opens all 60 lessons and quizzes and removes all ads.',
      'plan_monthly': 'Monthly',
      'plan_yearly': 'Yearly',
      'plan_lifetime': 'Lifetime',
      'plan_pro_monthly': 'Monthly',
      'plan_pro_yearly': 'Yearly',
      'plan_pro_lifetime': 'Lifetime',
      'plan_pro_yrdisc': 'Yearly (welcome)',
      'plan_pro_lifetime_discount': 'Lifetime (welcome)',
      'privacyPolicy': 'Privacy Policy',
      'termsOfUse': 'Terms of Use',
    },
    'ar': {
      'appName': 'تعلم العربية',
      'tabHome': 'الدروس',
      'tabSaved': 'المحفوظة',
      'tabSettings': 'الإعدادات',
      'pressBackAgain': 'اضغط رجوع مرة أخرى للخروج',
      'back': 'رجوع',
      'continue': 'متابعة',
      'cancel': 'إلغاء',
      'close': 'إغلاق',
      'ok': 'حسنًا',
      'retry': 'إعادة المحاولة',
      'welcomeTitle': 'تعلّم العربية خطوة بخطوة',
      'welcomeSub': '{n} درسًا دون إنترنت: الحروف والكتابة أولًا، ثم عبارات يومية وقواعد أساسية وحياة يومية ولهجات مصرية وخليجية وشامية.',
      'welcomeB1': 'الحروف كلها وكتابتها في 10 دروس قصيرة',
      'welcomeB2': 'كل عبارة بالخط العربي مع النقل الحرفي',
      'welcomeB3': 'حوار وتمارين متنوعة واختبار من 8 أسئلة في كل درس',
      'onboardingDone': 'ابدأ التعلّم',
      'settingsLanguage': 'اللغة',
      'langTr': 'التركية',
      'langSystem': 'تلقائي',
      'homeGreeting': 'ماذا ستتعلّم اليوم؟',
      'homeContinue': 'تابع التعلّم',
      'homeLessonsDone': 'أنجزت {done} من {total}',
      'homeOfBank': '{total} من الحروف إلى العربية اليومية',
      'lessonDone': 'مكتمل',
      'quizScore': 'الاختبار: {n}/8',
      'quizStart': 'اختبار الدرس',
      'dialogueTitle': 'الحوار',
      'practiceStart': 'تمارين تطبيقية',
      'practiceTitle': 'التدريب',
      'exMatch': 'طابِق كل كلمة عربية بمعناها',
      'exFill': 'أكمل الجملة',
      'exOrder': 'رتّب الكلمات لتكوين الجملة',
      'exListen': 'استمع واختر المعنى',
      'exWrite': 'اكتب الكلمة العربية لمعنى: {n}',
      'exCheck': 'تحقق',
      'exCorrect': 'أحسنت! إجابة صحيحة',
      'exWrong': 'ليست صحيحة. الإجابة هي: {n}',
      'exDone': 'انتهى التدريب: {c} من {t} صحيحة',
      'exTapWord': 'اضغط كلمة ثم معناها',
      'lessonN': 'الدرس {n}',
      'streakDays': 'سلسلة: {n}',
      'phrasesTitle': 'العبارات',
      'pronShow': 'إظهار النطق',
      'pronHide': 'إخفاء النطق',
      'grammarTitle': 'ملاحظة نحوية',
      'nextLesson': 'الدرس التالي',
      'lessonComplete': 'أحسنت! اكتمل الدرس',
      'markDone': 'تحديد الدرس كمكتمل',
      'quizResult': 'أجبت صحيحًا عن {n} من 8',
      'quizRetry': 'حاول مرة أخرى',
      'quizGood': 'رائع! أنت تتقن هذا الدرس',
      'quizTry': 'اقرأ الدرس مرة أخرى ثم أعد المحاولة',
      'lockedTitle': 'درس Pro',
      'lockedBody': 'الجزء الأول من كل وحدة مجاني ({free} من {total} درسًا). افتح الدروس الـ{total} كلها مع Pro.',
      'viewPro': 'افتح كل الدروس',
      'watchAdUnlock': 'شاهد إعلاناً لفتح هذا الدرس اليوم',
      'adBonusUsed': 'مكافأة اليوم انتهت. تعود بعد منتصف الليل.',
      'freeTag': 'مجاني',
      'savedEmpty':
          'لا توجد دروس محفوظة بعد. اضغط على علامة الحفظ في أي درس لتجدها هنا.',
      'suggestedForYou': 'ابدأ بهذه الدروس',
      'reviewTitle': 'مراجعة الأسئلة الخاطئة',
      'reviewCardTitle': 'المراجعة اليوم: {n}',
      'answersNone': 'لا توجد إجابات مسجلة بعد. ابدأ باختبار درس.',
      'answersTally': '{c} من {t} إجابة صحيحة حتى الآن (على هذا الجهاز فقط).',
      'reviewStart': 'راجع {n} مستحقة اليوم',
      'reviewNote': 'تعود الأسئلة الخاطئة بعد يوم ويومين و 4 و 8 و 16 يومًا. هذه أداة دراسة وليست توقعًا لأي نتيجة.',
      'missedList': 'الأسئلة الخاطئة ({n})',
      'missedEmpty': 'لا توجد أسئلة خاطئة بعد.',
      'reviewDone': 'انتهت المراجعة: {c} من {t} صحيحة',
      'reminderTitle': 'تذكير يومي',
      'reminderSubtitle': 'اختياري. يُطلب إذن الإشعارات عند تفعيله.',
      'reminderTime': 'وقت التذكير',
      'reminderNotifTitle': 'حان وقت الدراسة',
      'reminderNotifBody': 'درس قصير ومراجعتك المستحقة في انتظارك.',
      'reminderChannel': 'تذكيرات الدراسة',
      'reminderDenied': 'الإشعارات غير مسموحة، لذلك يبقى التذكير متوقفًا.',
      'disclaimerTitle': 'قبل أن نبدأ',
      'adLabel': 'إعلان',
      'listen': 'استمع',
      'ttsUnavailable': 'لم يُعثر على صوت عربي على هذا الجهاز. ثبّت صوت تحويل النص إلى كلام بالعربية من إعدادات النظام لسماع النطق.',
      'disclaimerBody': 'يعلّم هذا التطبيق العربية الفصحى المعاصرة لمتحدثي الإنجليزية بـ 60 درسًا أصليًا كتبها RoidNet. في كل درس عبارات عربية بالحركات مع نقل حرفي لاتيني ومعنى، وحوار قصير، وتمارين متنوعة، وملاحظة نحوية، واختبار من 8 أسئلة. شاشات التطبيق ونص الدروس بالإنجليزية والعربية والتركية.\n\nيقرأ زر السماع العبارات بصوت تحويل النص إلى كلام العربي على الجهاز وقد يخطئ في النطق، والنقل الحرفي وسيلة مساعدة فقط. استمع إلى متحدثين أصليين كل يوم وتدرّب على الكلام بصوت عالٍ. في قسم اللهجات ملاحظات قصيرة عن المصرية والخليجية والشامية، وتختلف اللهجات المحكية كثيرًا من منطقة إلى أخرى.\n\nنتائج الاختبارات للتقييم الذاتي فقط. التطبيق غير تابع لأي جهة امتحانات.\n\nلم يراجع نصُّ الواجهة العربية مراجعٌ عربيٌّ مستقل.',
      'disclaimerAccept': 'فهمت',
      'settingsTitle': 'الإعدادات',
      'settingsTheme': 'المظهر',
      'themeSystem': 'النظام',
      'themeLight': 'فاتح',
      'themeDark': 'داكن',
      'settingsAbout': 'عن هذه الدورة',
      'settingsRate': 'قيّم التطبيق',
      'settingsShare': 'شارك التطبيق',
      'settingsPrivacy': 'الخصوصية',
      'settingsPrivacyBody': 'يعرض التطبيق إعلانات (Google AdMob) وقد تستخدم معرّف الإعلان على جهازك، ويقدّم مشتريات Pro اختيارية تتم عبر المتجر؛ أي عملية شراء تزيل كل الإعلانات. الدروس تعمل دون إنترنت؛ الإعلانات والمشتريات تحتاج اتصالًا. يبقى تقدمك وسلسلة أيامك ودروسك المحفوظة على هذا الجهاز فقط. لا حاجة إلى حساب.',
      'settingsReset': 'إعادة ضبط كل شيء',
      'settingsResetConfirm': 'سيؤدي هذا إلى مسح تقدمك وسلسلة أيامك ودروسك المحفوظة وإعداداتك على هذا الجهاز. هل تريد المتابعة؟',
      'settingsResetYes': 'إعادة الضبط',
      'developedBy': 'تطوير RoidNet',
      'website': 'الموقع',
      'contactWhatsapp': 'تواصل معنا عبر واتساب',
      'paywallTitle': 'افتح الدروس الـ 60 كلها',
      'paywallLimitTitle': 'انتهت الدروس المجانية',
      'pwColFree': 'مجاني',
      'pwColPro': 'Pro',
      'pwRowLessons': 'الدروس',
      'pwLFree': '{n} درسًا مجانيًا',
      'pwLPro': 'الكل',
      'pwRowAds': 'الإعلانات',
      'pwAFree': 'تظهر',
      'pwAPro': 'تُزال بالكامل',
      'paywallResultTitle': 'حافظ على سلسلة أيامك',
      'paywallSub': 'يفتح Pro الدروس الـ 60 كلها مع الحوارات والتمارين والاختبارات. اختر اشتراكًا أو شراءً لمرة واحدة.',
      'welcomeOffer': 'عرض ترحيبي للمتعلمين الجدد',
      'plansUnavailable':
          'الخطط غير متاحة الآن. تحقق من اتصالك وحاول مرة أخرى.',
      'planRenewsMonthly': 'يتجدد كل شهر حتى تلغيه',
      'perMonth': 'نحو {price} شهريًا، ويتجدد كل سنة حتى تلغيه',
      'planLifetimeNote': 'دفعة واحدة، مدى الحياة',
      'legalSub': 'تتجدد الخطط الشهرية والسنوية تلقائيًا بالسعر الظاهر في المتجر حتى تلغيها. يُخصم المبلغ من حسابك في المتجر. يمكنك الإدارة أو الإلغاء في أي وقت من إعدادات حسابك في المتجر، قبل موعد التجديد بـ 24 ساعة على الأقل.',
      'legalOneOff': 'خيار مدى الحياة عملية شراء لمرة واحدة دون تجديد.',
      'ctaContinue': 'متابعة',
      'purchaseFailed': 'لم تكتمل عملية الشراء. لم يُخصم منك أي مبلغ.',
      'restorePurchases': 'استعادة المشتريات',
      'proActive': 'Pro مفعّل. تعلّمًا سعيدًا!',
      'proUpgrade': 'الترقية إلى Pro',
      'sampleTag': 'مجاني',
      'customAppPitch':
          'يفتح Pro الدروس الـ 60 كلها مع الاختبارات ويزيل كل الإعلانات.',
      'plan_monthly': 'شهري',
      'plan_yearly': 'سنوي',
      'plan_lifetime': 'مدى الحياة',
      'plan_pro_monthly': 'شهري',
      'plan_pro_yearly': 'سنوي',
      'plan_pro_lifetime': 'مدى الحياة',
      'plan_pro_yrdisc': 'سنوي (ترحيبي)',
      'plan_pro_lifetime_discount': 'مدى الحياة (ترحيبي)',
      'privacyPolicy': 'سياسة الخصوصية',
      'termsOfUse': 'شروط الاستخدام',
    },
    'tr': {
      'appName': 'Arapça Öğren',
      'tabHome': 'Dersler',
      'tabSaved': 'Kaydedilenler',
      'tabSettings': 'Ayarlar',
      'pressBackAgain': 'Çıkmak için tekrar geri tuşuna bas',
      'back': 'Geri',
      'continue': 'Devam',
      'cancel': 'Vazgeç',
      'close': 'Kapat',
      'ok': 'Tamam',
      'retry': 'Tekrar dene',
      'welcomeTitle': 'Adım adım Arapça öğren',
      'welcomeSub': '{n} çevrimdışı ders: önce alfabe ve yazı, sonra günlük ifadeler, temel dilbilgisi, günlük hayat ve Mısır, Körfez ve Şam lehçeleri.',
      'welcomeB1': 'Alfabenin tamamı ve harf yazımı 10 kısa derste',
      'welcomeB2': 'Her ifade Arapça yazıyla ve okunuşuyla',
      'welcomeB3': 'Her derste diyalog, çeşitli alıştırmalar ve 8 soruluk test',
      'onboardingDone': 'Öğrenmeye başla',
      'settingsLanguage': 'Dil',
      'langTr': 'Türkçe',
      'langSystem': 'Otomatik',
      'homeGreeting': 'Bugün ne öğreneceksin?',
      'homeContinue': 'Öğrenmeye devam et',
      'homeLessonsDone': '{total} dersten {done} tanesi bitti',
      'homeOfBank': 'Alfabetten günlük Arapçaya {total} ders',
      'lessonDone': 'Bitti',
      'quizScore': 'Test: {n}/8',
      'quizStart': 'Ders testi',
      'dialogueTitle': 'Diyalog',
      'practiceStart': 'Alıştırma yap',
      'practiceTitle': 'Alıştırma',
      'exMatch': 'Her Arapça kelimeyi anlamıyla eşleştir',
      'exFill': 'Cümleyi tamamla',
      'exOrder': 'Kelimeleri sıraya koy',
      'exListen': 'Dinle ve anlamı seç',
      'exWrite': 'Şu anlamın Arapça kelimesini yaz: {n}',
      'exCheck': 'Kontrol et',
      'exCorrect': 'Doğru!',
      'exWrong': 'Tam değil. Doğru cevap: {n}',
      'exDone': 'Alıştırma bitti: {t} sorudan {c} doğru',
      'exTapWord': 'Bir kelimeye, sonra anlamına dokun',
      'lessonN': 'Ders {n}',
      'streakDays': '{n} günlük seri',
      'phrasesTitle': 'İfadeler',
      'pronShow': 'Okunuşu göster',
      'pronHide': 'Okunuşu gizle',
      'grammarTitle': 'Dilbilgisi ipucu',
      'nextLesson': 'Sonraki ders',
      'lessonComplete': 'Tebrikler! Ders tamamlandı',
      'markDone': 'Dersi bitmiş olarak işaretle',
      'quizResult': '8 sorudan {n} tanesini doğru yaptın',
      'quizRetry': 'Tekrar dene',
      'quizGood': 'Harika! Bu dersi iyi biliyorsun',
      'quizTry': 'Dersi bir daha oku ve tekrar dene',
      'lockedTitle': 'Pro ders',
      'lockedBody': 'Her ünitenin ilk bölümü ücretsiz ({total} dersten {free} tanesi). Pro ile {total} dersin tamamını aç.',
      'viewPro': 'Tüm dersleri aç',
      'watchAdUnlock': 'Bu dersi bugün açmak için kısa bir reklam izle',
      'adBonusUsed': 'Günlük bonus bitti. Gece yarısından sonra yenilenir.',
      'freeTag': 'Ücretsiz',
      'savedEmpty': 'Henüz kaydedilen ders yok. Bir dersin yer imi simgesine dokun, burada kalsın.',
      'suggestedForYou': 'Bunlarla başla',
      'reviewTitle': 'Yanlış soruları tekrar et',
      'reviewCardTitle': 'Tekrar: bugün {n} soru',
      'answersNone': 'Henüz cevap kaydı yok. Başlamak için bir ders testi çöz.',
      'answersTally': 'Şu ana kadar {t} test cevabından {c} tanesi doğru (yalnızca bu cihazda).',
      'reviewStart': 'Bugünkü {n} soruyu tekrar et',
      'reviewNote': 'Yanlış sorular 1, 2, 4, 8 ve 16 gün sonra geri gelir. Bu bir çalışma yardımıdır, herhangi bir sonucun tahmini değildir.',
      'missedList': 'Yanlış sorular ({n})',
      'missedEmpty': 'Henüz yanlış yok.',
      'reviewDone': 'Tekrar bitti: {t} sorudan {c} doğru',
      'reminderTitle': 'Günlük hatırlatma',
      'reminderSubtitle': 'İsteğe bağlı. Açtığında bildirim izni ister.',
      'reminderTime': 'Hatırlatma saati',
      'reminderNotifTitle': 'Çalışma zamanı',
      'reminderNotifBody': 'Kısa bir ders ve tekrar listen seni bekliyor.',
      'reminderChannel': 'Çalışma hatırlatmaları',
      'reminderDenied':
          'Bildirimlere izin verilmedi, hatırlatma kapalı kalıyor.',
      'disclaimerTitle': 'Başlamadan önce',
      'adLabel': 'Reklam',
      'listen': 'Dinle',
      'ttsUnavailable': 'Bu cihazda Arapça ses bulunamadı. Okunuşu duymak için sistem ayarlarından bir Arapça metin okuma sesi yükle.',
      'disclaimerBody': 'Bu uygulama, RoidNet için yazılmış 60 özgün dersle Modern Standart Arapçayı öğretir. Her derste kısa seslileriyle Arapça ifadeler, Latin harfleriyle okunuşu ve anlamı, kısa bir diyalog, çeşitli alıştırmalar, bir dilbilgisi notu ve 8 soruluk bir test var. Uygulama ekranları ve ders metinleri İngilizce, Arapça ve Türkçe.\n\nHoparlör düğmesi ifadeleri cihazın Arapça metin okuma sesiyle okur; bu ses bazı kelimeleri yanlış okuyabilir ve okunuş yalnızca bir yardımcıdır. Her gün ana dili Arapça olan konuşmacıları dinle ve sesli tekrar yap. Lehçe bölümünde Mısır, Körfez ve Şam konuşmasına dair kısa notlar var; konuşma dilleri bölgeden bölgeye çok değişir.\n\nTest sonuçları yalnızca kendi değerlendirmen içindir. Uygulama hiçbir sınav kurumuyla bağlantılı değildir.\n\nArapça arayüz metni bağımsız bir anadil Arapça konuşuru tarafından gözden geçirilmemiştir.',
      'disclaimerAccept': 'Anladım',
      'settingsTitle': 'Ayarlar',
      'settingsTheme': 'Tema',
      'themeSystem': 'Sistem',
      'themeLight': 'Açık',
      'themeDark': 'Koyu',
      'settingsAbout': 'Bu kurs hakkında',
      'settingsRate': 'Uygulamayı puanla',
      'settingsShare': 'Uygulamayı paylaş',
      'settingsPrivacy': 'Gizlilik',
      'settingsPrivacyBody': 'Uygulama reklam gösterir (Google AdMob); reklamlar cihazının reklam kimliğini kullanabilir. Mağaza üzerinden isteğe bağlı Pro satın alımları vardır ve herhangi bir satın alma tüm reklamları kaldırır. Dersler çevrimdışı çalışır; reklam ve satın alımlar bağlantı ister. İlerlemen, serin ve kaydettiğin dersler yalnızca bu cihazda kalır. Hesap gerekmez.',
      'settingsReset': 'Her şeyi sıfırla',
      'settingsResetConfirm': 'Bu işlem ilerlemeni, serini, kaydettiğin dersleri ve ayarlarını bu cihazdan siler. Devam edilsin mi?',
      'settingsResetYes': 'Sıfırla',
      'developedBy': 'RoidNet tarafından geliştirildi',
      'website': 'Web sitesi',
      'contactWhatsapp': 'WhatsApp\'tan bize ulaş',
      'paywallTitle': '60 dersin tamamını aç',
      'paywallLimitTitle': 'Ücretsiz dersler bitti',
      'pwColFree': 'Ücretsiz',
      'pwColPro': 'Pro',
      'pwRowLessons': 'Dersler',
      'pwLFree': '{n} ücretsiz ders',
      'pwLPro': 'Tümü',
      'pwRowAds': 'Reklamlar',
      'pwAFree': 'Gösterilir',
      'pwAPro': 'Tümü kaldırılır',
      'paywallResultTitle': 'Serini devam ettir',
      'paywallSub': 'Pro 60 dersin, diyalogların, alıştırmaların ve testlerin tamamını açar. Abonelik ya da tek seferlik satın alma seç.',
      'welcomeOffer': 'Yeni öğrenenler için karşılama teklifi',
      'plansUnavailable':
          'Planlar şu an yüklenemiyor. Bağlantını kontrol edip tekrar dene.',
      'planRenewsMonthly': 'İptal edene kadar her ay yenilenir',
      'perMonth': 'Ayda yaklaşık {price}, iptal edene kadar her yıl yenilenir',
      'planLifetimeNote': 'Tek ödeme, sonsuza kadar',
      'legalSub': 'Aylık ve yıllık planlar, sen iptal edene kadar mağazanın gösterdiği fiyatla otomatik yenilenir. Ödeme mağaza hesabından tahsil edilir. Yenileme tarihinden en az 24 saat önce olmak üzere mağaza hesap ayarlarından istediğin zaman yönetebilir veya iptal edebilirsin.',
      'legalOneOff':
          'Ömür boyu seçenek tek seferlik satın almadır, yenilenmez.',
      'ctaContinue': 'Devam',
      'purchaseFailed': 'Satın alma tamamlanmadı. Hesabından ücret alınmadı.',
      'restorePurchases': 'Satın alımları geri yükle',
      'proActive': 'Pro etkin. İyi çalışmalar!',
      'proUpgrade': 'Pro\'ya geç',
      'sampleTag': 'Ücretsiz',
      'customAppPitch':
          'Pro 60 dersin ve testlerin tamamını açar, tüm reklamları kaldırır.',
      'plan_monthly': 'Aylık',
      'plan_yearly': 'Yıllık',
      'plan_lifetime': 'Ömür boyu',
      'plan_pro_monthly': 'Aylık',
      'plan_pro_yearly': 'Yıllık',
      'plan_pro_lifetime': 'Ömür boyu',
      'plan_pro_yrdisc': 'Yıllık (hoş geldin)',
      'plan_pro_lifetime_discount': 'Ömür boyu (hoş geldin)',
      'privacyPolicy': 'Gizlilik Politikası',
      'termsOfUse': 'Kullanım Şartları',
    },
  };
}

extension Tr on BuildContext {
  String tr(String key, [Map<String, String> args = const {}]) =>
      Strings.of(this).t(key, args);
}

/// A "1 / 3" counter that keeps its own order on an Arabic line.
///
/// Two numbers around a slash form a pair a right-to-left paragraph flips
/// ("3 / 1"), so the whole counter is isolated with LRI/PDI instead of the
/// numbers being reordered: that would read wrong in English.
String counterText(int current, int total) => '\u2066$current / $total\u2069';
