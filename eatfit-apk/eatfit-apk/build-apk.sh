#!/usr/bin/env bash
set -e
npm install
[ -d android ] || npx cap add android
npx @capacitor/assets generate --android --assetPath assets
M=android/app/src/main/AndroidManifest.xml
for perm in CAMERA READ_MEDIA_IMAGES; do
  grep -q "android.permission.$perm" $M || sed -i "s#</manifest>#    <uses-permission android:name=\"android.permission.$perm\" />\n</manifest>#" $M
done
grep -q "READ_EXTERNAL_STORAGE" $M || sed -i 's#</manifest>#    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="32" />\n</manifest>#' $M
npx cap sync android
cd android && ./gradlew assembleDebug
echo; echo "APK ready: android/app/build/outputs/apk/debug/app-debug.apk"
