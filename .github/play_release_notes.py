import json,sys
from google.oauth2 import service_account
from google.auth.transport.requests import AuthorizedSession
PKG='com.roidnet.learnarabic'
mode=sys.argv[1] if len(sys.argv)>1 else 'probe'
creds=service_account.Credentials.from_service_account_file('play-sa.json',scopes=['https://www.googleapis.com/auth/androidpublisher'])
s=AuthorizedSession(creds); B=f'https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PKG}'
def show(label,r,limit=3000):
    print(label,r.status_code); print(r.text[:limit])
def production(eid):
    r=s.get(f'{B}/edits/{eid}/tracks/production'); print('PRODUCTION_GET',r.status_code)
    tr=r.json(); print(json.dumps(tr,ensure_ascii=False)[:4000]); return tr
if mode=='datasafety':
    csv=open('store/data_safety.csv',encoding='utf-8').read()
    show('DATASAFETY_POST',s.post(B+'/dataSafety',json={'safetyLabels':csv}))
    sys.exit(0)
e=s.post(B+'/edits',json={}); print('EDIT',e.status_code); eid=e.json()['id']
show('DETAILS',s.get(f'{B}/edits/{eid}/details'),800)
r=s.get(f'{B}/edits/{eid}/listings'); print('LISTINGS',r.status_code,[x.get('language') for x in r.json().get('listings',[])])
for lang in ('en-US','ar','tr-TR'):
    for it in ('icon','featureGraphic','phoneScreenshots','sevenInchScreenshots','tenInchScreenshots'):
        r=s.get(f'{B}/edits/{eid}/listings/{lang}/{it}')
        print('IMAGE',lang,it,r.status_code,len(r.json().get('images',[])) if r.status_code==200 else r.text[:200])
r=s.get(f'{B}/edits/{eid}/bundles'); print('BUNDLES',r.status_code,[b.get('versionCode') for b in r.json().get('bundles',[])])
show('DATASAFETY_GET',s.get(B+'/dataSafety'),500)
tr=production(eid)
rels=tr.get('releases',[])
print('RELEASE_NOTES_BEFORE',json.dumps([r.get('releaseNotes') for r in rels],ensure_ascii=False))
if mode=='probe':
    s.delete(f'{B}/edits/{eid}'); print('PROBE_DONE edit deleted'); sys.exit(0)
# apply: write release notes from repo changelogs, preserve release identity
notes=[]
for lang in ('en-US','ar','tr-TR'):
    txt=open(f'fastlane/metadata/android/{lang}/changelogs/default.txt',encoding='utf-8').read().strip()
    assert len(txt)<=500,(lang,len(txt))
    notes.append({'language':lang,'text':txt}); print('NOTE',lang,len(txt))
rel=dict(rels[0]); rel['releaseNotes']=notes
body={'track':'production','releases':[rel]}
r=s.put(f'{B}/edits/{eid}/tracks/production',json=body); show('TRACK_PUT',r)
if r.status_code>=300: sys.exit(1)
r=s.post(f'{B}/edits/{eid}:validate'); show('VALIDATE',r)
r=s.post(f'{B}/edits/{eid}:commit',params={'changesNotSentForReview':'false'}); show('COMMIT_SEND_FOR_REVIEW',r)
if r.status_code>=300: sys.exit(1)
e2=s.post(B+'/edits',json={}); eid2=e2.json()['id']
tr2=production(eid2)
print('RELEASE_NOTES_AFTER',json.dumps([r.get('releaseNotes') for r in tr2.get('releases',[])],ensure_ascii=False))
s.delete(f'{B}/edits/{eid2}')
