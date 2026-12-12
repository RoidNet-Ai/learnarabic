#!/usr/bin/env python3
"""Read-only deep inspect: version/build/review state + preview (header) sets."""
import json, os, sys, time
import jwt, requests

API = "https://api.appstoreconnect.apple.com"
BUNDLE_ID = os.environ.get("BUNDLE_ID", "com.roidnet.learnarabic")
WANT = os.environ.get("ASC_VERSION", "1.1.1")

class Client:
    def __init__(self):
        self.key, self.kid, self.iss = (os.environ["ASC_KEY_P8"],
            os.environ["ASC_KEY_ID"], os.environ["ASC_ISSUER_ID"])
    def token(self):
        now = int(time.time())
        return jwt.encode({"iss": self.iss, "iat": now, "exp": now + 900,
                           "aud": "appstoreconnect-v1"}, self.key,
                          algorithm="ES256", headers={"kid": self.kid, "typ": "JWT"})
    def get(self, url, **params):
        r = requests.get(url, headers={"Authorization": "Bearer " + self.token()},
                         params=params or None)
        print("GET", url.replace(API, ""), r.status_code)
        if r.status_code >= 300:
            print("ERRBODY", r.text[:600]); return {}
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
    app = apps[0]["id"]
    versions = c.all("/v1/apps/%s/appStoreVersions" % app,
                     **{"filter[platform]": "IOS", "limit": 50})
    target = [v for v in versions if v["attributes"].get("versionString") == WANT][0]
    print("VERSION_ATTRS", json.dumps(target["attributes"], ensure_ascii=False))
    ver = target["id"]
    build = c.get(API + "/v1/appStoreVersions/%s/build" % ver).get("data")
    print("BUILD_ATTRS", json.dumps(build["attributes"] if build else None,
                                    ensure_ascii=False))
    subs = c.all("/v1/apps/%s/reviewSubmissions" % app,
                 **{"filter[platform]": "IOS", "limit": 50})
    for s in subs:
        print("REVIEW_SUBMISSION", s["id"],
              json.dumps(s["attributes"], ensure_ascii=False))
        items = c.all("/v1/reviewSubmissions/%s/items" % s["id"], **{"limit": 50})
        for it in items:
            print("REVIEW_ITEM", json.dumps(it, ensure_ascii=False)[:800])
    locs = c.all("/v1/appStoreVersions/%s/appStoreVersionLocalizations" % ver,
                 **{"limit": 50})
    for loc in locs:
        locale = loc["attributes"].get("locale")
        previews = c.all(
            "/v1/appStoreVersionLocalizations/%s/appPreviewSets" % loc["id"],
            **{"limit": 50})
        if not previews:
            print("PREVIEW locale=%s NO SETS (no header/preview asset)" % locale)
        for ps in previews:
            ptype = ps["attributes"].get("previewType")
            vids = c.all("/v1/appPreviewSets/%s/appPreviews" % ps["id"],
                         **{"limit": 50})
            for vid in vids:
                a = vid["attributes"]
                print("PREVIEW locale=%s type=%s file=%s state=%s"
                      % (locale, ptype, a.get("fileName"),
                         (a.get("assetDeliveryState") or {}).get("state")))
            print("PREVIEWS locale=%s type=%s count=%d" % (locale, ptype, len(vids)))
    return 0

if __name__ == "__main__":
    sys.exit(main())
