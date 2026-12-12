#!/usr/bin/env python3
"""Frame real app goldens (test/screenshots/<lang>) into 10 store screenshots
per locale for Apple (1290x2796) and Play phone/tablet. No fake UI: the phone
image is the actual rendered app screen; only headline + background are added.
"""
import os
from PIL import Image, ImageDraw, ImageFont, features

SHOTS = ['01_home', '02_letters', '03_greetings', '04_greetings_more',
         '05_grammar_lesson', '06_grammar_note', '07_quiz', '09_practice',
         '10_units', '08_settings']
HEAD = {
 'en': [('60 lessons: alphabet to talk', 'A clear path from the first letter'),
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
        ('Dilin, temanın', 'İngilizce, Arapça ve Türkçe')],
}
FONTS = {'en': 'assets/fonts/firasans/FiraSans-Bold.ttf',
         'tr': 'assets/fonts/firasans/FiraSans-Bold.ttf',
         'ar': 'assets/fonts/almarai/Almarai-ExtraBold.ttf'}
FONTS_R = {'en': 'assets/fonts/firasans/FiraSans-Regular.ttf',
           'tr': 'assets/fonts/firasans/FiraSans-Regular.ttf',
           'ar': 'assets/fonts/almarai/Almarai-Regular.ttf'}
RAQM = features.check('raqm')

def shape(text, lang):
    if lang == 'ar' and not RAQM:
        import arabic_reshaper
        from bidi.algorithm import get_display
        return get_display(arabic_reshaper.reshape(text))
    return text

def wrap(draw, text, font, max_w, lang):
    words, lines, cur = text.split(), [], ''
    for w in words:
        t = (cur + ' ' + w).strip()
        if draw.textlength(shape(t, lang), font=font) <= max_w or not cur:
            cur = t
        else:
            lines.append(cur); cur = w
    if cur:
        lines.append(cur)
    return lines

def frame(shot_path, lang, head, sub, W, H):
    top, bottom = (36, 16, 77), (84, 44, 128)
    img = Image.new('RGB', (W, H), top)
    d = ImageDraw.Draw(img)
    for y in range(H):
        t = y / H
        d.line([(0, y), (W, y)], fill=tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3)))
    scale = W / 1290
    hf = ImageFont.truetype(FONTS[lang], int(92 * scale))
    sf = ImageFont.truetype(FONTS_R[lang], int(46 * scale))
    x = int(70 * scale); y = int(100 * scale)
    rtl = lang == 'ar'
    for line in wrap(d, head, hf, W - 2 * x, lang)[:2]:
        d.text((W - x if rtl else x, y), shape(line, lang), font=hf, fill='white',
               anchor='ra' if rtl else 'la',
               direction='rtl' if rtl and RAQM else None, language='ar' if rtl else None)
        y += int(112 * scale)
    y += int(8 * scale)
    d.text((W - x if rtl else x, y), shape(sub, lang), font=sf, fill=(216, 200, 240),
           anchor='ra' if rtl else 'la',
           direction='rtl' if rtl and RAQM else None, language='ar' if rtl else None)
    y += int(78 * scale)
    bar_w = int(120 * scale)
    d.rounded_rectangle([W - x - bar_w if rtl else x, y,
                         W - x if rtl else x + bar_w, y + int(12 * scale)],
                        radius=int(6 * scale), fill=(245, 197, 66))
    shot = Image.open(shot_path).convert('RGB')
    pw = int(W * 0.82)
    ph = round(shot.height * pw / shot.width)
    shot = shot.resize((pw, ph), Image.LANCZOS)
    px, py = (W - pw) // 2, y + int(60 * scale)
    mask = Image.new('L', (pw, ph), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, pw, ph], radius=int(56 * scale), fill=255)
    border = Image.new('RGB', (pw + 16, ph + 16), (10, 10, 14))
    bmask = Image.new('L', border.size, 0)
    ImageDraw.Draw(bmask).rounded_rectangle([0, 0, border.width, border.height],
                                            radius=int(64 * scale), fill=255)
    img.paste(border, (px - 8, py - 8), bmask)
    img.paste(shot, (px, py), mask)
    return img

def main():
    play_locale = {'en': 'en-US', 'ar': 'ar', 'tr': 'tr-TR'}
    for lang in ('en', 'ar', 'tr'):
        for i, name in enumerate(SHOTS, 1):
            src = f'test/screenshots/{lang}/{name}.png'
            head, sub = HEAD[lang][i - 1]
            outs = [
                (f'store/frames/apple/{lang}/{i:02d}.png', 1290, 2796),
                (f'fastlane/metadata/android/{play_locale[lang]}/images/phoneScreenshots/{i:02d}.png', 1080, 1920),
                (f'fastlane/metadata/android/{play_locale[lang]}/images/sevenInchScreenshots/{i:02d}.png', 1200, 1920),
                (f'fastlane/metadata/android/{play_locale[lang]}/images/tenInchScreenshots/{i:02d}.png', 1600, 2560),
            ]
            for path, w, h in outs:
                os.makedirs(os.path.dirname(path), exist_ok=True)
                frame(src, lang, head, sub, w, h).save(path)
            print(lang, i, name)

if __name__ == '__main__':
    main()
