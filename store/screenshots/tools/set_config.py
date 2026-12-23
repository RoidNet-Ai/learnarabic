# -*- coding: utf-8 -*-
"""The store set's copy, in one place.

Moved here from tool/make_store_images.py, which drew the frames but kept the
captions in a dict beside its drawing code: copy a gate cannot read. The
compositor now reads this file and the copy gates run before a frame is drawn.

Captions state only verifiable facts. No price, no free claim, no ranking
claim: the tier belongs in the listing text, where a reader can check it.
"""

CAPTIONS = {'en-US': [('From the alphabet to dialects',
            'A clear path from the first letter'),
           ('Learn the letters one by one', 'Examples with transliteration'),
           ('Real phrases with meaning',
            'Arabic script, sounds like, English'),
           ('Greetings and replies', 'Learn them in pairs, like locals do'),
           ('Grammar in plain words', 'Short notes right inside each lesson'),
           ('Masculine, feminine and more', 'Tips where you need them'),
           ('Quick quiz after every lesson', 'Check what you just learned'),
           ('Works offline, light and dark', 'Study anywhere on your phone')],
 'tr-TR': [('Alfabeden lehçelere dersler',
            'İlk harften başlayan net bir yol'),
           ('Harfleri tek tek öğren', 'Okunuşlu örneklerle'),
           ('Anlamıyla gerçek kalıplar', 'Arapça yazı, okunuş, anlam'),
           ('Selamlaşma ve cevapları', 'Çiftler halinde öğren'),
           ('Dilbilgisi sade anlatımla', 'Her dersin içinde kısa notlar'),
           ('Eril, dişil ve daha fazlası', 'İhtiyacın olan yerde ipuçları'),
           ('Her dersten sonra mini test', 'Öğrendiklerini hemen sına'),
           ('İnternetsiz, açık ve koyu tema', 'Telefonunda her yerde çalış')],
 'ar': [('دروس من الحروف إلى اللهجات', 'طريق واضح من الحرف الأول'),
        ('تعلّم الحروف واحداً واحداً', 'أمثلة مع النطق بالحروف اللاتينية'),
        ('عبارات حقيقية بمعانيها', 'الخط العربي والنطق والمعنى'),
        ('التحيات وردودها', 'تعلّمها في أزواج كما يفعل أهلها'),
        ('القواعد بكلمات بسيطة', 'ملاحظات قصيرة داخل كل درس'),
        ('المذكر والمؤنث وأكثر', 'نصائح في المكان الذي تحتاجها'),
        ('اختبار سريع بعد كل درس', 'تأكد مما تعلمته للتو'),
        ('بدون إنترنت، فاتح وداكن', 'ادرس في أي مكان على هاتفك')]}

FEATURE = {}


def as_frames():
    """The copy in the shape sheet.gates.no_price_claims reads."""
    frames = []
    for lang, caps in CAPTIONS.items():
        for title, sub in caps:
            frames.append({"lang": lang, "pill": "", "sub": sub,
                           "lines": [[(title, True)]]})
        if lang in FEATURE:
            t, s = FEATURE[lang]
            frames.append({"lang": lang, "pill": "", "sub": s, "lines": [[(t, True)]]})
    return frames


def as_brand():
    """No brand block: this set's header art is not made by the compositor."""
    return {"brand": {}}
