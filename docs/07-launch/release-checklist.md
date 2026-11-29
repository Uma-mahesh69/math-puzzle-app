# Release Readiness Checklist: MathGrid Daily

*Role: Release Manager | Date: 2026-11-27*

## Technical Readiness
- [x] Pure Dart puzzle engine verified across 5,000+ seeds/difficulty (`15,000+` total)
- [x] Daily UTC seed determinism, midnight rollover, and clock-rollback guards tested
- [x] Google official test ad unit IDs configured as safe defaults
- [x] Play Billing one-time purchase + restore flow implemented with local SKU config
- [x] Google UMP consent flow integrated ahead of ad initialization
- [x] Minimal Android permissions (`INTERNET`, `ACCESS_NETWORK_STATE`, merged `BILLING`/`AD_ID`)

## Founder Pre-Publish Actions
1. Create Google Play Developer account ($25 registration fee) and create app listing.
2. Create AdMob account, register app, create Android Rewarded & Interstitial unit IDs, and host `app-ads.txt`.
3. Put real AdMob App ID in `android/app/build.gradle.kts` / `local.properties` or manifest placeholder, and put real AdMob unit IDs, Play Billing SKU, and Privacy Policy URL in `assets/config/app_config.local.json` (never commit!).
4. Optional: Create Firebase project, register Android package `com.mathgriddaily.app`, download `google-services.json` into `android/app/` (git-ignored), and set `"enableFirebase": true` in `app_config.local.json`.
5. Host `privacy-policy-draft.md` (after review) on HTTPS (e.g., GitHub Pages).
6. Create upload keystore (`keytool`) + `android/key.properties` (git-ignored) and build signed release `.aab`.
7. Complete Play Console declarations: 13+ Target Audience (NO under-13), IARC Content Rating, Data Safety form (`data-safety.md`).
8. Run Closed Testing track (personal Play accounts require >= 12 opted-in testers for 14 consecutive days before production access).
