import sys,os
_HERE=os.path.dirname(os.path.abspath(__file__))
R=os.path.dirname(_HERE)
sys.path.insert(0,_HERE)
from frame_lib import *
pal=dict(bg1=(44,22,74),bg2=(122,72,170),accent=(255,214,102),fg=(255,255,255),fg2=(232,218,246))
LAT=f'{R}/assets/fonts/firasans/FiraSans-Bold.ttf'; LATR=f'{R}/assets/fonts/firasans/FiraSans-Regular.ttf'
ARB=f'{R}/assets/fonts/almarai/Almarai-ExtraBold.ttf'; ARR=f'{R}/assets/fonts/almarai/Almarai-Regular.ttf'
S=f'{R}/test/screenshots'
files=['01_home','02_letters','03_greetings','04_greetings_more','05_grammar_lesson','06_grammar_note','07_quiz','08_settings']
caps={
'en-US':[('From the alphabet to dialects','A clear path from the first letter'),('Learn the letters one by one','Examples with transliteration'),('Real phrases with meaning','Arabic script, sounds like, English'),('Greetings and replies','Learn them in pairs, like locals do'),('Grammar in plain words','Short notes right inside each lesson'),('Masculine, feminine and more','Tips where you need them'),('Quick quiz after every lesson','Check what you just learned'),('Works offline, light and dark','Study anywhere on your phone')],
'tr-TR':[('Alfabeden lehçelere dersler','İlk harften başlayan net bir yol'),('Harfleri tek tek öğren','Okunuşlu örneklerle'),('Anlamıyla gerçek kalıplar','Arapça yazı, okunuş, anlam'),('Selamlaşma ve cevapları','Çiftler halinde öğren'),('Dilbilgisi sade anlatımla','Her dersin içinde kısa notlar'),('Eril, dişil ve daha fazlası','İhtiyacın olan yerde ipuçları'),('Her dersten sonra mini test','Öğrendiklerini hemen sına'),('İnternetsiz, açık ve koyu tema','Telefonunda her yerde çalış')],
'ar':[('دروس من الحروف إلى اللهجات','طريق واضح من الحرف الأول'),('تعلّم الحروف واحداً واحداً','أمثلة مع النطق بالحروف اللاتينية'),('عبارات حقيقية بمعانيها','الخط العربي والنطق والمعنى'),('التحيات وردودها','تعلّمها في أزواج كما يفعل أهلها'),('القواعد بكلمات بسيطة','ملاحظات قصيرة داخل كل درس'),('المذكر والمؤنث وأكثر','نصائح في المكان الذي تحتاجها'),('اختبار سريع بعد كل درس','تأكد مما تعلمته للتو'),('بدون إنترنت، فاتح وداكن','ادرس في أي مكان على هاتفك')]}
for loc in ('en-US','tr-TR','ar'):
    rtl=loc=='ar'; raw='ar' if rtl else ('tr' if loc=='tr-TR' else 'en')
    od=f'{R}/fastlane/metadata/android/{loc}/images'; os.makedirs(od+'/phoneScreenshots',exist_ok=True)
    for i,(f,(t,s)) in enumerate(zip(files,caps[loc]),1):
        frame(f'{S}/{raw}/{f}.png',t,s,f'{od}/phoneScreenshots/{i:02d}.png',pal,ARB if rtl else LAT,ARR if rtl else LATR,rtl=rtl,lang='ar' if rtl else None,crop_top=0)
    ft={'en-US':('Learn Arabic from Zero','Lessons, phrases and quizzes'),'tr-TR':('Sıfırdan Arapça Öğren','Dersler, kalıplar ve testler'),'ar':('تعلّم العربية من الصفر','دروس وعبارات واختبارات')}[loc]
    feature(f'{R}/assets/icon/icon.png',ft[0],ft[1],[f'{S}/{raw}/01_home.png',f'{S}/{raw}/03_greetings.png'],f'{od}/featureGraphic.png',pal,ARB if rtl else LAT,ARR if rtl else LATR,rtl=rtl,lang='ar' if rtl else None)
print('ok')
