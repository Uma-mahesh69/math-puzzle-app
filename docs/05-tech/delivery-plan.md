# Delivery Plan: MathGrid Daily

*Role: Tech Lead & Release Manager | Date: 2026-11-27*

## Milestones

| Milestone | Scope | Done-Checks |
|---|---|---|
| **M1: Pure Puzzle Engine** | `packages/mathgrid_engine`: PRNG, PEMDAS evaluator, generator, independent uniqueness solver, UTC daily schedule, share formatter | 5,000+ seeds/difficulty uniqueness proof passes; < 100ms gen time; UTC rollover & clock-rollback tests pass |
| **M2: App Shell & Core Gameplay** | Flutter project scaffold, warm-paper/dark theme, onboarding, Home (Daily + Yesterday view + Practice), Puzzle screen, keypad, local persistence | Widget tests for onboarding, entry, Check, completion, small/large screens, 1.6x text scale pass |
| **M3: Monetisation, Consent & Telemetry** | AdMob test IDs (rewarded + interstitial cap 3), Google UMP consent flow, Play Billing (`in_app_purchase` + restore), Firebase Analytics/Crashlytics safe wrapper, Privacy Policy link | Unit/controller tests with fakes verify hint gating, ad cap, purchase + restore persistence, minimal + PRD analytics events |
| **M4: QA, Release Candidate & Launch Docs** | Full test suite, `flutter analyze`, `flutter build apk --debug`, `flutter build appbundle --release`, Launch kit (`docs/07-launch/*`), README | Zero analyzer warnings, green tests, APK & AAB built and measured, README & Human Actions complete |
