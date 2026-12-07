#!/bin/bash
# Build www/ from the website sources + the app layer. Usage: build.sh <repo-dir> <app-dir>
set -e
REPO=$1; APP=$2
rm -rf $APP/www && mkdir -p $APP/www
cp -r $REPO/index.html $REPO/patient.html $REPO/doctor.html $REPO/moh.html $REPO/css $REPO/js $REPO/assets $APP/www/
cp $APP/src/app.css $APP/src/app.js $APP/src/server-config.js $APP/src/face.js $APP/src/face-local.js $APP/src/enroll.js $APP/src/scan.js $APP/src/scan.css $APP/src/nav.js $APP/src/nav-i18n.js $APP/src/tour.js $APP/src/tour.css $APP/src/scan.html $APP/src/barcode.js $APP/src/barcode-scan.js $APP/src/dev.html $APP/src/dev.js $APP/src/rx-scan.js $APP/src/extras.js $APP/src/scan-i18n.js $APP/src/reminders.js $APP/src/admin-ui.js $APP/src/doctor-flow.js $APP/src/admin-ui.css $APP/www/

mkdir -p $APP/www/fonts $APP/www/icons; cp $APP/src/icons/* $APP/www/icons/; cp $APP/src/fonts/ElMessiri.ttf $APP/www/fonts/
python3 - $APP/www/js/drawer.js <<'PYD'
import sys
p=sys.argv[1]; h=open(p,encoding='utf-8').read()
h=h.replace("localStorage.setItem('nhw_theme', isDark ? 'dark' : 'light');","if (notify) localStorage.setItem('nhw_theme_choice', isDark ? 'dark' : 'light');")
h=h.replace("applyThemeMode(localStorage.getItem('nhw_theme') || 'light', false);","""(function(){var mq=window.matchMedia?matchMedia('(prefers-color-scheme: dark)'):null;var sys=function(){return mq&&mq.matches?'dark':'light'};applyThemeMode(localStorage.getItem('nhw_theme_choice')||sys(), false);if(mq){var f=function(){if(!localStorage.getItem('nhw_theme_choice'))applyThemeMode(sys(),false)};if(mq.addEventListener)mq.addEventListener('change',f);else if(mq.addListener)mq.addListener(f);}})();""")
open(p,'w',encoding='utf-8').write(h)
PYD
cat $APP/src/vendor/qrcode.js $APP/src/qr-real.js >> $APP/www/js/qr.js
mkdir -p $APP/www/lib $APP/www/models
cp $APP/src/vendor/zxing.min.js $APP/src/vendor/JsBarcode.all.min.js $APP/www/lib/
cp $APP/node_modules/@vladmandic/face-api/dist/face-api.js $APP/www/lib/face-api.js
M=$APP/node_modules/@vladmandic/face-api/model
for n in tiny_face_detector_model face_landmark_68_model face_recognition_model; do cp $M/$n-weights_manifest.json $M/$n.bin $APP/www/models/; done
for f in index patient doctor moh scan dev; do
  python3 - "$APP/www/$f.html" <<'PY'
import sys,re
p=sys.argv[1];h=open(p,encoding='utf-8').read()
h=h.replace('<meta name="viewport" content="width=device-width, initial-scale=1.0">','<meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, viewport-fit=cover">')
h=h.replace('<script src="js/api.js"></script>','<script src="js/api.js"></script>\n  <script src="face-local.js"></script>')
if 'doctor.html' in p:
    h=h.replace('<script src="js/doctor.js"></script>','<script src="js/doctor.js"></script>\n  <script src="rx-scan.js"></script>')
if 'patient.html' in p:
    h=h.replace('<script src="js/patient.js"></script>','<script src="js/patient.js"></script>\n  <script src="lib/face-api.js"></script>\n  <script src="face.js"></script>\n  <script src="enroll.js"></script>\n  <script src="lib/JsBarcode.all.min.js"></script>\n  <script src="barcode.js"></script>')
if 'patient.html' in p:
    h=h.replace('</body>','  <script src="reminders.js"></script>\n</body>')
if 'scan.html' not in p:
    h=h.replace('</body>','  <script src="nav.js"></script>\n  <script src="nav-i18n.js"></script>\n</body>')
h=h.replace('</head>','  <link rel="stylesheet" href="admin-ui.css">\n  <link rel="icon" type="image/png" sizes="32x32" href="icons/favicon-32.png">\n  <link rel="apple-touch-icon" href="icons/apple-touch-icon.png">\n  <link rel="manifest" href="icons/manifest.webmanifest">\n  <meta name="apple-mobile-web-app-title" content="محفظة صحية">\n</head>',1)
h=h.replace('</body>','  <script src="admin-ui.js"></script>\n  <script src="doctor-flow.js"></script>\n</body>',1)
import re as _re
h=_re.sub(r'\s*<a href="doctor.html" class="btn btn-outline" data-i18n="hero_cta_doctor">[^<]*</a>','',h)
h=_re.sub(r'\s*<a href="doctor.html" class="btn btn-emerald btn-sm" data-i18n="srv2_btn">[^<]*</a>','',h)
h=h.replace('</body>','  <script src="extras.js"></script>\n  <script src="tour.js"></script>\n</body>')
h=h.replace('</head>','  <meta name="theme-color" content="#FFFFFF">\n  <link rel="stylesheet" href="app.css">\n  <link rel="stylesheet" href="tour.css">\n  <script src="server-config.js"></script>\n  <script src="app.js"></script>\n</head>',1)
open(p,'w',encoding='utf-8').write(h)
PY
done
python3 - $APP/www/js/doctor.js $APP/www/doctor.html <<'PY'
import sys,re
p=sys.argv[1];s=open(p,encoding='utf-8').read()
s=s.replace('${doc.doctor_otp}',"${doc.demo ? 'حساب تجريبي' : doc.doctor_otp}").replace('${escapeHtml(doc.doctor_otp)}',"${doc.demo ? 'حساب تجريبي' : escapeHtml(doc.doctor_otp)}")
open(p,'w',encoding='utf-8').write(s)
q=sys.argv[2];h=open(q,encoding='utf-8').read()
h=re.sub(r'(id="doctor-otp-input"[^>]*?)maxlength="6"',r'\1maxlength="40"',h)
open(q,'w',encoding='utf-8').write(h)
PY
python3 - $APP/www/doctor.html <<'PY'
import sys,re
p=sys.argv[1];h=open(p,encoding='utf-8').read()
h=re.sub(r'أكواد تجريبية:.*?</p>','يدخل الطبيب بكوده الثابت، ثم يطلب من المريض كود OTP المتغير الحالي من شاشته.</p>',h,count=1,flags=re.S)
h=h.replace('placeholder="884120"','placeholder="••••••"').replace('placeholder="731645"','placeholder="••••••"')
open(p,'w',encoding='utf-8').write(h)
PY
python3 - $APP/www/js/api.js <<'PY'
import sys
p=sys.argv[1];s=open(p,encoding='utf-8').read()
s=s.replace("const API_URL = 'php/api.php';","const API_URL = (typeof window !== 'undefined' && window.NHW_SERVER_URL) ? String(window.NHW_SERVER_URL).replace(/\\/+$/, '') + '/php/api.php' : 'php/api.php';")
s=s.replace("  if (action === 'state') return { ok: true, data: store };","  if (window.nhwLocalExtra) { const extra = window.nhwLocalExtra(action, payload, store, saveLocalStore); if (extra) return extra; }\n  if (action === 'state') return { ok: true, data: store };")
if "AbortController" not in s: s=s.replace("const res = await fetch(url, payload ? {","const ctl = new AbortController(); const tmo = setTimeout(() => ctl.abort(), 8000);\n    const res = await fetch(url, payload ? { signal: ctl.signal,")
if "signal: ctl.signal });" not in s: s=s.replace("} : { method: 'GET' });\n    const text = await res.text();","} : { method: 'GET', signal: ctl.signal });\n    clearTimeout(tmo);\n    const text = await res.text();")
open(p,'w',encoding='utf-8').write(s)
PY
python3 - $APP/www/assets <<'PY'
import sys,re,glob
for f in glob.glob(sys.argv[1]+'/logo*.svg'):
    t=open(f,encoding='utf-8').read()
    t=re.sub(r'(<text [^>]*font-size="30"[^>]*?)(>)',lambda m: m.group(1)+(' textLength="248" lengthAdjust="spacingAndGlyphs"' if 'textLength' not in m.group(1) else '')+m.group(2),t)
    open(f,'w',encoding='utf-8').write(t)
PY
grep -c "NHW_SERVER_URL" $APP/www/js/api.js
# hide example OTP values that belong to real mock accounts
sed -i -e 's/مثال: 731645 أو 482910/••••••/g' -e 's/Example: 731645 or 482910/••••••/g' -e 's/884120/••••••/g' -e 's/552910/••••••/g' $APP/www/js/shared.js $APP/www/js/drawer.js $APP/www/scan.html $APP/www/index.html $APP/www/patient.html
