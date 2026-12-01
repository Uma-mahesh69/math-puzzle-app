# Compliance & Privacy Plan: MindForge

*Role: Compliance & Finance Analyst | Date: 2026-11-30*

## 1. Target Audience & Content Rating
- **Target Audience:** Teens and adults (`13+` — select 13–15, 16–17, 18+ only in Google Play Console). **Never** select any under-13 age group so the app remains outside Google Play's Families Policy `[Verified: Google Play Target Audience policy, 2026-11-30]`.
- **Store Listing Safety:** Graphics and store copy must reflect adult/teen editorial puzzle styling (never cartoon mascots or "kids math" cues that trigger automated Families reclassification).
- **Content Rating (IARC):** Pure math, pattern, and memory puzzle platform with no violence, UGC, gambling, or mature themes. Expected rating: Everyone / PEGI 3.
- **Claims Discipline:** Zero medical, therapeutic, dementia-prevention, or clinical IQ claims.

## 2. Android Permissions (Least Privilege)
- `android.permission.INTERNET`
- `android.permission.ACCESS_NETWORK_STATE`
- `com.android.vending.BILLING` (merged via `in_app_purchase`)
- `com.google.android.gms.permission.AD_ID` (merged via `google_mobile_ads`)
- Zero location, camera, microphone, contacts, storage, or notification permissions.

## 3. GDPR / UK / Switzerland Consent (UMP SDK)
- Runs `ConsentInformation.instance.requestConsentInfoUpdate` and `ConsentForm.loadAndShowConsentFormIfRequired` via `google_mobile_ads` (`9.2.0`) before initializing `MobileAds`.
- Settings exposes "Manage Ad Privacy Options" (`ConsentForm.showPrivacyOptionsForm`).

## 4. Data Safety, Privacy Policy & Closed Testing
- Data safety mapping maintained in [data-safety.md](../07-launch/data-safety.md).
- Draft privacy policy in [privacy-policy-draft.md](../07-launch/privacy-policy-draft.md) (marked *Not legal advice — requires founder review*).
- Personal Play accounts require **12+ continuously opted-in testers for 14 consecutive days** before production release `[Verified: Google Play Closed Testing policy, 2026-11-30]`.
- Real keys, `google-services.json`, keystores, `key.properties`, and `app_config.local.json` are excluded via `.gitignore`.
