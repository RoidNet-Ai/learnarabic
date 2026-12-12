#!/usr/bin/env python3
"""Read-only: list actual App Store screenshots on the current iOS version.

For every version localization and screenshotDisplayType, prints the real
screenshot count plus each screenshot's file name, size, pixel dimensions
(from imageAsset) and assetDeliveryState. Writes nothing to Apple.
"""
import json
import os
import sys
import time

import jwt
import requests

API = "https://api.appstoreconnect.apple.com"
BUNDLE_ID = os.environ.get("BUNDLE_ID", "com.roidnet.learnarabic")
WANT_VERSION = os.environ.get("ASC_VERSION", "1.1.1")


class Client:
    def __init__(self):
        self.key = os.environ["ASC_KEY_P8"]
        self.key_id = os.environ["ASC_KEY_ID"]
        self.issuer = os.environ["ASC_ISSUER_ID"]

    def token(self):
        now = int(time.time())
        return jwt.encode(
            {"iss": self.issuer, "iat": now, "exp": now + 900,
             "aud": "appstoreconnect-v1"},
            self.key, algorithm="ES256",
            headers={"kid": self.key_id, "typ": "JWT"})

    def get(self, url, **params):
        r = requests.get(url, headers={"Authorization": "Bearer " + self.token()},
                         params=params or None)
        if r.status_code >= 300:
            raise RuntimeError("GET %s -> %s %s" % (url, r.status_code, r.text[:500]))
        return r.json()

    def all(self, path, **params):
        out, url, first = [], API + path, True
        while url:
            body = self.get(url, **params) if first else self.get(url)
            first = False
            out += body.get("data", [])
            url = (body.get("links") or {}).get("next")
        return out


def main():
    c = Client()
    apps = c.all("/v1/apps", **{"filter[bundleId]": BUNDLE_ID, "limit": 5})
    if not apps:
        raise SystemExit("no app with bundle id %s" % BUNDLE_ID)
    app = apps[0]["id"]
    print("APP id=%s bundle=%s" % (app, BUNDLE_ID))

    versions = c.all("/v1/apps/%s/appStoreVersions" % app,
                     **{"filter[platform]": "IOS", "limit": 50})
    target = None
    for v in versions:
        a = v["attributes"]
        print("VERSION %s state=%s id=%s" % (a.get("versionString"),
                                             a.get("appStoreState"), v["id"]))
        if a.get("versionString") == WANT_VERSION:
            target = v
    if target is None:
        raise SystemExit("version %s not found" % WANT_VERSION)
    ver = target["id"]
    print("TARGET version=%s state=%s" % (WANT_VERSION,
                                          target["attributes"].get("appStoreState")))

    build = c.get(API + "/v1/appStoreVersions/%s/build" % ver).get("data")
    if build:
        ba = build["attributes"]
        print("BUILD version=%s processingState=%s" % (ba.get("version"),
                                                       ba.get("processingState")))
    else:
        print("BUILD none attached")

    summary = {}
    locs = c.all("/v1/appStoreVersions/%s/appStoreVersionLocalizations" % ver,
                 **{"limit": 50})
    for loc in locs:
        locale = loc["attributes"].get("locale")
        sets = c.all("/v1/appStoreVersionLocalizations/%s/appScreenshotSets" % loc["id"],
                     **{"limit": 50})
        if not sets:
            print("SHOTS locale=%s NO SETS" % locale)
            summary[locale] = {}
            continue
        for s in sets:
            dtype = s["attributes"].get("screenshotDisplayType")
            shots = c.all("/v1/appScreenshotSets/%s/appScreenshots" % s["id"],
                          **{"limit": 50})
            states = []
            for shot in shots:
                a = shot["attributes"]
                asset = a.get("imageAsset") or {}
                delivery = a.get("assetDeliveryState") or {}
                states.append(delivery.get("state"))
                print("SHOT locale=%s type=%s file=%s size=%s dims=%sx%s state=%s errors=%s"
                      % (locale, dtype, a.get("fileName"), a.get("fileSize"),
                         asset.get("width"), asset.get("height"),
                         delivery.get("state"), delivery.get("errors")))
            print("SHOTS locale=%s type=%s count=%d states=%s"
                  % (locale, dtype, len(shots), ",".join(str(x) for x in states)))
            summary.setdefault(locale, {})[dtype] = {
                "count": len(shots), "states": states}
    print("SUMMARY " + json.dumps(summary, ensure_ascii=False, sort_keys=True))
    return 0


if __name__ == "__main__":
    sys.exit(main())
