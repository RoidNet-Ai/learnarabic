import os, time, requests, jwt
key = os.environ['ASC_KEY_P8']; kid = os.environ['ASC_KEY_ID']; iss = os.environ['ASC_ISSUER_ID']
tok = jwt.encode({'iss': iss, 'iat': int(time.time()), 'exp': int(time.time()) + 1200,
                  'aud': 'appstoreconnect-v1'}, key, algorithm='ES256',
                 headers={'kid': kid, 'typ': 'JWT'})
H = {'Authorization': f'Bearer {tok}', 'Content-Type': 'application/json'}
B = 'https://api.appstoreconnect.apple.com'

def call(m, p, body=None, **kw):
    r = requests.request(m, B + p, headers=H, json=body, params=kw)
    print(m, p, r.status_code, r.text[:1500] if r.status_code >= 300 else '')
    return r

app = call('GET', '/v1/apps', **{'filter[bundleId]': 'com.roidnet.learnarabic'}).json()['data'][0]
aid = app['id']
vers = call('GET', f"/v1/apps/{aid}/appStoreVersions",
            **{'filter[platform]': 'IOS', 'limit': 5, 'include': 'build'}).json()
v = vers['data'][0]
print('version', v['attributes'].get('versionString'), v['attributes'].get('appStoreState'), v['id'])
for inc in vers.get('included', []):
    print('build', inc['attributes'].get('version'), inc['attributes'].get('processingState'))

# Review notes so the reviewer sees the free/paid model and that no account exists.
rd = call('GET', f"/v1/appStoreVersions/{v['id']}/appStoreReviewDetail").json().get('data')
if rd:
    notes = ("No account or login is required. 22 of 60 lessons are free (the first part of every "
             "unit); locked lessons can be opened with a rewarded ad or Pro. Pro subscriptions "
             "and lifetime purchases are submitted with this version. The app works offline; "
             "pronunciation uses the device Arabic text-to-speech voice when available.")
    call('PATCH', f"/v1/appStoreReviewDetails/{rd['id']}",
         {'data': {'type': 'appStoreReviewDetails', 'id': rd['id'],
                   'attributes': {'notes': notes, 'demoAccountRequired': False}}})

sub = call('POST', '/v1/reviewSubmissions',
           {'data': {'type': 'reviewSubmissions', 'attributes': {'platform': 'IOS'},
                     'relationships': {'app': {'data': {'type': 'apps', 'id': aid}}}}})
if sub.status_code >= 300:
    raise SystemExit(1)
sid = sub.json()['data']['id']
print('submission', sid)

def add(rel, typ, rid):
    body = {'data': {'type': 'reviewSubmissionItems',
                     'relationships': {'reviewSubmission': {'data': {'type': 'reviewSubmissions', 'id': sid}},
                                       rel: {'data': {'type': typ, 'id': rid}}}}}
    r = call('POST', '/v1/reviewSubmissionItems', body)
    print('add', rel, rid, r.status_code)
    return r

add('appStoreVersion', 'appStoreVersions', v['id'])
iaps = call('GET', f'/v1/apps/{aid}/inAppPurchasesV2', **{'limit': 50}).json().get('data', [])
for i in iaps:
    print('iap', i['attributes'].get('productId'), i['attributes'].get('state'))
    add('inAppPurchaseV2', 'inAppPurchases', i['id'])
groups = call('GET', f'/v1/apps/{aid}/subscriptionGroups',
              **{'include': 'subscriptions', 'limit': 10}).json()
for g in groups.get('data', []):
    print('group', g['attributes'].get('referenceName'))
    add('subscriptionGroup', 'subscriptionGroups', g['id'])
for inc in groups.get('included', []):
    if inc['type'] == 'subscriptions':
        print('sub', inc['attributes'].get('productId'), inc['attributes'].get('state'))
        add('subscription', 'subscriptions', inc['id'])

items = call('GET', f'/v1/reviewSubmissions/{sid}/items', **{'limit': 50}).json()
print('items', len(items.get('data', [])),
      [i['attributes'].get('state') for i in items.get('data', [])])
r = call('PATCH', f'/v1/reviewSubmissions/{sid}',
         {'data': {'type': 'reviewSubmissions', 'id': sid, 'attributes': {'submitted': True}}})
print('submitted', r.status_code,
      r.json().get('data', {}).get('attributes') if r.status_code < 300 else '')
vers = call('GET', f"/v1/apps/{aid}/appStoreVersions",
            **{'filter[platform]': 'IOS', 'limit': 5}).json()
print('version state now', vers['data'][0]['attributes'].get('appStoreState'),
      vers['data'][0]['attributes'].get('appVersionState'))
