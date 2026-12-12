#!/usr/bin/env python3
"""Build store/ios/screenshots/<locale>/<DISPLAY_TYPE>/*.png from the real
framed Apple screenshots in store/frames/apple/{ar,en,tr}, letterboxed onto
each required canvas without altering the UI pixels' aspect. No fake UI is
drawn. Run by ios_publish.yml before publishing; output is not committed,
the sources are.

The app targets iPhone and iPad (TARGETED_DEVICE_FAMILY = "1,2"), so both
the 6.7-inch iPhone set and the 13-inch iPad set are required by App Store
Connect.
"""
import os
from PIL import Image

DISPLAY_TYPES = {
    "APP_IPHONE_67": (1290, 2796),        # 6.7-inch iPhone
    "APP_IPAD_PRO_3GEN_129": (2064, 2752),  # 13-inch iPad
}
LOCALES = {  # ASC locale -> source dir
    "ar-SA": "store/frames/apple/ar",
    "en-US": "store/frames/apple/en",
    "tr": "store/frames/apple/tr",
}

def canvas(src, w, h):
    im = Image.open(src).convert("RGB")
    if im.size == (w, h):
        return im
    scale = min(w / im.width, h / im.height)
    resized = im.resize((round(im.width * scale), round(im.height * scale)), Image.LANCZOS)
    # Background from the screenshot's own top-left pixel, no invented art.
    out = Image.new("RGB", (w, h), im.getpixel((0, 0)))
    out.paste(resized, ((w - resized.width) // 2, (h - resized.height) // 2))
    return out

def main():
    for locale, src_dir in LOCALES.items():
        if not os.path.isdir(src_dir):
            print(locale, "no source screenshots, skipped")
            continue
        files = sorted(f for f in os.listdir(src_dir) if f.lower().endswith(".png"))[:10]
        for display_type, (w, h) in DISPLAY_TYPES.items():
            dst = os.path.join("store/ios/screenshots", locale, display_type)
            os.makedirs(dst, exist_ok=True)
            for i, name in enumerate(files, 1):
                canvas(os.path.join(src_dir, name), w, h).save(
                    os.path.join(dst, f"{i:02d}.png"))
            print(locale, display_type, len(files), "screenshots from", src_dir)

if __name__ == "__main__":
    main()
