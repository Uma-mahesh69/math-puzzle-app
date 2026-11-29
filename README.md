# MathGrid Daily

An original, offline-first daily & unlimited math-grid puzzle game built with Flutter and Dart for Google Play (teens and adults, 13+).

## Features

- **Daily Challenge (00:00 UTC):** One deterministic puzzle every day shared worldwide, with automatic mid-solve persistence, yesterday's read-only view, streak tracking, and clock-rollback protection.
- **Unlimited Practice Mode:** Procedural Easy (`3×3`), Medium (`4×4`), and Hard (`5×5`) grids generated locally offline in ~1 ms.
- **Mathematical Uniqueness Proof:** Every generated puzzle is verified by an independent solver (`IndependentPuzzleVerifier`) to guarantee **exact integer math** and **one unique solution**.
- **Spoiler-Free Sharing:** Share your solve time, streak, score, and emoji progress grid (`⬜` clue, `🟩` solved, `🟨` hinted) via the Android share sheet.
- **Respectful Monetisation & Consent:** Rewarded video hints, capped interstitials (every 3rd completion, never mid-puzzle), Google UMP GDPR/UK consent flow, and one-time Ad-Free + Unlimited Hints purchase via Google Play Billing with automatic restore.
- **Accessibility & Preferences:** Warm Paper light theme & Midnight Slate dark theme, sound & haptic toggles, color-blind-safe indicators, responsive small/tablet layouts, and text-scaling support.

## Project Structure

- `packages/mathgrid_engine/` — Pure Dart puzzle generator, PEMDAS evaluator, MRV solver, independent uniqueness verifier, UTC daily schedule, and share formatter.
- `lib/` — Flutter UI, local persistence (`shared_preferences`), AdMob + UMP, Play Billing (`in_app_purchase`), and Firebase Analytics/Crashlytics wrapper.
- `assets/config/` — Configuration schema (`app_config.example.json`) and optional git-ignored local overrides (`app_config.local.json`).
- `docs/` — Product PRD, game design, UX, architecture, compliance, Data Safety mapping, and launch readiness checklist.

## Configuration (AdMob, Play Billing, Firebase, Privacy URL)

Real production IDs are **never committed to Git**. By default, the app uses Google's official Android test AdMob App ID and unit IDs.

1. **AdMob unit IDs, Play Billing SKU, Privacy Policy URL, Firebase toggle:**
   Copy `assets/config/app_config.example.json` to `assets/config/app_config.local.json` (git-ignored) and fill in your production values:
   ```json
   {
     "adMobRewardedAndroidUnitId": "ca-app-pub-XXXXXXXXXXXXXXXX/YYYYYYYYYY",
     "adMobInterstitialAndroidUnitId": "ca-app-pub-XXXXXXXXXXXXXXXX/ZZZZZZZZZZ",
     "removeAdsProductId": "remove_ads_pro",
     "removeAdsFallbackPrice": "$2.99",
     "privacyPolicyUrl": "https://your-username.github.io/mathgrid-daily/privacy-policy.html",
     "enableFirebase": true
   }
   ```
2. **AdMob Android App ID (`AndroidManifest.xml` placeholder):**
   Add to `android/local.properties` (git-ignored):
   ```properties
   ADMOB_APP_ID=ca-app-pub-XXXXXXXXXXXXXXXX~WWWWWWWWWW
   ```
3. **Firebase (`google-services.json`):**
   Download `google-services.json` from Firebase Console for package `com.mathgriddaily.mathgrid_daily` and place it at `android/app/google-services.json` (git-ignored).
4. **Release Signing Keystore:**
   Create an upload keystore with `keytool` and create `android/key.properties` (git-ignored) with `storeFile`, `storePassword`, `keyAlias`, and `keyPassword`.

## Commands: Test, Lint, Run & Build

```bash
# 1. Run pure Dart engine tests (includes 5,000+ unique puzzles per difficulty = 15,000+ total)
cd packages/mathgrid_engine && dart pub get && dart analyze && dart test

# 2. Run Flutter static analyzer and app/widget tests
cd ../.. && flutter pub get && flutter analyze && flutter test

# 3. Build debug APK
flutter build apk --debug

# 4. Install debug APK on a connected Android phone (USB debugging enabled)
adb install -r build/app/outputs/flutter-apk/app-debug.apk

# 5. Build release Android App Bundle (.aab)
flutter build appbundle --release
```
