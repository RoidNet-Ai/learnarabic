import json,os,sys
from google.oauth2 import service_account
from google.auth.transport.requests import AuthorizedSession
PKG='com.roidnet.learnarabic'; CODE=sys.argv[1]
creds=service_account.Credentials.from_service_account_file('play-sa.json',scopes=['https://www.googleapis.com/auth/androidpublisher'])
s=AuthorizedSession(creds); B=f'https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PKG}'
r=s.post(f'{B}/edits'); print('edit',r.status_code); eid=r.json()['id']
# Read-only completeness signals the API exposes
for label,path in [('details',f'/edits/{eid}/details'),('listings',f'/edits/{eid}/listings')]:
    r=s.get(B+path); print(label,r.status_code,r.text[:600])
r=s.get(f'{B}/dataSafety'); print('dataSafety',r.status_code,r.text[:600])
for status in ('draft','completed'):
    r=s.put(f'{B}/edits/{eid}/tracks/production',json={'track':'production','releases':[{'name':'1.1.1','versionCodes':[CODE],'status':status}]})
    print('track',status,r.status_code,r.text[:300])
    if r.status_code<300: break
r=s.post(f'{B}/edits/{eid}:validate'); print('validate',r.status_code,r.text[:2000])
# Explicitly send changes for review: a plain commit leaves them
# "Changes not yet submitted" in Play Console.
r=s.post(f'{B}/edits/{eid}:commit',params={'changesNotSentForReview':'false'})
print('COMMIT_SEND_FOR_REVIEW',r.status_code,r.text[:1000])
if r.status_code>=300: sys.exit(1)
# Verify state after commit in a fresh edit
r=s.post(f'{B}/edits'); eid2=r.json()['id']
t=s.get(f'{B}/edits/{eid2}/tracks'); print('TRACKS_AFTER',t.status_code)
for tr in t.json().get('tracks',[]):
    print('TRACK',tr['track'],[(x.get('status'),x.get('versionCodes'),x.get('name')) for x in tr.get('releases',[])])
s.delete(f'{B}/edits/{eid2}')
