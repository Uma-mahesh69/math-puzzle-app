# MindForge — Daily Math & Brain Club

An original, offline-first daily math and brain-games platform built with Flutter and Dart for Google Play (teens and adults, 13+).

## Game Portfolio (4 Distinct Procedural Modes)

1. **MathGrid (Deductive Logic):** Intersecting `3×3`, `4×4`, and `5×5` arithmetic equation grids with exact integer PEMDAS and independent Shunting-Yard uniqueness verification (`packages/mathgrid_engine`).
2. **Ops Sprint (Arithmetic Speed):** 60-second adaptive rapid-fire calculations across evaluate, missing operand, missing operator, and quick comparison formats with 4× streak multipliers.
3. **Sequence Lab (Pattern Reasoning):** 7 verified number-sequence families with smart near-miss distractors and post-answer **Rule Insight** explanations.
4. **Echo Grid (Working Memory):** Two-phase Pattern Recall and Ordered Node (`1 → N`) spatial memory rounds with a 3-shield system.

## Platform Features

- **The Daily Triad (00:00 UTC):** A shared 3-stage daily brain workout (Ops Sprint warm-up → Sequence Lab / Echo Grid → MathGrid Daily) with mid-solve Daily MathGrid persistence, yesterday's read-only view, streak tracking, and clock-rollback protection.
- **Progression & 4-Skill Mastery:** Player Levels & Ranks (`Explorer` → `Grandmaster`), upward-friendly 4-skill calibration (`Logic`, `Speed`, `Patterns`, `Memory`), 7-day UTC activity calendar, and 12 unlockable milestones.
- **Offline Async Friend Duels (`MF1-...`):** Share deterministic Challenge Codes so friends can play the exact same offline puzzles and compare scores head-to-head—zero server or account required.
- **Respectful Monetisation & Consent:** Opt-in rewarded video hints/boosts, capped post-run interstitials (every 3rd standalone run, never mid-game or between Triad stages), zero banners, Google UMP EEA/UK consent, and one-time `$2.99` MindForge Pro unlock via Google Play Billing with automatic restore.
- **Accessibility & Themes:** Warm Paper light theme & Midnight Slate dark theme, sound & haptic toggles, color-blind-safe indicators, responsive `320dp–800dp` layouts, and `1.6x` text-scale support.

## Project Structure

- `packages/mathgrid_engine/` — Pure Dart engines for MathGrid, Ops Sprint, Sequence Lab, Echo Grid, Challenge Codec, and Daily Triad scheduling.
- `lib/` — Flutter UI (`Today`, `Games`, `Progress`, `Settings`), local persistence with automatic `v1 → v2` migration (`shared_preferences`), AdMob + UMP, Play Billing (`in_app_purchase`), and Firebase Analytics/Crashlytics wrapper.
- `assets/config/` — Configuration schema (`app_config.example.json`) and optional git-ignored local overrides (`app_config.local.json`).
- `docs/` — Market & competitor research, Product Vision & PRD v2.0, Game Design, UX/Design System, Architecture, Backend Feasibility, Monetization & Growth plans, Compliance, QA report, and Launch checklist.

## Configuration (AdMob, Play Billing, Firebase, Privacy URL)

Real production IDs are **never committed to Git**. By default, the app uses Google's official Android test AdMob App ID and unit IDs.

1. Copy `assets/config/app_config.example.json` to `assets/config/app_config.local.json` (git-ignored) and fill in production values.
2. Add `ADMOB_APP_ID=...` to `android/local.properties` (git-ignored).
3. Optional Firebase: place `google-services.json` at `android/app/google-services.json` (git-ignored) and set `"enableFirebase": true`.
4. Release signing: create an upload keystore with `keytool` and `android/key.properties` (git-ignored).

## Commands: Test, Lint, Run & Build

```bash
# 1. Run pure Dart engine tests (19 tests incl. 15,000+ verified MathGrid puzzles & 3,000+ new game seeds)
cd packages/mathgrid_engine && dart pub get && dart analyze && dart test

# 2. Run Flutter static analyzer and app/widget tests (16 tests)
cd ../.. && flutter pub get && flutter analyze --no-pub --no-fatal-infos && flutter test --no-pub

# 3. Build debug APK
flutter build apk --debug

# 4. Install debug APK on a connected Android phone (USB debugging enabled)
adb install -r build/app/outputs/flutter-apk/app-debug.apk

# 5. Build release Android App Bundle (.aab)
flutter build appbundle --release
```
