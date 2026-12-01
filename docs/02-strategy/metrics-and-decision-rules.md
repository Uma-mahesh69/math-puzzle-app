# Growth Funnel, North Star Metric & Decision Rules: MindForge

*Role: Growth & Analytics Lead | Date: 2026-11-30*

## 1. North Star Metric

**Daily Triad Starters / Finishers — specifically `Daily Active Puzzle Finishers` (unique DAU completing `>= 1` Daily challenge or Daily Triad stage per UTC day, paired with `Daily Triad Completions`).**
- **Primary North Star:** **Daily Triad Completions** (unique users completing all 3 stages of Today's Daily Triad) — *or during early funnel calibration, **Daily Multi-Mode Solvers** (`>= 2` games completed in a UTC day)*.
- **Why:** Unlike a single-game daily solver count, **Daily Triad Completions** proves that players actually love the *multi-game platform* loop (Speed + Pattern/Memory + Logic), predicts D7/D30 retention, drives Triad Share Cards, and exposes players to all natural hint/boost moments.

---

## 2. Full Product Funnel & Measurement Plan

| Funnel Stage | User Action | Firebase Analytics Event(s) |
|---|---|---|
| **1. Install** | Play Store install | Google Play Console Acquisition Reports |
| **2. First Open** | Opens MindForge | `app_open` (`is_first_open: 1`) |
| **3. Onboarding** | Completes or skips 3-card intro | `onboarding_complete` (`skipped: 0/1`) |
| **4. First Game** | Launches first puzzle/run | `puzzle_start` (`game_id`, `mode`, `difficulty`) |
| **5. First Success** | Completes first game | `puzzle_complete` (`game_id`, `mode`, `score`, `stars`) |
| **6. Cross-Game Exploration** | Plays a 2nd distinct `game_id` | Distinct `game_id` count per user in `puzzle_complete` |
| **7. Repeat Play / Daily Habit** | Completes Daily Triad or returns D1/D7 | `triad_complete`, Firebase D1/D7/D30 cohorts |
| **8. Social Sharing & Async Duel** | Shares card or creates/plays `MF1-...` code | `share_tapped`, `challenge_created`, `challenge_completed` |
| **9. Monetization** | Watches rewarded hint, sees interstitial, buys Pro | `rewarded_ad_shown`, `interstitial_shown`, `purchase_completed` |

---

## 3. Target Benchmarks & Limitations

| Metric | Launch Target | Industry Benchmark & Source | Sample Limitations |
|---|---|---|---|
| **D1 Retention** | `>= 28%` | Casual/puzzle healthy: `25%–30%` `[Verified: GameAnalytics / Interactive-Catalyst, 2026-11-30]` | Paid-UA game panels include hyper-casual churn; organic puzzle apps can beat `28%` if Day-1 UX is clean. |
| **D7 Retention** | `>= 11%` | Healthy `4%–7%`, top quartile `10%–15%+` `[Verified: GameAnalytics, 2026-11-30]` | Multi-game daily ritual targets top-quartile D7. |
| **D30 Retention** | `>= 4%` | Healthy `1%–2%`, top quartile `3%–5%+` `[Verified: GameAnalytics, 2026-11-30]` | Small early cohorts (<200 installs) have wide variance. |
| **Cross-Game Adoption (D1)** | `>= 55%` play 2+ games | Internal platform health target `[Assumption]` | Validated directly in Firebase Analytics. |
| **Daily Triad Completion Rate** | `>= 45%` of starters | Internal target `[Assumption]` | Low completion signals Stage 2/3 friction or length. |
| **Share / Challenge Rate** | `>= 12%` of finishers | Internal target `[Assumption]` | Includes both Emoji Scorecard & `MF1-...` Challenge Codes. |
| **Crash-Free Users** | `>= 99.5%` | Android Vitals good-behavior threshold `[Verified: Google Play Android Vitals]` | Vital for Google Play organic ranking. |

---

## 4. Post-Launch Decision Rules

- **Week 4 Gate:**
  - **CONTINUE & OPTIMIZE:** `D1 >= 25%` AND `D7 >= 9%` AND `Cross-game >= 45%`.
  - **ADJUST:** `D1` `18%–24%` (fix onboarding / first-run friction) OR `D7` `5%–8%` (rebalance Triad pacing / notifications / challenge share prompts).
  - **STOP / PIVOT:** `D1 < 15%` AND `D7 < 4%` after UX fixes across `>= 300` organic installs.
- **Week 8 Gate:**
  - **SCALE (Add Mediation + Content Depth):** `D7 >= 10%`, `D30 >= 3.5%`, organic installs growing week-over-week.
  - **PIVOT / SUNSET:** `DAU < 50` AND `D7 < 6%` with flat share rate `< 3%`.
