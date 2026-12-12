#!/usr/bin/env python3
"""Push store credentials from CI secrets into RevenueCat (API v2).

Values come only from the environment (GitHub Actions secrets) and are
never printed. Only HTTP status and the configured-flags RevenueCat
reports back are logged.
"""
import json
import os
import sys

import requests

API = 'https://api.revenuecat.com/v2'
PROJECT = os.environ.get('RC_PROJECT_ID', 'proj07d65781')
IOS_APP = os.environ.get('RC_IOS_APP_ID', 'appc65ab5794b')
ANDROID_APP = os.environ.get('RC_ANDROID_APP_ID', 'app2fb518e4a8')


def call(method, path, body=None):
    headers = {'Authorization': 'Bearer ' + os.environ['REVENUECAT_DEV_KEY'],
               'Content-Type': 'application/json'}
    r = requests.request(method, API + path, headers=headers,
                         data=None if body is None else json.dumps(body),
                         timeout=60)
    print(method, path, '->', r.status_code)
    if r.status_code >= 300:
        # Error bodies name fields, never secret values.
        print(r.text[:600])
        raise SystemExit(1)
    return r.json() if r.content else {}


def flags(app):
    store = app.get('app_store') or app.get('play_store') or {}
    return {k: v for k, v in store.items() if k.endswith('_configured')
            or k == 'app_store_connect_vendor_number'}


def main():
    missing = [n for n in ('REVENUECAT_DEV_KEY', 'ASC_KEY_P8', 'ASC_KEY_ID',
                           'ASC_ISSUER_ID', 'ASC_SUBSCRIPTION_KEY_P8',
                           'ASC_SUBSCRIPTION_KEY_ID',
                           'ASC_SUBSCRIPTION_ISSUER_ID')
               if not os.environ.get(n, '').strip()]
    if missing:
        raise SystemExit('missing CI secrets: %s' % ', '.join(missing))

    ios = call('POST', '/projects/%s/apps/%s' % (PROJECT, IOS_APP), {
        'app_store': {
            'bundle_id': 'com.roidnet.learnarabic',
            'app_store_connect_api_key': os.environ['ASC_KEY_P8'].strip(),
            'app_store_connect_api_key_id': os.environ['ASC_KEY_ID'].strip(),
            'app_store_connect_api_key_issuer': os.environ['ASC_ISSUER_ID'].strip(),
            'subscription_private_key': os.environ['ASC_SUBSCRIPTION_KEY_P8'].strip(),
            'subscription_key_id': os.environ['ASC_SUBSCRIPTION_KEY_ID'].strip(),
            'subscription_key_issuer': os.environ['ASC_SUBSCRIPTION_ISSUER_ID'].strip(),
            'app_store_connect_vendor_number': os.environ.get('ASC_VENDOR_NUMBER', '').strip() or None,
        }})
    print('ios flags after update:', flags(ios))

    play_json = os.environ.get('PLAY_SA_JSON', '').strip()
    if play_json:
        android = call('POST', '/projects/%s/apps/%s' % (PROJECT, ANDROID_APP), {
            'play_store': {
                'package_name': 'com.roidnet.learnarabic',
                'play_service_account_credentials_json': play_json,
            }})
        print('android flags after update:', flags(android))

    apps = call('GET', '/projects/%s/apps?limit=20' % PROJECT)
    for app in apps.get('items', []):
        print(app['name'], app['type'], flags(app))
    return 0


if __name__ == '__main__':
    sys.exit(main())
