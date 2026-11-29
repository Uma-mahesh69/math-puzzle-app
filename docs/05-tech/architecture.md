# Technical Architecture: MathGrid Daily

*Role: Tech Lead | Date: 2026-11-27*

## 1. Module Boundaries

```text
math-puzzle-app/
├── packages/
│   └── mathgrid_engine/          # Pure Dart (no Flutter imports)
│       ├── lib/
│       │   ├── mathgrid_engine.dart
│       │   └── src/
│       │       ├── models.dart        # Difficulty, Operator, Puzzle, ValidationResult
│       │       ├── prng.dart          # Deterministic Mulberry32 + FNV-1a seed hash
│       │       ├── evaluator.dart     # Exact PEMDAS integer expression evaluator
│       │       ├── solver.dart        # Domain-propagating MRV solver + IndependentVerifier
│       │       ├── generator.dart     # Seeded puzzle generator & carving loop
│       │       └── daily_schedule.dart# UTC date keys, epoch day#, weekly difficulty, share text
│       └── test/
│           ├── evaluator_test.dart
│           ├── generator_uniqueness_test.dart # 5,000+ seeds per difficulty
│           └── daily_schedule_test.dart       # UTC rollover, TZ, clock rollback
├── lib/
│   ├── main.dart                 # Bootstrap, config loading, service initialization
│   ├── app.dart                  # MaterialApp, light/dark theme, navigation
│   ├── config/
│   │   └── app_config.dart       # Reads bundled defaults + optional local config override
│   ├── models/
│   │   └── player_progress.dart  # Streaks, daily state, stats, preferences, entitlement cache
│   ├── services/
│   │   ├── storage_service.dart  # SharedPreferences persistence & clock-rollback protection
│   │   ├── ads_service.dart      # Google Mobile Ads (test IDs, rewarded, interstitial w/ cap)
│   │   ├── consent_service.dart  # Google UMP consent flow (EEA/UK/CH)
│   │   ├── billing_service.dart  # Google Play Billing (non-consumable IAP + restore)
│   │   ├── analytics_service.dart# Firebase Analytics + Crashlytics (graceful no-op if unconfigured)
│   │   └── feedback_service.dart # Sound & haptic feedback respecting user settings
│   ├── controllers/
│   │   └── game_controller.dart  # ChangeNotifier coordinating active puzzle, daily state, stats
│   ├── screens/
│   │   ├── onboarding_screen.dart
│   │   ├── home_screen.dart
│   │   ├── puzzle_screen.dart
│   │   └── settings_screen.dart
│   └── widgets/
│       ├── puzzle_grid.dart
│       ├── number_pad.dart
│       └── completion_dialog.dart
└── test/                         # Flutter unit, controller, service-fake, and widget tests
```

## 2. Offline & Local Storage

- **Offline-first:** All puzzle generation, solving, daily state persistence, streaks, scores, and settings live locally via `SharedPreferences`. Zero backend calls required to play.
- **State resilience:** Every digit entry on a daily puzzle saves `dailyBoardState` to local storage so closing the app mid-solve resumes seamlessly.

## 3. Configuration & Secrets Handling

- **AdMob:** Android `AndroidManifest.xml` uses Google's official sample App ID (`ca-app-pub-3940256099942544~3347511713`) and `app_config.dart` defaults to Google's official Android **test** Rewarded (`ca-app-pub-3940256099942544/5224354917`) and Interstitial (`ca-app-pub-3940256099942544/1033173712`) ad unit IDs.
- **Local override:** Real AdMob unit IDs, Billing SKU (`remove_ads_pro` default), and Privacy Policy URL are loaded from `assets/config/app_config.local.json` (excluded from Git via `.gitignore`) or `--dart-define` flags, with committed `assets/config/app_config.example.json` documenting the schema.
- **Firebase:** `AnalyticsService` checks for Firebase initialization safely (e.g., if `google-services.json` is absent in local/CI builds, Firebase initialization fails gracefully without crashing the app, while logging events cleanly in debug/test buffers).

## 4. Interstitial Frequency Cap & Ad Guards

- Track `completedPuzzlesSinceAd` locally.
- Interstitial eligibility: `!isAdFree && completedPuzzlesSinceAd >= 3`. Reset counter only when an interstitial actually displays (or if skipped due to offline, try again on next eligible completion without punishing the user with back-to-back ads).
- Never show interstitials on app launch or mid-puzzle.
