# Google Play Data Safety & SDK Reference: MathGrid Daily

*Role: Compliance Analyst | Date: 2026-11-27*

Use this mapping when completing the **Data safety** section in Google Play Console.

## General Declarations
- **Does your app collect or share any of the required user data types?** Yes (via Google AdMob, Firebase Analytics, Firebase Crashlytics, and Google Play Billing).
- **Is all of the user data collected by your app encrypted in transit?** Yes (all Google/Firebase SDKs use HTTPS/TLS).
- **Do you provide a way for users to request that their data is deleted?** No user accounts exist; explain that local data is deleted by clearing app data/uninstalling and crash/analytics data is pseudonymous/app-instance scoped (select the Play Console option matching accountless apps).

## SDK-by-SDK Data Collection Table

| SDK / Package | Version | Data Types Declared in Play Console | Collected | Shared | Purpose |
|---|---|---|---|---|---|
| `google_mobile_ads` (AdMob + UMP) | `9.2.0` | **Device or other IDs** (Advertising ID); **Approximate location** (IP-derived); **App interactions** (ad views/clicks); **Diagnostics** | Yes | Yes (with ad partners per consent) | Advertising or marketing, Fraud prevention, Analytics |
| `firebase_analytics` | `13.0.1` | **App interactions** (`app_open`, `puzzle_started`, `puzzle_completed`, `hint_used`, `ad_shown`, `purchase`, `share`, etc.); **Device or other IDs** (Firebase App Instance ID) | Yes | No | Analytics |
| `firebase_crashlytics` | `6.0.1` | **Crash logs**, **Diagnostics**, **Device or other IDs** (Crashlytics Installation UUID) | Yes | No | App functionality (stability) |
| `in_app_purchase` (Play Billing) | `3.3.1` | **Purchase history** (entitlement state) | Yes (by Google Play) | No | App functionality (entitlement & restore) |
| `shared_preferences` | `2.5.6` | Local preferences & puzzle state only (never transmitted off-device) | No | No | On-device only |
| `share_plus` | `13.3.1` | User-initiated OS share text only (no collection) | No | No | On-device OS intent |
| `url_launcher` | `6.3.3` | Opens privacy policy URL in system browser (no collection) | No | No | On-device OS intent |

## Minimal Android Permissions
- `android.permission.INTERNET`
- `android.permission.ACCESS_NETWORK_STATE`
- `com.android.vending.BILLING` (merged via `in_app_purchase`)
- `com.google.android.gms.permission.AD_ID` (merged via `google_mobile_ads`)
