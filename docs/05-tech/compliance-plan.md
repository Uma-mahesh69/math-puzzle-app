# Compliance & Privacy Plan: MathGrid Daily

*Role: Compliance & Finance Analyst | Date: 2026-11-27*

## 1. Target Audience & Content Rating

- **Target Audience:** Teens and adults (`13+` — select 13–15, 16–17, 18+ only in Google Play Console). **Do NOT select any under-13 age group** so the app remains outside Google Play's Families Policy.
- **Content Rating (IARC):** Pure arithmetic puzzle with no violence, UGC, gambling, or mature themes. Expected rating: Everyone / PEGI 3.

## 2. Android Permissions (Principle of Least Privilege)

Only essential permissions in `AndroidManifest.xml`:
- `android.permission.INTERNET` (required for AdMob, Play Billing, Firebase, and opening Privacy Policy URL)
- `android.permission.ACCESS_NETWORK_STATE` (checked by AdMob/UMP/Firebase)
- `com.android.vending.BILLING` (added automatically by `in_app_purchase` / Play Billing library)
- `com.google.android.gms.permission.AD_ID` (added by Google Mobile Ads SDK for Android 13+ Advertising ID access when consented)
- **No** location, camera, microphone, contacts, storage, or notification permissions.

## 3. GDPR / UK / Switzerland Consent (UMP SDK)

- Uses `ConsentInformation.instance.requestConsentInfoUpdate` and `ConsentForm.loadAndShowConsentFormIfRequired` via `google_mobile_ads` (`9.2.0`) before initializing `MobileAds.instance.initialize()` or loading ads.
- Settings screen exposes "Manage Ad Privacy Options" (`ConsentForm.showPrivacyOptionsForm`) whenever `privacyOptionsRequirementStatus == required`.

## 4. Google Play Data Safety Mapping (Per SDK)

| SDK | Data Collected / Shared | Purpose | Ephemeral / Optional | Encrypted in Transit |
|---|---|---|---|---|
| **Google Mobile Ads (AdMob + UMP)** | Advertising ID (Device/Other IDs), Coarse Location (IP-derived), App Interactions, Ad Performance Diagnostics | Advertising or Marketing, Fraud Prevention, Analytics | Consent-gated (UMP); non-personalised if denied | Yes (HTTPS/TLS) |
| **Firebase Analytics** | App Interactions (events: `app_open`, `puzzle_started`, `puzzle_completed`, `hint_used`, `ad_shown`, `purchase`, `share`), App Instance ID, Device Model / OS | Analytics | No account/PII collected | Yes (HTTPS/TLS) |
| **Firebase Crashlytics** | Crash logs, Stack traces, Crashlytics Installation UUID, Device state at crash | App Functionality (Stability) | Automatic on crash | Yes (HTTPS/TLS) |
| **Google Play Billing (`in_app_purchase`)** | Purchase History (entitlement token / SKU status) | App Functionality (Entitlement & Restore) | Handled via Google Play Store | Yes (HTTPS/TLS) |
| **Local Storage (`shared_preferences`)** | Local puzzle progress, streaks, preferences | App Functionality (Offline) | Never leaves device | N/A (On-device) |

## 5. Additional Store Compliance Items

- **Privacy Policy:** Draft provided in `docs/07-launch/privacy-policy-draft.md` (marked *Not legal advice — requires founder review*). Must be hosted at a public HTTPS URL (e.g. GitHub Pages) before Play Console submission.
- **`app-ads.txt`:** Template provided in `docs/07-launch/app-ads.txt.template` for hosting on the developer website domain.
- **No Secrets in Git:** `google-services.json`, `*.jks`, `*.keystore`, `key.properties`, `assets/config/app_config.local.json` are all `.gitignore`d.
