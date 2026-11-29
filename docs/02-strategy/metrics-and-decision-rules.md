# Success Metrics and Decision Rules

*Role: Product Manager | Date: 2026-11-27*

> **Learning note:** Metrics tell you whether the product is working. Decision rules tell you what to do about it. Without pre-committed rules, it's easy to keep going on hope alone — or to give up too early. Real teams set these before launch so emotions don't override data.

## North Star Metric

**Daily Solvers** — the number of unique users who complete the daily puzzle each day.

**Why this metric:** It captures both acquisition (someone downloaded and opened) and engagement (they solved the puzzle). A solver is likely to share results, return tomorrow, and generate ad revenue. It directly predicts revenue, word-of-mouth growth, and retention. [Assumption: standard North Star methodology]

## Supporting Metrics

| Metric | Definition | Why It Matters |
|--------|-----------|----------------|
| Day 1 Retention | % of new users who return the next day | Early product-market fit signal |
| Day 7 Retention | % of new users who return after 7 days | Habit formation signal |
| Day 30 Retention | % of new users who return after 30 days | Long-term viability |
| Daily Puzzle Completion Rate | % of daily openers who complete the daily puzzle | Difficulty calibration check |
| Share Rate | % of daily solvers who share their result | Viral growth potential |
| Rewarded Ad View Rate | Rewarded ad views per DAU per day | Monetisation health |
| Revenue Per DAU (ARPDAU) | Total daily revenue ÷ DAU | Business model validation |

## Benchmark Targets

| Metric | Target | Source |
|--------|--------|--------|
| Day 1 Retention | ≥ 25% | [Verified: Industry avg for casual games is 25–30%, per AppsFlyer/Adjust] |
| Day 7 Retention | ≥ 12% | [Verified: Industry avg for casual games is 8–12%] |
| Day 30 Retention | ≥ 5% | [Verified: Industry avg is 3–5%; daily mechanic should push higher] |
| Daily Puzzle Completion Rate | 60–80% | [Estimate: <60% = too hard, >80% = too easy] |
| Share Rate | ≥ 10% of solvers | [Estimate: Wordle's was reportedly 15–20% at peak; 10% conservative for new app] |
| Weekly Install Growth | ≥ 5% week-over-week | [Assumption: organic growth baseline] |

## Decision Rules

### Week 4 After Launch

| Decision | Conditions |
|----------|-----------|
| **CONTINUE** | D1 retention ≥ 20% AND D7 retention ≥ 8% AND installs trending upward |
| **ADJUST** | D1 retention 15–20% OR D7 retention 5–8% OR installs flat but share rate > 5% |
| **STOP** | D1 retention < 15% AND share rate < 3% AND total installs < 100 after 4 weeks |

**Adjustments to consider:** Rework onboarding, simplify difficulty, improve share mechanic, test different ASO keywords.

### Week 8 After Launch

| Decision | Conditions |
|----------|-----------|
| **CONTINUE** | DAU ≥ 100 AND D7 retention ≥ 10% AND revenue trajectory suggests $50+/month reachable in 6 months |
| **PIVOT** | DAU 50–100 AND retention healthy (D7 ≥ 10%) but growth stalled → try different puzzle mechanic or distribution channel |
| **STOP** | DAU < 50 AND D7 retention < 8% AND no clear path to improvement → archive project, extract Next App Kit, start something new |
