# -*- coding: utf-8 -*-
"""This app's store copy, so the copy gates can read it.

Lifted by AST from tools/store/make_frames.py, the compositor that draws the
shipped frames. The previous copy here said "From the alphabet to dialects",
which the frames have never said; a config that describes art the PNG does not
match is worse than no config, so this now mirrors the compositor exactly.
"""
SHOTS = ['01_home',
 '02_letters',
 '03_greetings',
 '04_greetings_more',
 '05_grammar_lesson',
 '06_grammar_note',
 '07_quiz',
 '09_practice',
 '10_units',
 '08_settings']

HEAD = {'en': [('60 lessons: alphabet to talk', 'A clear path from the first letter'),
        ('Read and write the letters', 'Every letter, every shape'),
        ('Phrases with pronunciation', 'Transliteration and audio'),
        ('Dialogues, line by line', 'Listen and repeat'),
        ('Grammar, simply explained', 'One point at a time'),
        ('Notes with real examples', 'No dry theory'),
        ('A quiz in every lesson', '8 questions, instant feedback'),
        ('Practice five ways', 'Match, fill, order, listen, write'),
        ('Five units, one journey', 'Script, basics, grammar, daily, dialects'),
        ('Your language, your theme', 'English, Arabic and Turkish')],
 'ar': [('60 درسًا: من الحروف إلى الكلام', 'طريق واضح من أول حرف'),
        ('اقرأ الحروف واكتبها', 'كل حرف وكل أشكاله'),
        ('عبارات مع النطق', 'نقحرة وصوت لكل عبارة'),
        ('حوارات سطرًا بسطر', 'استمع وكرر'),
        ('قواعد بشرح بسيط', 'نقطة واحدة في كل مرة'),
        ('ملاحظات بأمثلة حقيقية', 'بلا نظريات جافة'),
        ('اختبار في كل درس', '8 أسئلة مع تصحيح فوري'),
        ('تدرّب بخمس طرق', 'مطابقة وإكمال وترتيب واستماع وكتابة'),
        ('خمس وحدات، رحلة واحدة', 'حروف وأساسيات وقواعد ويومي ولهجات'),
        ('لغتك ومظهرك', 'الإنجليزية والعربية والتركية')],
 'tr': [('60 ders: alfabeden konuşmaya', 'İlk harften net bir yol'),
        ('Harfleri oku ve yaz', 'Her harf, her şekli'),
        ('Telaffuzlu kalıplar', 'Okunuş ve ses ile'),
        ('Satır satır diyaloglar', 'Dinle ve tekrarla'),
        ('Basit anlatımla gramer', 'Her seferinde tek konu'),
        ('Gerçek örnekli notlar', 'Kuru teori yok'),
        ('Her derste bir test', '8 soru, anında geri bildirim'),
        ('Beş yolla pratik yap', 'Eşleştir, doldur, sırala, dinle, yaz'),
        ('Beş ünite, tek yolculuk', 'Harfler, temel, gramer, günlük, lehçeler'),
        ('Dilin, temanın', 'İngilizce, Arapça ve Türkçe')]}

CONFIG = {
    'frames': {
        lang: [{'capture': SHOTS[i] if i < len(SHOTS) else '',
                'pill': '',
                'lines': [[(head, True)]],
                'sub': sub}
               for i, (head, sub) in enumerate(rows)]
        for lang, rows in HEAD.items()
    },
    'brand': {},
}
