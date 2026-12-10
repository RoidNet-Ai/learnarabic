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
        if (n == 2 &&
            forms.length > 4 &&
            _arObliqueContext(value, '{$k}')) {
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
      'n': ['يوم واحد متتالٍ', 'يومان متتاليان', 'N أيام متتالية', 'N يومًا متتاليًا', 'يومين متتاليين']
    },
    'homeLessonsDone': {'done': lesson, 'total': lesson},
    'homeOfBank': {'total': lesson},
    'reviewCardTitle': {'n': question},
    'quizResult': {'n': answer},
  };
  static const List<String> lesson = ['درس واحد', 'درسان', 'N دروس', 'N درسًا', 'درسين'];
  static const List<String> question = ['سؤال واحد', 'سؤالان', 'N أسئلة', 'N سؤالًا', 'سؤالين'];
  static const List<String> answer = ['إجابة واحدة', 'إجابتان', 'N إجابات', 'N إجابة', 'إجابتين'];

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
      'welcomeSub': '31 offline lessons: the alphabet and short vowels first, then everyday phrases, core grammar and a taste of Egyptian and Gulf speech.',
      'welcomeB1': 'The full alphabet taught in 8 short lessons',
      'welcomeB2': 'Every phrase in Arabic script with transliteration',
      'welcomeB3': 'A grammar note and a quiz in every lesson',
      'onboardingDone': 'Start learning',
      'settingsLanguage': 'Language',
      'langSystem': 'Device language',
      // home
      'homeGreeting': 'What will you learn today?',
      'homeContinue': 'Continue learning',
      'homeLessonsDone': '{done} of {total} lessons done',
      'homeOfBank': '{total} lessons from the alphabet to everyday Arabic',
      'lessonDone': 'Done',
      'quizScore': 'Quiz: {n}/3',
      'quizStart': 'Lesson quiz',
      'lessonN': 'Lesson {n}',
      'streakDays': '{n} day streak',
      'phrasesTitle': 'Phrases',
      'pronShow': 'Show pronunciation',
      'pronHide': 'Hide pronunciation',
      'grammarTitle': 'Grammar tip',
      'nextLesson': 'Next lesson',
      'lessonComplete': 'Well done! Lesson complete',
      'markDone': 'Mark lesson as done',
      'quizResult': 'You got {n} of 3',
      'quizRetry': 'Try again',
      'quizGood': 'Great! You know this lesson well',
      'quizTry': 'Read the lesson again and retry',
      'lockedTitle': 'Pro lesson',
      'lockedBody': 'The first 10 lessons are free. Unlock all 31 lessons with Pro.',
      'viewPro': 'Unlock all lessons',
      'watchAdUnlock': 'Watch an ad to open this lesson today',
      'adBonusUsed':
          'The daily bonus is used up. It comes back after midnight.',
      'freeTag': 'Free',
      // saved
      'savedEmpty': 'No saved lessons yet. Tap the bookmark on any lesson to keep it here.',
      'reviewTitle': 'Review missed questions',
      'reviewCardTitle': 'Review: {n} due today',
      'answersNone': 'No answers recorded yet. Take a lesson quiz to start.',
      'answersTally': '{c} of {t} quiz answers correct so far (on this device only).',
      'reviewStart': 'Review {n} due today',
      'reviewNote': 'Missed questions come back after 1, 2, 4, 8 and 16 days. This is a study aid, not a prediction of any result.',
      'missedList': 'Missed questions ({n})',
      'missedEmpty': 'Nothing missed yet.',
      'reviewDone': 'Review done: {c} of {t} correct',
      'reminderTitle': 'Daily reminder',
      'reminderSubtitle': 'Optional. Asks for notification permission when you turn it on.',
      'reminderTime': 'Reminder time',
      'reminderNotifTitle': 'Time to study',
      'reminderNotifBody': 'A short lesson and your due review are waiting.',
      'reminderChannel': 'Study reminders',
      'reminderDenied': 'Notifications are not allowed, so the reminder stays off.',
      // disclaimer
      'disclaimerTitle': 'Before we start',
      'adLabel': 'Ad',
      'listen': 'Listen',
      'ttsUnavailable': 'No Arabic voice found on this device. Install an Arabic text-to-speech voice in the system settings to hear pronunciation.',
      'disclaimerBody': 'This app teaches Modern Standard Arabic to English speakers with 31 original lessons written for RoidNet. Every lesson has Arabic phrases with short vowels, a Latin transliteration and an English meaning, a grammar note and a 3-question quiz. Lesson text is in English; app screens are in English and Arabic.\n\nThe speaker button reads phrases with the device Arabic text-to-speech voice, which can mispronounce words; transliteration is only an aid. Listen to native speakers every day and practice speaking out loud. Two lessons give short notes on Egyptian and Gulf speech; spoken dialects vary a lot between regions.\n\nQuiz results are for self-assessment only. The app is not affiliated with any exam body.',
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
      'settingsPrivacyBody': 'The app shows ads (Google AdMob), which may use your device advertising ID, and offers optional Pro purchases handled by the store; any purchase removes all ads. The app works fully offline. Your progress, streak and saved lessons stay on this device only. No account is needed.',
      'settingsReset': 'Reset everything',
      'settingsResetConfirm': 'This clears your progress, streak, saved lessons and settings on this device. Continue?',
      'settingsResetYes': 'Reset',
      'developedBy': 'Developed by RoidNet',
      'website': 'Website',
      'contactWhatsapp': 'Contact us on WhatsApp',
      // paywall
      'paywallTitle': 'Unlock all 31 lessons',
      'paywallLimitTitle': 'Free lessons finished',
      'pwColFree': 'Free',
      'pwColPro': 'Pro',
      'pwRowLessons': 'Lessons',
      'pwLFree': 'First {n}',
      'pwLPro': 'All',
      'pwRowAds': 'Ads',
      'pwAFree': 'Shown',
      'pwAPro': 'All removed',
      'paywallResultTitle': 'Keep your streak going',
      'paywallSub': 'Pro opens all 31 lessons and quizzes. Choose a subscription or a one-time purchase.',
      'welcomeOffer': 'Welcome offer for new learners',
      'plansUnavailable': 'Plans are unavailable right now. Check your connection and try again.',
      'planRenewsMonthly': 'Renews every month until you cancel',
      'perMonth': 'About {price} per month, renews every year until you cancel',
      'planLifetimeNote': 'One payment, forever',
      'legalSub': 'Monthly and yearly plans renew automatically at the price shown by the store until you cancel. Payment is charged to your store account. Manage or cancel any time in your store account settings, at least 24 hours before the renewal date.',
      'legalOneOff': 'The lifetime option is a one-time purchase with no renewal.',
      'ctaContinue': 'Continue',
      'purchaseFailed': 'Purchase did not complete. You were not charged.',
      'restorePurchases': 'Restore purchases',
      'proActive': 'Pro is active. Happy learning!',
      'proUpgrade': 'Upgrade to Pro',
      'sampleTag': 'Free',
      'customAppPitch': 'Pro opens all 31 lessons and quizzes and removes all ads.',
      'plan_monthly': 'Monthly',
      'plan_yearly': 'Yearly',
      'plan_lifetime': 'Lifetime',
      'plan_pro_monthly': 'Monthly',
      'plan_pro_yearly': 'Yearly',
      'plan_pro_lifetime': 'Lifetime',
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
      'welcomeSub': '31 درسًا دون إنترنت: الحروف والحركات أولًا، ثم عبارات يومية وقواعد أساسية ولمحة عن اللهجتين المصرية والخليجية.',
      'welcomeB1': 'الحروف كلها في 8 دروس قصيرة',
      'welcomeB2': 'كل عبارة بالخط العربي مع النقل الحرفي',
      'welcomeB3': 'ملاحظة نحوية واختبار في كل درس',
      'onboardingDone': 'ابدأ التعلّم',
      'settingsLanguage': 'اللغة',
      'langSystem': 'لغة الجهاز',
      'homeGreeting': 'ماذا ستتعلّم اليوم؟',
      'homeContinue': 'تابع التعلّم',
      'homeLessonsDone': 'أنجزت {done} من {total}',
      'homeOfBank': '{total} من الحروف إلى العربية اليومية',
      'lessonDone': 'مكتمل',
      'quizScore': 'الاختبار: {n}/3',
      'quizStart': 'اختبار الدرس',
      'lessonN': 'الدرس {n}',
      'streakDays': 'سلسلة: {n}',
      'phrasesTitle': 'العبارات',
      'pronShow': 'إظهار النطق',
      'pronHide': 'إخفاء النطق',
      'grammarTitle': 'ملاحظة نحوية',
      'nextLesson': 'الدرس التالي',
      'lessonComplete': 'أحسنت! اكتمل الدرس',
      'markDone': 'تحديد الدرس كمكتمل',
      'quizResult': 'أجبت صحيحًا عن {n} من 3',
      'quizRetry': 'حاول مرة أخرى',
      'quizGood': 'رائع! أنت تتقن هذا الدرس',
      'quizTry': 'اقرأ الدرس مرة أخرى ثم أعد المحاولة',
      'lockedTitle': 'درس Pro',
      'lockedBody': 'أول 10 دروس مجانية. افتح الدروس الـ 31 كلها مع Pro.',
      'viewPro': 'افتح كل الدروس',
      'watchAdUnlock': 'شاهد إعلاناً لفتح هذا الدرس اليوم',
      'adBonusUsed': 'مكافأة اليوم انتهت. تعود بعد منتصف الليل.',
      'freeTag': 'مجاني',
      'savedEmpty': 'لا توجد دروس محفوظة بعد. اضغط على علامة الحفظ في أي درس لتجدها هنا.',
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
      'disclaimerBody': 'يعلّم هذا التطبيق العربية الفصحى المعاصرة لمتحدثي الإنجليزية بـ 31 درسًا أصليًا كتبها RoidNet. في كل درس عبارات عربية بالحركات مع نقل حرفي لاتيني ومعنى بالإنجليزية، وملاحظة نحوية، واختبار من 3 أسئلة. نص الدروس بالإنجليزية، وشاشات التطبيق بالإنجليزية والعربية.\n\nيقرأ زر السماع العبارات بصوت تحويل النص إلى كلام العربي على الجهاز وقد يخطئ في النطق، والنقل الحرفي وسيلة مساعدة فقط. استمع إلى متحدثين أصليين كل يوم وتدرّب على الكلام بصوت عالٍ. في درسين ملاحظات قصيرة عن اللهجتين المصرية والخليجية، وتختلف اللهجات المحكية كثيرًا من منطقة إلى أخرى.\n\nنتائج الاختبارات للتقييم الذاتي فقط. التطبيق غير تابع لأي جهة امتحانات.',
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
      'settingsPrivacyBody': 'يعرض التطبيق إعلانات (Google AdMob) وقد تستخدم معرّف الإعلان على جهازك، ويقدّم مشتريات Pro اختيارية تتم عبر المتجر؛ أي عملية شراء تزيل كل الإعلانات. يعمل التطبيق بالكامل دون إنترنت. يبقى تقدمك وسلسلة أيامك ودروسك المحفوظة على هذا الجهاز فقط. لا حاجة إلى حساب.',
      'settingsReset': 'إعادة ضبط كل شيء',
      'settingsResetConfirm': 'سيؤدي هذا إلى مسح تقدمك وسلسلة أيامك ودروسك المحفوظة وإعداداتك على هذا الجهاز. هل تريد المتابعة؟',
      'settingsResetYes': 'إعادة الضبط',
      'developedBy': 'تطوير RoidNet',
      'website': 'الموقع',
      'contactWhatsapp': 'تواصل معنا عبر واتساب',
      'paywallTitle': 'افتح الدروس الـ 31 كلها',
      'paywallLimitTitle': 'انتهت الدروس المجانية',
      'pwColFree': 'مجاني',
      'pwColPro': 'Pro',
      'pwRowLessons': 'الدروس',
      'pwLFree': 'أول {n}',
      'pwLPro': 'الكل',
      'pwRowAds': 'الإعلانات',
      'pwAFree': 'تظهر',
      'pwAPro': 'تُزال بالكامل',
      'paywallResultTitle': 'حافظ على سلسلة أيامك',
      'paywallSub': 'يفتح Pro الدروس الـ 31 كلها مع الاختبارات. اختر اشتراكًا أو شراءً لمرة واحدة.',
      'welcomeOffer': 'عرض ترحيبي للمتعلمين الجدد',
      'plansUnavailable': 'الخطط غير متاحة الآن. تحقق من اتصالك وحاول مرة أخرى.',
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
      'customAppPitch': 'يفتح Pro الدروس الـ 31 كلها مع الاختبارات ويزيل كل الإعلانات.',
      'plan_monthly': 'شهري',
      'plan_yearly': 'سنوي',
      'plan_lifetime': 'مدى الحياة',
      'plan_pro_monthly': 'شهري',
      'plan_pro_yearly': 'سنوي',
      'plan_pro_lifetime': 'مدى الحياة',
    },
  };
}

extension Tr on BuildContext {
  String tr(String key, [Map<String, String> args = const {}]) =>
      Strings.of(this).t(key, args);
}
