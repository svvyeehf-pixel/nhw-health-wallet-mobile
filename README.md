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
