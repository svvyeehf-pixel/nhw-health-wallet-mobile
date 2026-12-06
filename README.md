# National Health Wallet - Mobile App (محفظة صحية)

Mobile app (Capacitor/Android) + its backend, for the National Health Wallet graduation project.

## Layout
- `mobile/` - Capacitor app (web source in `mobile/src/`, built web assets in `mobile/www/`, Android project in `mobile/android/`).
- `backend/` - the same Node server the website uses (`nhwsrv.js`, serverless entry `api/index.js`, mock seed `data/seed_data.json`).

## Run the backend
```
cd backend
npm install
export NHW_DEV_CODE=change-me        # developer-area code (no default in code)
# optional: export DATABASE_URL=postgres://...   # Postgres storage; otherwise local JSON file
npm start
```

## Build the mobile app
```
cd mobile
npm install
node src/build.sh        # or: bash src/build.sh (builds www/ from src/)
npx cap sync android     # regenerates android/app/src/main/assets/public
npx cap open android     # open in Android Studio, then Run
```
The app talks to the deployed backend URL configured in `mobile/www/js/api.js`
(`window.NHW_SERVER_URL` override supported). A release keystore is NOT included;
generate your own for release builds.

## Notes
- Demo/offline data uses mock codes only; no real patient data, OTPs, face photos or descriptors are stored in this repo.
- Face matching runs on-device (face-api.js); descriptors never leave the phone except during enrollment to the locked server record.
- The web version of this project lives in the sibling repo `nhw-health-wallet-website`.

## Limitations (demo / graduation prototype)
- All patient, doctor and OTP data in this repo is mock data. Demo access codes are not published here; set your own seed and `NHW_DEV_CODE`.
- OTP codes are static demo codes without real expiry or rate limiting; SMS is mocked.
- No end-to-end encryption: data is stored as JSON or in Postgres. Do not use real patient data.
- Face matching is a prototype: on-device descriptors (face-api.js) with consented thumbnails; it is not clinical-grade identification.
- Drug-interaction checks use a small demo list, not a medical database.
