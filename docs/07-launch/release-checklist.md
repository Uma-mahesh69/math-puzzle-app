# Release Readiness Checklist: MindForge

*Role: Release Manager | Date: 2026-11-30*

## Technical Readiness
- [x] Modular pure-Dart engines (`mathgrid_engine` + `ops_sprint_engine` + `sequence_lab_engine` + `echo_grid_engine` + `challenge_codec`) verified with automated tests
- [x] Daily Triad UTC seed determinism, midnight rollover, and clock-rollback guards tested
- [x] Backward-compatible migration from `mathgrid_player_progress_v1` to `mindforge_player_progress_v2`
- [x] Google official test ad unit IDs configured as safe defaults
- [x] Play Billing one-time purchase + startup/manual restore flow implemented
- [x] Google UMP consent flow integrated ahead of ad initialization
- [x] Minimal Android permissions (`INTERNET`, `ACCESS_NETWORK_STATE`, merged `BILLING`/`AD_ID`)

## Founder Pre-Publish Actions
1. Create Google Play Developer account (`$25` one-time registration fee) and create app listing (`MindForge: Math & Brain Games`).
2. Confirm whether to keep existing `applicationId` (`com.mathgriddaily.mathgrid_daily`) or update it *before* the very first Play Store upload (irreversible once published).
3. Create AdMob account, register app, create Android Rewarded & Interstitial unit IDs, and host `app-ads.txt`.
4. Put real AdMob App ID in `android/local.properties` (`ADMOB_APP_ID=...`) and real AdMob unit IDs, Play Billing SKU, and Privacy Policy URL in `assets/config/app_config.local.json` (never commit!).
5. Optional: Create Firebase project, register Android package, download `google-services.json` into `android/app/` (git-ignored), and set `"enableFirebase": true`.
6. Review & host `privacy-policy-draft.md` at HTTPS (e.g., GitHub Pages).
7. Create upload keystore (`keytool`) + `android/key.properties` (git-ignored) and build signed release `.aab`.
8. Complete Play Console declarations: `13+` Target Audience (NO under-13), IARC Content Rating, Data Safety form (`data-safety.md`).
9. Run Closed Testing track (`>= 12` opted-in testers for `14` consecutive days).
