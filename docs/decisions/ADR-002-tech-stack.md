# ADR-002: Technology Stack & Dependencies

**Date:** 2026-11-27  
**Status:** Accepted  
**Role:** Tech Lead

## Context

We need to build an offline-first Android math puzzle game (MathGrid Daily) with Google AdMob (rewarded + interstitial + UMP GDPR/UK consent), Google Play Billing (one-time ad removal + restore), Firebase Analytics & Crashlytics, and local persistence, while keeping the puzzle engine cleanly testable and fast.

## Options Considered

1. **Flutter (Dart) + pure Dart puzzle engine package**
   - Pros: Single modern declarative UI, built-in Material 3 accessibility/text scaling/dark mode, official Google plugins (`google_mobile_ads`, `in_app_purchase`, `firebase_core`, `firebase_analytics`, `firebase_crashlytics`, `shared_preferences`), pure Dart unit/property tests run in milliseconds without Android emulator overhead.
   - Cons: ~20-30 MB release bundle baseline due to Flutter engine.
2. **Native Kotlin + Jetpack Compose**
   - Pros: Smaller minimal APK, direct Play Billing/AdMob APIs.
   - Cons: Slower cross-module pure logic iteration without JVM/Flutter unification, higher boilerplate for custom share/preferences/DI.

## Choice

**Flutter & Dart** with an isolated pure Dart engine package (`packages/mathgrid_engine`).

### Pinned Dependencies (all published > 14 days before 2026-11-27)

| Package | Version | Justification |
|---|---|---|
| `shared_preferences` | `2.5.6` | Simple, reliable local key-value persistence for streaks, settings, daily state, and cached entitlement |
| `google_mobile_ads` | `9.2.0` | Official Google AdMob SDK including Google UMP consent SDK (`ConsentInformation`, `ConsentForm`) |
| `in_app_purchase` | `3.3.1` | Official Google Play Billing integration for one-time non-consumable purchase and restore |
| `firebase_core` | `5.1.0` | Required core initializer for Firebase Analytics and Crashlytics (pinned before 2026-11-16 release) |
| `firebase_analytics` | `13.0.1` | Minimal funnel/engagement telemetry (`app_open`, puzzle, hint, ad, purchase, share) |
| `firebase_crashlytics` | `6.0.1` | Crash and uncaught-error reporting in release builds |
| `share_plus` | `13.3.1` | Native Android share sheet for spoiler-free daily emoji grid |
| `url_launcher` | `6.3.3` | Opens external privacy policy URL safely in system browser |
| `flutter_lints` | `6.0.0` | Standard Dart/Flutter static lint rules (dev dependency) |

*Note on audio/haptics:* Uses Flutter's built-in `HapticFeedback` and `SystemSound` (plus `dart:services`) rather than adding an extra native media-player SDK, keeping binary size, Android permissions, and Data Safety surface minimal.

## Cost of Reversal

Medium-high once UI is built; engine (`packages/mathgrid_engine`) is pure Dart and trivial to reuse.
