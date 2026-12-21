# EatFit – APK build guide

## 1. Deploy the server (holds your AI key)
1. Get a free Gemini API key at aistudio.google.com/apikey.
2. Deploy the `server/` folder to Render / Railway / Fly (Node 18+).
   Environment variables:
   - `GEMINI_API_KEY` = your key
   - `APP_TOKEN` = any secret word (e.g. `eatfit-123`)
   Start command: `npm start`
3. Copy the https URL it gives you.

## 2. Point the app at it
Edit `www/config.js`: set `EATFIT_API` to that URL and `EATFIT_TOKEN` to your APP_TOKEN.

## 3. Build the APK (on a computer)
Install: Node 18+, JDK 17, Android Studio (for the Android SDK; set ANDROID_HOME).
Then in this folder run:

    ./build-apk.sh

APK: `android/app/build/outputs/apk/debug/app-debug.apk`
Send it to your phone and open it (allow "install unknown apps").

No gradle? Run `npx cap open android` and use Build > Build APK(s) in Android Studio.

## Notes
- The token in the APK can be extracted by determined users; for a public release add real user auth or rate limits on the server.
- Never put your Gemini key inside the app.
