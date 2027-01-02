# Making the Android App (APK / AAB) with PWABuilder

Your site is now fully prepared for PWABuilder.

Live site: https://vercel-static-bice.vercel.app

## What was added to the site (per PWABuilder docs)

Manifest: `manifest.webmanifest` (linked in `index.html`)

- `name`, `short_name` (3+ chars), `description`, `id`, `lang`, `dir`
- `start_url`, `scope`, `display: standalone`, `display_override` (standalone / minimal-ui)
- `orientation`, `background_color`, `theme_color` (hex values)
- `categories`, `prefer_related_applications: false`, `launch_handler`
- `icons` (all local PNG files):
  - "any" icons: 48, 72, 96, 128, 144, 152, 192, 256, 384, 512 px
  - separate `purpose: "maskable"` icons: 192 and 512 px (safe zone padded)
  - `apple-touch-icon` 180x180 PNG
  - `favicon.ico` + 16/32 px PNG favicons
- `screenshots`: 2 narrow (1080x1920) + 1 wide (1920x1080), labelled
- `shortcuts`: Menu, Cart, Track order (96x96 icon)
- Service worker (`sw.js` v13) with fetch handler, offline fallback and asset precache
- HTTPS + security headers (CSP, X-Content-Type-Options, etc.)

Checked against PWABuilder's own manifest detector:
`https://www.pwabuilder.com/api/manifests/find?site=https%3A%2F%2Fvercel-static-bice.vercel.app` returns the manifest and all fields.

## Step 1 — Generate the Android package

1. Open https://www.pwabuilder.com
2. Enter `https://vercel-static-bice.vercel.app` and click **Start**
3. The report card should show Manifest + Service Worker passing. Click **Package for stores**
4. Under **Android**, click **Generate Package**
5. Choose the tab:
   - **Google Play**: generates an `.aab` (Android App Bundle) for the Play Store ($25 one-time developer account). Recommended for Play Store release.
   - **Other Android**: generates a signed `.apk` you can install directly / share as a download link. Use this if you just want an APK.
6. Suggested options:
   - Package ID: `com.lordsj.shawarma`
   - App name: `Lord's J Shawarma`
   - Short name / Launcher name: `Lord's J`
   - Host: `https://vercel-static-bice.vercel.app`
   - Start URL: `/`
   - Version: `1.0.0.0`, Version code: `1`
   - Theme / Background / Nav color: `#0A0A0A`
   - Icon URL: `https://vercel-static-bice.vercel.app/icons/icon-512.png`
   - Maskable icon URL: `https://vercel-static-bice.vercel.app/icons/maskable-512.png`
   - Display mode: `Standalone`
   - Signing key: `New` (PWABuilder creates and signs with a new key)
7. Click **Download Package** and unzip it.

## Step 2 — Required after packaging (asset links)

Inside the zip PWABuilder gives you `assetlinks.json`.

1. Send me that file (or paste its contents / the SHA-256 fingerprint) and I will deploy it at:
   `https://vercel-static-bice.vercel.app/.well-known/assetlinks.json`
2. This is required so the Android app opens full-screen without the browser address bar (Trusted Web Activity verification).
3. If you publish to Google Play, Play re-signs the app: go to Play Console → Setup → App integrity → App signing and copy the SHA-256 fingerprint into `assetlinks.json` too.

Also keep `signing.keystore` and `signing-key-info.txt` from the zip safe — you need them to sign future updates.

## Step 3 — Share the APK on the website

Once you have the APK file (or a download URL), send it to me and I will:
- host it at `/downloads/lords-j-shawarma.apk` (or link your URL), and
- point the **Install for Android** button on `#/install` to the APK download.

## Status — package received and deployed (done)

From `Lord's J - Google Play package.zip` (package id `com.lordsj.shawarma`):

- APK hosted at `https://vercel-static-bice.vercel.app/downloads/lords-j-shawarma.apk` (4.03 MB, signed).
- Asset links deployed at `https://vercel-static-bice.vercel.app/.well-known/assetlinks.json`
  with SHA-256 fingerprint
  `68:81:6E:37:58:C8:DF:01:B3:AF:4C:AB:A1:DF:3C:0A:1B:D0:75:E5:45:C1:D4:E4:28:9F:09:2D:20:77:E9:99`.
- The **Download APK for Android** button on `#/install` now downloads the APK directly.
- iPhone uses Safari → Share → Add to Home Screen.

### If you publish to Google Play

Google Play re-signs the app. After uploading `Lord's J.aab` to Play Console:
1. Play Console → Setup → App integrity → App signing → copy the **SHA-256** fingerprint.
2. Add it to the `sha256_cert_fingerprints` array in `.well-known/assetlinks.json` (keep the existing one too) and redeploy.

### Keep these safe

`signing.keystore` and `signing-key-info.txt` inside the original zip are your private signing key.
Back them up and never publish them. You need the same key to sign future APK updates.
