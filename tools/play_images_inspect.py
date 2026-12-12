#!/usr/bin/env python3
"""Read-only Play listing images inspect via an uncommitted edit."""
import json, os, sys
import requests
from google.oauth2 import service_account
from google.auth.transport.requests import Request

PKG = "com.roidnet.learnarabic"
TYPES = ["icon", "featureGraphic", "phoneScreenshots", "sevenInchScreenshots",
         "tenInchScreenshots", "tvBanner", "wearScreenshots"]

creds = service_account.Credentials.from_service_account_file(
    "play-sa.json",
    scopes=["https://www.googleapis.com/auth/androidpublisher"])
creds.refresh(Request())
H = {"Authorization": "Bearer " + creds.token, "Content-Type": "application/json"}
BASE = "https://androidpublisher.googleapis.com/androidpublisher/v3/applications/%s" % PKG

r = requests.post(BASE + "/edits", headers=H, json={})
print("edit insert", r.status_code)
edit = r.json()["id"]
try:
    r = requests.get("%s/edits/%s/listings" % (BASE, edit), headers=H)
    print("listings", r.status_code)
    langs = [l["language"] for l in r.json().get("listings", [])]
    print("LISTING_LANGS", langs)
    for lang in langs:
        for t in TYPES:
            r = requests.get("%s/edits/%s/listings/%s/%s" % (BASE, edit, lang, t),
                             headers=H)
            imgs = r.json().get("images", []) if r.status_code < 300 else []
            print("PLAY_IMAGE lang=%s type=%s status=%d count=%d ids=%s"
                  % (lang, t, r.status_code, len(imgs),
                     [i.get("id") for i in imgs]))
finally:
    r = requests.delete("%s/edits/%s" % (BASE, edit), headers=H)
    print("edit delete (uncommitted)", r.status_code)
