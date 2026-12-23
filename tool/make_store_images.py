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
import importlib.util as _ilu
_spec = _ilu.spec_from_file_location(
    "set_config", os.path.join(R, "store", "screenshots", "tools", "set_config.py"))
_cfg = _ilu.module_from_spec(_spec)
_spec.loader.exec_module(_cfg)
caps = {k: list(v) for k, v in _cfg.CAPTIONS.items()}


def refuse_claims():
    """Run the fleet's copy gates before drawing anything.

    Refuses rather than skipping when the sheet is not importable: a gate that
    silently skips is how a free claim shipped in another app's art.
    """
    sheet = os.environ.get("SHEET_DIR") or os.path.abspath(
        os.path.join(R, "..", "roidnet-workflows", "store-sheet"))
    if os.path.isdir(os.path.join(sheet, "store-sheet")):
        sheet = os.path.join(sheet, "store-sheet")
    if not os.path.isdir(os.path.join(sheet, "sheet")):
        raise SystemExit("copy gates not importable: set SHEET_DIR to a "
                         "roidnet-workflows checkout (looked in %s)" % sheet)
    sys.path.insert(0, sheet)
    from sheet import gates
    bad = gates.no_price_claims(_cfg.as_frames()) or []
    if bad:
        for x in (bad if isinstance(bad, (list, tuple)) else [bad]):
            print("REFUSED:", x)
        raise SystemExit(1)
    print("copy gates: clean")

refuse_claims()
for loc in ('en-US','tr-TR','ar'):
    rtl=loc=='ar'; raw='ar' if rtl else ('tr' if loc=='tr-TR' else 'en')
    od=f'{R}/fastlane/metadata/android/{loc}/images'; os.makedirs(od+'/phoneScreenshots',exist_ok=True)
    for i,(f,(t,s)) in enumerate(zip(files,caps[loc]),1):
        frame(f'{S}/{raw}/{f}.png',t,s,f'{od}/phoneScreenshots/{i:02d}.png',pal,ARB if rtl else LAT,ARR if rtl else LATR,rtl=rtl,lang='ar' if rtl else None,crop_top=0)
    ft={'en-US':('Learn Arabic from Zero','Lessons, phrases and quizzes'),'tr-TR':('Sıfırdan Arapça Öğren','Dersler, kalıplar ve testler'),'ar':('تعلّم العربية من الصفر','دروس وعبارات واختبارات')}[loc]
    feature(f'{R}/assets/icon/icon.png',ft[0],ft[1],[f'{S}/{raw}/01_home.png',f'{S}/{raw}/03_greetings.png'],f'{od}/featureGraphic.png',pal,ARB if rtl else LAT,ARR if rtl else LATR,rtl=rtl,lang='ar' if rtl else None)
print('ok')
