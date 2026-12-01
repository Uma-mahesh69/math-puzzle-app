# One-Page KPI Spec: MindForge

*Role: Analytics & Product Manager | Date: 2026-11-30*

| Metric | Source | Formula / Filter | Week 4 Target |
|---|---|---|---|
| **Daily Triad Completions (North Star)** | Firebase Analytics | Unique users firing `triad_complete` per UTC day | Trending up |
| **Daily Active Solvers** | Firebase Analytics | Unique users firing `puzzle_complete` per UTC day | Baseline growth |
| **Cross-Game Adoption** | Firebase Analytics | % of D1 users completing `>= 2` distinct `game_id`s | `>= 55%` |
| **D1 / D7 / D30 Retention** | Firebase / Play Console | Standard cohorts (`app_open` / `first_open`) | `D1 >= 28%`, `D7 >= 11%` |
| **Share & Challenge Rate** | Firebase Analytics | (`share_tapped` + `challenge_created`) / `puzzle_complete` | `>= 12%` |
| **Rewarded Ad & Interstitial Yield** | Firebase + AdMob | `rewarded_ad_shown` (`ad_loaded_success == 1`), `interstitial_shown`, eCPM by country | `~0.4–0.5` rewarded/session |
| **Crash-Free Users** | Play Console + Crashlytics | Android Vitals crash-free rate | `>= 99.5%` |
| **IAP Conversion** | Play Console Financial | `remove_ads_pro` buyers / monthly active new installs | `~0.5%–1.0%` Tier-1 |
