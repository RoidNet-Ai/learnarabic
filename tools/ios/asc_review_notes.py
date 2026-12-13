import os, time, json, requests, jwt

NOTES = """Hello App Review team,

Purpose and audience: Learn Arabic: Alphabet to Talk teaches Arabic from the alphabet to everyday conversation for adult beginners (English, Arabic, and Turkish speakers). The course has 60 lessons in 5 units (script, basics, grammar, daily life, and clearly labeled Egyptian/Gulf/Levantine dialect lessons), 720 phrases, 480 quiz questions, and a short dialogue in every lesson, with matching, fill-in-the-blank, word-order, listening, and writing practice.

Access: No account, login, or demo credentials are required. All lesson content is bundled in the app and works offline. Interface languages are English, Arabic, and Turkish (changeable in Settings). Pronunciation uses the device's installed Arabic text-to-speech voice; if no Arabic voice is installed, the app shows an explanatory message and transliteration instead of playing audio.

Free vs paid content: 22 of the 60 lessons are free (the first ~35% of every unit, 176 questions) and open immediately. Locked lessons show a lock icon; tapping one offers (a) watching one rewarded ad to open that single lesson (maximum 3 ad-unlocked lessons per day; the final lesson cannot be ad-unlocked), or (b) the Pro paywall. The paywall is also reachable from the Pro entry on the home screen and in Settings.

Products (all submitted with this version; every product grants the same Pro entitlement, unlocking all 60 lessons and removing all ads):
- com.roidnet.learnarabic.pro_weekly, pro_monthly, pro_yearly, pro_yrdisc: auto-renewable subscriptions (weekly/monthly/yearly; pro_yrdisc is a discounted yearly welcome offer).
- com.roidnet.learnarabic.pro_lifetime and pro_lifetime_discount: one-time non-consumable lifetime purchases (the discount variant is the welcome offer).
Restore Purchases is available on the paywall.

External services: Google AdMob (banner, interstitial, app-open, rewarded, and native ads shown to free users only; Pro users see no ads), RevenueCat for subscription and entitlement management, and on-device text-to-speech. There is no user-generated content, no chat, and no location use.

Regional differences: none. The same content and features are available in all territories; dialect lessons are labeled by dialect and compared with Modern Standard Arabic. Prices are localized by the App Store.

Thank you."""

key = os.environ['ASC_KEY_P8']; kid = os.environ['ASC_KEY_ID']; iss = os.environ['ASC_ISSUER_ID']
tok = jwt.encode({'iss': iss, 'iat': int(time.time()), 'exp': int(time.time()) + 1200,
                  'aud': 'appstoreconnect-v1'}, key, algorithm='ES256',
                 headers={'kid': kid, 'typ': 'JWT'})
H = {'Authorization': f'Bearer {tok}', 'Content-Type': 'application/json'}
B = 'https://api.appstoreconnect.apple.com'

def call(m, p, body=None, **kw):
    r = requests.request(m, B + p, headers=H, json=body, params=kw)
    print(f"== {m} {p} -> {r.status_code}")
    try:
        print(json.dumps(r.json(), indent=1)[:4000])
    except Exception:
        print(r.text[:2000])
    return r

app = call('GET', '/v1/apps', **{'filter[bundleId]': 'com.roidnet.learnarabic'}).json()['data'][0]
aid = app['id']
vers = call('GET', f'/v1/apps/{aid}/appStoreVersions',
            **{'filter[platform]': 'IOS', 'limit': 5, 'include': 'build'}).json()
v = vers['data'][0]; vid = v['id']
print('VERSION', v['attributes'].get('versionString'), v['attributes'].get('appStoreState'),
      v['attributes'].get('appVersionState'))
for inc in vers.get('included', []):
    print('BUILD', inc['attributes'].get('version'), inc['attributes'].get('processingState'))

detail = call('GET', f'/v1/appStoreVersions/{vid}/appStoreReviewDetail').json()['data']
did = detail['id']
print('REVIEW_DETAIL_ID', did)
print('NOTES_BEFORE', repr(detail['attributes'].get('notes')))

body = {'data': {'type': 'appStoreReviewDetails', 'id': did,
                 'attributes': {'notes': NOTES, 'demoAccountRequired': False}}}
r = call('PATCH', f'/v1/appStoreReviewDetails/{did}', body)
print('PATCH_STATUS', r.status_code)

after = call('GET', f'/v1/appStoreVersions/{vid}/appStoreReviewDetail').json()['data']
print('NOTES_AFTER', repr(after['attributes'].get('notes')))
print('NOTES_MATCH', after['attributes'].get('notes') == NOTES)
v2 = call('GET', f'/v1/appStoreVersions/{vid}').json()['data']
print('VERSION_AFTER', v2['attributes'].get('versionString'),
      v2['attributes'].get('appStoreState'), v2['attributes'].get('appVersionState'))
