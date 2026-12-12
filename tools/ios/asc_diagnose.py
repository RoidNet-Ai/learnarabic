import os, time, json, requests, jwt
key = os.environ['ASC_KEY_P8']; kid = os.environ['ASC_KEY_ID']; iss = os.environ['ASC_ISSUER_ID']
tok = jwt.encode({'iss': iss, 'iat': int(time.time()), 'exp': int(time.time()) + 1200,
                  'aud': 'appstoreconnect-v1'}, key, algorithm='ES256',
                 headers={'kid': kid, 'typ': 'JWT'})
H = {'Authorization': f'Bearer {tok}', 'Content-Type': 'application/json'}
B = 'https://api.appstoreconnect.apple.com'

def call(m, p, body=None, **kw):
    r = requests.request(m, B + p, headers=H, json=body, params=kw)
    print(f"\n== {m} {p} -> {r.status_code}")
    try:
        print(json.dumps(r.json(), indent=1)[:6000])
    except Exception:
        print(r.text[:2000])
    return r

app = call('GET', '/v1/apps', **{'filter[bundleId]': 'com.roidnet.learnarabic'}).json()['data'][0]
aid = app['id']
print('APP', aid, app['attributes'])
vers = call('GET', f'/v1/apps/{aid}/appStoreVersions',
            **{'filter[platform]': 'IOS', 'limit': 5, 'include': 'build'}).json()
v = vers['data'][0]; vid = v['id']
print('VERSION', v['attributes'])
for inc in vers.get('included', []):
    print('INCLUDED', inc['type'], inc['id'], inc.get('attributes'))
call('GET', f'/v1/appStoreVersions/{vid}/build')
call('GET', f'/v1/apps/{aid}/builds', **{'limit': 5, 'sort': '-uploadedDate'})
call('GET', f'/v1/appStoreVersions/{vid}/appStoreVersionLocalizations', **{'limit': 10})
call('GET', f'/v1/appStoreVersions/{vid}/appStoreReviewDetail')
call('GET', f'/v1/apps/{aid}/appInfos', **{'include': 'appInfoLocalizations,ageRatingDeclaration,primaryCategory,secondaryCategory'})
call('GET', f'/v1/apps/{aid}/reviewSubmissions', **{'filter[platform]': 'IOS', 'limit': 10})
subs = call('GET', f'/v1/apps/{aid}/reviewSubmissions', **{'filter[platform]': 'IOS', 'limit': 10}).json().get('data', [])
for s in subs:
    call('GET', f"/v1/reviewSubmissions/{s['id']}/items", **{'limit': 50})
call('GET', f'/v1/apps/{aid}/inAppPurchasesV2', **{'limit': 50})
call('GET', f'/v1/apps/{aid}/subscriptionGroups', **{'include': 'subscriptions', 'limit': 10})
call('GET', f'/v1/apps/{aid}/appPriceSchedule')
call('GET', f'/v1/apps/{aid}/appAvailabilityV2')
call('GET', f'/v1/apps/{aid}/encryptionDeclarations')
call('GET', f'/v1/apps/{aid}/betaAppReviewDetail')
call('GET', f'/v1/apps/{aid}/appDataUsages')
