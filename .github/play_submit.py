import json,os,sys
from google.oauth2 import service_account
from google.auth.transport.requests import AuthorizedSession
PKG='com.roidnet.learnarabic'; CODE=sys.argv[1]
creds=service_account.Credentials.from_service_account_file('play-sa.json',scopes=['https://www.googleapis.com/auth/androidpublisher'])
s=AuthorizedSession(creds); B=f'https://androidpublisher.googleapis.com/androidpublisher/v3/applications/{PKG}'
r=s.post(f'{B}/edits'); print('edit',r.status_code); eid=r.json()['id']
for status in ('completed','draft'):
    r=s.put(f'{B}/edits/{eid}/tracks/production',json={'track':'production','releases':[{'name':'1.1.1','versionCodes':[CODE],'status':status}]})
    print('track',status,r.status_code,r.text[:300])
    if r.status_code<300: break
r=s.post(f'{B}/edits/{eid}:commit'); print('commit',r.status_code,r.text[:500])
