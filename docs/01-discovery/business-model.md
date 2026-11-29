# Business Model

*Role: Product Manager & Compliance/Finance Analyst | Date: 2026-11-27*

> **Learning note:** A business model document lays out exactly how money comes in and goes out, with every assumption visible so you (and future-you) can challenge them. Real startups update this monthly with actual data. The numbers below are estimates — the purpose is to know what has to be true for the app to work, not to predict exact revenue.

## Revenue Streams

1. **Rewarded video ads** — Shown when the user requests a hint (reveal one cell). The user opts in; this respects their time and yields high eCPMs.
2. **Interstitial ads** — Shown occasionally between completed puzzles (every 3rd–4th puzzle, never mid-puzzle). Skippable after 5 seconds.
3. **One-time purchase** — Remove all ads + unlock unlimited hints. Price: $2.99 USD. Restored via Google Play Billing on reinstall.

## Assumptions Table

| Parameter | Low | Base | High | Tag |
|-----------|-----|------|------|-----|
| DAU at month 12 | 200 | 500 | 1,500 | [Assumption] |
| Sessions per user per day | 1.2 | 1.5 | 2.0 | [Estimate: daily + practice] |
| Rewarded ad views per session | 0.3 | 0.5 | 0.8 | [Estimate: not every session uses hints] |
| Interstitial impressions per session | 0.25 | 0.3 | 0.5 | [Estimate: every 3–4 completions] |
| Rewarded eCPM — US/UK | $12.00 | $15.00 | $20.00 | [Verified: AdMob benchmarks] |
| Interstitial eCPM — US/UK | $5.00 | $7.00 | $9.00 | [Verified: AdMob benchmarks] |
| Rewarded eCPM — Rest of World | $1.80 | $3.00 | $5.00 | [Verified: AdMob benchmarks] |
| Interstitial eCPM — Rest of World | $0.75 | $1.40 | $2.25 | [Verified: AdMob benchmarks] |
| US/UK share of DAU | 40% | 50% | 60% | [Assumption] |
| Ad-removal purchase price | $2.99 | $2.99 | $2.99 | Decision |
| Monthly purchase conversion | 0.5% | 1.0% | 2.0% | [Estimate: typical casual game] |
| Google/Apple commission on IAP | 15% | 15% | 15% | [Verified: Google Play 15% for <$1M revenue] |

## Revenue Projections (Month 12)

### Low Scenario: 200 DAU → ~$22/month ❌

| Stream | Calculation | Monthly |
|--------|-------------|---------|
| Rewarded ads | 200 × 1.2 × 0.3 × 30 days × blended eCPM / 1000 | ~$16 |
| Interstitials | 200 × 1.2 × 0.25 × 30 × blended eCPM / 1000 | ~$4 |
| Purchases | 200 × 0.005 × $2.99 × 0.85 | ~$2 |
| **Total** | | **~$22** |

### Base Scenario: 500 DAU → ~$140/month ✅

| Stream | Calculation | Monthly |
|--------|-------------|---------|
| Rewarded ads | 500 × 1.5 × 0.5 × 30 × blended eCPM / 1000 | ~$101 |
| Interstitials | 500 × 1.5 × 0.3 × 30 × blended eCPM / 1000 | ~$28 |
| Purchases | 500 × 0.01 × $2.99 × 0.85 | ~$13 |
| **Total** | | **~$140** |

### High Scenario: 1,500 DAU → ~$1,400/month ✅

| Stream | Calculation | Monthly |
|--------|-------------|---------|
| Rewarded ads | 1,500 × 2.0 × 0.8 × 30 × blended eCPM / 1000 | ~$1,008 |
| Interstitials | 1,500 × 2.0 × 0.5 × 30 × blended eCPM / 1000 | ~$340 |
| Purchases | 1,500 × 0.02 × $2.99 × 0.85 | ~$76 |
| **Total** | | **~$1,400** |

## DAU Required for $100/month Target

**~500 DAU** with base-case assumptions.

This is achievable but not guaranteed for a solo indie app with no paid marketing. For context, most indie apps on Google Play with no paid marketing reach 100–1,000 DAU in their first year. The daily puzzle + share mechanic significantly improves organic growth potential compared to typical indie apps. [Estimate]

## Costs

| Item | Cost | When |
|------|------|------|
| Google Play Developer Registration | $25 (one-time) | Before closed testing |
| Privacy policy hosting | $0 (GitHub Pages) | Before store submission |
| AdMob account | Free | Before ad integration |
| Firebase (Spark plan) | Free | Development start |
| **Total first-year cost** | **$25** | |

[Verified: Google Play developer registration is $25 one-time for personal accounts]

## Key Takeaways

1. The $100/month target requires ~500 DAU — ambitious but realistic for a well-executed daily puzzle app with viral sharing.
2. Revenue is heavily dependent on US/UK user share. ASO and the share mechanic must target English-speaking markets.
3. Rewarded ads are the primary revenue driver (70%+ of ad revenue). Hint usage directly drives revenue.
4. The one-time purchase provides a small but meaningful revenue supplement and is essential for user satisfaction.
5. Total cost is $25. The risk is time, not money.
