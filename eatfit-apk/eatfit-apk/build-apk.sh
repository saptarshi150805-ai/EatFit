#!/usr/bin/env bash
set -e
npm install
[ -d android ] || npx cap add android

# --- App icon: write launcher icons directly from assets/icon-only.png ---
pip install --quiet pillow
python3 - <<'PY'
from PIL import Image
import os
src = Image.open('assets/icon-only.png').convert('RGBA')
res = 'android/app/src/main/res'
for d, fg, lg in [('mdpi',108,48),('hdpi',162,72),('xhdpi',216,96),('xxhdpi',324,144),('xxxhdpi',432,192)]:
    p = f'{res}/mipmap-{d}/'
    os.makedirs(p, exist_ok=True)
    c = Image.new('RGBA', (fg, fg), (0, 0, 0, 0))
    s = int(fg * 0.66)
    im = src.resize((s, s), Image.LANCZOS)
    c.paste(im, ((fg - s) // 2, (fg - s) // 2), im)
    c.save(p + 'ic_launcher_foreground.png')
    l = src.resize((lg, lg), Image.LANCZOS)
    l.save(p + 'ic_launcher.png')
    l.save(p + 'ic_launcher_round.png')
os.makedirs(res + '/values', exist_ok=True)
open(res + '/values/ic_launcher_background.xml', 'w').write(
    '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n    <color name="ic_launcher_background">#0B4A33</color>\n</resources>\n')
PY

# --- Permissions ---
M=android/app/src/main/AndroidManifest.xml
for perm in CAMERA READ_MEDIA_IMAGES; do
  grep -q "android.permission.$perm" $M || sed -i "s#</manifest>#    <uses-permission android:name=\"android.permission.$perm\" />\n</manifest>#" $M
done
grep -q "READ_EXTERNAL_STORAGE" $M || sed -i 's#</manifest>#    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="32" />\n</manifest>#' $M

npx cap sync android
cd android && ./gradlew assembleDebug
echo; echo "APK ready: android/app/build/outputs/apk/debug/app-debug.apk"
