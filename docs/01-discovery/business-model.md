# Business Model & Financial Scenarios: MindForge

*Role: Monetization Strategist & Finance Analyst | Date: 2026-11-30*

> **Evidence Standard:** External eCPM, conversion, and commission benchmarks are tagged with sources accessed `2026-11-30`. Geographic shares, session counts, and DAU volumes are explicit modeling assumptions—not forecasts. Revenue ≠ Profit, and Downloads ≠ Active Users.

## 1. Monetization Design (Player-Trust First)

| Stream | Mechanism | Why Chosen | Trust Guardrail |
|---|---|---|---|
| **Rewarded Video Ads** | User taps Hint (MathGrid), +10s Boost (Ops Sprint), Rule Clue (Sequence Lab), or Quick Peek (Echo Grid) | High eCPM + positive player agency across all 4 games | 100% opt-in; game timer pauses during ad; skipped for Pro |
| **Respectful Interstitials** | Shown after every **3rd** completed standalone run (and post-Triad if eligible) | Monetizes heavy free practice sessions without interrupting thought | **Never** mid-game, **never** on app open, **never** between Triad stages |
| **One-Time Pro Unlock (`$2.99` USD)** | `remove_ads_pro` non-consumable IAP via Google Play Billing | Removes all interstitials + unlocks unlimited instant hints/boosts forever | Startup + manual purchase restoration across reinstalls; **zero** recurring subscription trap |
| **Rejected Models** | Banner ads, forced 30s mid-puzzle ads, $40/yr subscriptions, energy caps, pay-to-win | Top 1★ complaint drivers across Crossmath, Number Sums, Peak, and Impulse `[Verified: search, 2026-11-30]` | Excluded in v2.0 |

---

## 2. Verified Benchmark Inputs (2026-11-30)

- **US Android eCPM:** Rewarded `$9.00–$27.00` (typical `$12–$18`); Interstitial `$9.00–$19.60` (typical `$10–$14`) `[Verified: Appodeal / Tenjin / Playio summaries, 2026-11-30]`. Single-network AdMob without mediation generally sits near the conservative lower half (`$10–$13` Rewarded, `$6–$9` Interstitial) `[Research Interpretation]`.
- **UK Android eCPM:** ~70–80% of US: `$7.00–$12.00` Rewarded, `$5.00–$8.50` Interstitial `[Verified: search summary, 2026-11-30]`.
- **India / Emerging Geo Android eCPM:** `$0.40–$1.20` Rewarded, `$0.20–$0.60` Interstitial `[Verified: search summary, 2026-11-30]`.
- **Google Play Store Commission:** `15%` on the first `$1M` annual developer revenue (developer keeps `85%`) `[Verified: Google Play service fee policy]`.
- **Casual/Puzzle IAP Conversion:** Ad-removal light-puzzle apps typically convert `< 1.0%–1.5%` of **unique active cohorts / new monthly installers** in Tier-1, and much lower in emerging markets `[Verified: Mistplay / MiriGrowth / Vmobify, 2026-11-30]`.

---

## 3. Explicit Financial Scenarios (Month 12 Snapshot)

Unlike the prior model—which mistakenly applied monthly one-time IAP conversion repeatedly to static DAU, omitted ad fill rates, and assumed 50% US/UK traffic by default—this model separates **New Monthly Active Buyers**, **Geo Mix**, and **Realized Fill Rate (`85%`)**:

| Input Parameter | Conservative (India-Skewed Organic) | Base (Balanced English ASO + Share) | Optimistic (Tier-1 Viral Breakout) | Tag |
|---|---|---|---|---|
| **DAU** | 300 | 1,000 | 3,500 | `[Assumption]` |
| **MAU** *(~4.5× DAU at D30/stickiness ~22%)* | 1,350 | 4,500 | 15,750 | `[Estimate]` |
| **New Monthly Installs** *(assuming ~20% D30 retention/churn replacement)* | 900 | 2,500 | 8,000 | `[Estimate]` |
| **Geo Mix (US/UK/CA/AU vs. India/RoW)** | 15% Tier-1 / 85% RoW | 35% Tier-1 / 65% RoW | 55% Tier-1 / 45% RoW | `[Assumption]` |
| **Sessions / DAU / Day** | 1.3 | 1.6 | 2.0 | `[Assumption]` |
| **Rewarded Views Requested / Session** | 0.40 | 0.50 | 0.65 | `[Estimate: multi-game hints/boosts]` |
| **Interstitial Eligible Slots / Session** | 0.30 | 0.40 | 0.50 | `[Estimate: 1 per 3 standalone runs]` |
| **Ad Fill Rate × UMP Non-Ad-Free Factor** | 80% | 85% | 88% | `[Estimate]` |
| **Blended Rewarded eCPM** *(weighted by Geo Mix)* | `$2.22` *(15%×$11 + 85%×$0.67)* | `$4.37` *(35%×$11 + 65%×$0.80)* | `$7.01` *(55%×$12 + 45%×$0.90)* | `[Derived from Verified eCPM ranges]` |
| **Blended Interstitial eCPM** *(weighted by Geo Mix)* | `$1.32` *(15%×$7 + 85%×$0.32)* | `$2.71` *(35%×$7 + 65%×$0.40)* | `$4.63` *(55%×$8 + 45%×$0.50)* | `[Derived from Verified eCPM ranges]` |
| **One-Time `$2.99` IAP Conversion on New Monthly Installs** | 0.25% | 0.60% | 1.10% | `[Estimate: geo-weighted]` |

### Monthly Revenue & Net Profit Breakdown

| Scenario | Rewarded Ads (Net) | Interstitial Ads (Net) | One-Time IAP (Net after 15% Play fee) | Gross / Net Revenue | Ongoing Infra Cost | Monthly Operating Profit |
|---|---|---|---|---|---|---|
| **Conservative (300 DAU)** | `300×1.3×0.4×30×0.80 × $2.22/1000` = **`$8.31`** | `300×1.3×0.3×30×0.80 × $1.32/1000` = **`$3.71`** | `900×0.0025×$2.99×0.85` = **`$5.72`** | **`~$17.74 / mo`** | `$0/mo` *(Firebase Spark + GitHub Pages)* | **`~$17.74 / mo`** |
| **Base (1,000 DAU)** | `1000×1.6×0.5×30×0.85 × $4.37/1000` = **`$89.15`** | `1000×1.6×0.4×30×0.85 × $2.71/1000` = **`$44.23`** | `2500×0.006×$2.99×0.85` = **`$38.12`** | **`~$171.50 / mo`** | `$0/mo` | **`~$171.50 / mo`** |
| **Optimistic (3,500 DAU)** | `3500×2.0×0.65×30×0.88 × $7.01/1000` = **`$842.04`** | `3500×2.0×0.50×30×0.88 × $4.63/1000` = **`$377.07`** | `8000×0.011×$2.99×0.85` = **`$223.65`** | **`~$1,442.76 / mo`** | `$0–$10/mo` *(optional domain)* | **`~$1,430+ / mo`** |

---

## 4. Commercial Reality Check for the Founder

1. **Downloads ≠ Active Users:** Reaching `1,000` DAU typically requires **15,000–35,000+ cumulative organic installs** depending on D30 retention (`3%–6%`) `[Estimate]`.
2. **Meaningful Revenue Threshold:**
   - At India-heavy traffic (`~$0.60` blended eCPM), even `1,000 DAU` yields only `~$30–$45/mo`.
   - Reaching **`$150+/mo` net** requires roughly **`1,000 DAU` with `>= 35%` US/UK/Tier-1 share** (or `~3,500 DAU` if predominantly India/RoW).
   - Reaching **`$1,000+/mo` net** requires **`2,500–3,500+ DAU`** with strong Tier-1 share and/or AdMob mediation enabled once traffic clears 500 DAU.
3. **One-Time Upfront Capital Required:** `$25 USD` Google Play Developer Registration `[Verified: Google Play Help]`. Zero recurring server bills in v2.0.
