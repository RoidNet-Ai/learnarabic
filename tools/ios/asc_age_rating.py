#!/usr/bin/env python3
"""Read or set the App Store age rating declaration via the ASC API.

Answers mirror docs/store/content-rating.md: an offline Arabic course with
ads and in-app purchases, no objectionable content of any kind. The
declaration is reachable from the appInfo; PATCH sets every questionnaire
attribute explicitly so nothing is left unanswered. Never submits.

Usage: asc_age_rating.py inspect|apply
Auth from env only: ASC_KEY_P8, ASC_KEY_ID, ASC_ISSUER_ID, BUNDLE_ID.
"""
import json
import os
import sys
import time

import jwt
import requests

API = 'https://api.appstoreconnect.apple.com'

BOOLEANS = {
    'advertising': True,  # AdMob ads are shown
    'ageAssurance': False,
    'datingAndRelationships': False,
    'gambling': False,
    'healthOrWellnessTopics': False,
    'lootBox': False,
    'messagingAndChat': False,
    'parentalControls': False,
    'sharedLocation': False,
    'socialMedia': False,
    'socialMediaAgeRestricted': False,
    'unrestrictedWebAccess': False,
    'userGeneratedContent': False,
}
FREQUENCIES = [
    'alcoholTobaccoOrDrugUseOrReferences',
    'contests',
    'gamblingSimulated',
    'gunsOrOtherWeapons',
    'horrorOrFearThemes',
    'matureOrSuggestiveThemes',
    'medicalOrTreatmentInformation',
    'profanityOrCrudeHumor',
    'sexualContentGraphicAndNudity',
    'sexualContentOrNudity',
    'violenceCartoonOrFantasy',
    'violenceRealistic',
    'violenceRealisticProlongedGraphicOrSadistic',
]


class Client:
    def __init__(self):
        self.key = os.environ['ASC_KEY_P8'].strip()
        self.key_id = os.environ['ASC_KEY_ID'].strip()
        self.issuer = os.environ['ASC_ISSUER_ID'].strip()

    def token(self):
        now = int(time.time())
        return jwt.encode({'iss': self.issuer, 'iat': now, 'exp': now + 900,
                           'aud': 'appstoreconnect-v1'},
                          self.key, algorithm='ES256',
                          headers={'kid': self.key_id, 'typ': 'JWT'})

    def call(self, method, path, body=None, **params):
        headers = {'Authorization': 'Bearer ' + self.token()}
        if body is not None:
            headers['Content-Type'] = 'application/json'
        r = requests.request(method, API + path, headers=headers, params=params,
                             data=None if body is None else json.dumps(body))
        if r.status_code >= 300:
            raise RuntimeError('%s %s -> %s %s' % (method, path, r.status_code, r.text[:800]))
        return r.json() if r.content else {}


def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else 'inspect'
    client = Client()
    bundle = os.environ['BUNDLE_ID'].strip()
    apps = client.call('GET', '/v1/apps', **{'filter[bundleId]': bundle, 'limit': 5})['data']
    if not apps:
        raise SystemExit('no app with bundle id %s' % bundle)
    app = apps[0]['id']
    print('app', bundle, app, 'contentRightsDeclaration=',
          apps[0]['attributes'].get('contentRightsDeclaration'))
    infos = client.call('GET', '/v1/apps/%s/appInfos' % app)['data']
    for info in infos:
        print('appInfo', info['id'], info['attributes'].get('appStoreState'),
              'ageRating=', info['attributes'].get('appStoreAgeRating'))
    info_id = infos[0]['id']
    decl = client.call('GET', '/v1/appInfos/%s/ageRatingDeclaration' % info_id)['data']
    print('declaration', decl['id'])
    print(json.dumps(decl['attributes'], indent=2, sort_keys=True))
    if mode != 'apply':
        return 0
    # Lesson content is original; declare no third-party content if unset.
    if not apps[0]['attributes'].get('contentRightsDeclaration'):
        client.call('PATCH', '/v1/apps/%s' % app,
                    {'data': {'type': 'apps', 'id': app, 'attributes': {
                        'contentRightsDeclaration': 'DOES_NOT_USE_THIRD_PARTY_CONTENT'}}})
        print('contentRightsDeclaration set to DOES_NOT_USE_THIRD_PARTY_CONTENT')
    attrs = dict(BOOLEANS)
    attrs.update({name: 'NONE' for name in FREQUENCIES})
    body = client.call('PATCH', '/v1/ageRatingDeclarations/%s' % decl['id'],
                       {'data': {'type': 'ageRatingDeclarations', 'id': decl['id'],
                                 'attributes': attrs}})
    print('patched declaration', body['data']['id'])
    print(json.dumps(body['data']['attributes'], indent=2, sort_keys=True))
    infos = client.call('GET', '/v1/apps/%s/appInfos' % app)['data']
    for info in infos:
        print('after appInfo', info['id'], info['attributes'].get('appStoreState'),
              'ageRating=', info['attributes'].get('appStoreAgeRating'))
    return 0


if __name__ == '__main__':
    sys.exit(main())
