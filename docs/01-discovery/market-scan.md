# Market Scan: Math, Brain-Training & Daily Puzzle Apps on Google Play

*Role: Market Researcher | Last Researched: 2026-11-30*

> **Evidence Standard:** Every external claim is tagged as `[Verified: <source>, 2026-11-30]`, `[Estimate]`, `[Research Interpretation]`, or `[Assumption]`. Search-result redirect URLs from `search_web` are recorded alongside canonical product identifiers where known.

## 1. Executive Summary

The Android market across mental math, number puzzles, and brain-training games demonstrates massive proven demand, spanning single-mechanic casual giants (**10M–100M+ downloads**), multi-game brain trainers (**Elevate**, **Peak**, **Lumosity**, **Impulse**), and competitive mental-math esports (**Matiks**, **5M+ downloads**) `[Verified: AppBrain / Google Play search results, 2026-11-30]`.

However, user reviews across almost every incumbent expose three persistent structural failures `[Research Interpretation]`:
1. **Monetization hostility:** Mid-puzzle video ads, 30-second forced interruptions, deceptive subscription traps, and un-restored ad-removal purchases.
2. **Product polarization:** Apps are either **noisy, high-anxiety competitive feeds** (choice paralysis, gacha card events, rating spikes) OR **narrow, repetitive single-mechanic drills** that players exhaust in days.
3. **Weak trust & quality:** Unverified puzzles with ambiguous answers, aggressive tracking prompts, and unscientific "boost your IQ" marketing claims.

---

## 2. Competitor Landscape Matrix

| App / Package | Category | Downloads / Scale | Rating | Monetization | Top Praised Strengths | Top User Complaints | Evidence Tag |
|---|---|---|---|---|---|---|---|
| **Matiks: Math & Brain Games** (`com.matiks.app`) | Competitive mental math & brain platform | **5M+** Play downloads (~7.8M est. cumulative) | **~4.06★** (46K+ Play reviews) | Free + Pro subscription + IAP / events | Real-time 1v1 duels ("Chess.com for math"), fast sessions, Cross Math + memory/logic mix | First-launch UI overload (12+ competing widgets), gacha card-collection event frustration, steep rating/matchmaking spikes, rigid solo practice | `[Verified: AppBrain & Play/Reddit search, 2026-11-30]` |
| **Crossmath – Math Puzzle Games** (Guru Puzzle Game / Eyewind) | Intersecting math grid | **10M+** `[Prior doc; multiple Crossmath packages exist]` | **4.4–4.8★** across variants | Free + interstitial/rewarded ads + IAP | Intuitive crossword-math loop, daily challenges, dark mode, unlimited undos | Excessive/glitchy ads (frozen X buttons), high ad-free price, sudden Expert difficulty spikes, leaderboard sync bugs | `[Verified: Google Play & AppsPirate search, 2026-11-30]` |
| **Math Riddles** (Black Games) | Pattern & geometry number riddles | **20M+** global downloads | **4.5–4.6★** | Free + ads for hints/solutions + IAP | Minimalist matte-black UI, lateral pattern thinking, accessible arithmetic | Sharp difficulty spikes, tedious ad walls for hints, formulaic repetition over time | `[Verified: Google Play / App Store listings via search, 2026-11-30]` |
| **Number Sums** (Easybrain) | Grid sum logic | **~9.4M** tracked installs | **~4.29★** (110K+ reviews) | Free + ads + IAP | Satisfying row/col/region deduction | **Mid-level ads** breaking concentration, unclear ad-free upgrade pricing, onboarding rule friction | `[Verified: AppBrain search, 2026-11-30]` |
| **Nonogram.com** (Easybrain) | Logic grid | **~73M** tracked installs | **~4.57★** (840K+ reviews) | Free + ads + IAP | Clean daily logic ritual, infinite boards | Post-level ad frequency, small-screen scaling on large grids, hint ad pressure | `[Verified: AppBrain & Play search, 2026-11-30]` |
| **Elevate – Brain Training** | Multi-skill brain training | Major category incumbent (Editors' Choice) | **4.6–4.7★** | Limited free tier + **$9.99–$11.99/mo** or **$39.99–$44.99/yr** | Polished calm UI, practical adult skills, minimal ad clutter | Content repetition over long use, steep vocabulary jumps, forgotten trial renewals | `[Verified: Nibble / Play search, 2026-11-30]` |
| **Peak – Brain Games** | Multi-game brain workouts | Major category incumbent | High (varies by store) | Limited free + **$4.99–$9.99/mo** or **$34.99–$39.99/yr** | Brainmap metrics, variety across memory/attention/agility | **30s video ads** on free tier, score algorithm punishes trying new games, subscription billing friction | `[Verified: JustUseApp / Play search, 2026-11-30]` |
| **Impulse – Brain Training** | Aggressive-marketing brain trainer | High-spend UA incumbent | Mixed | 3-day trial → recurring high subscription | Quick colorful casual mini-games | **Severe complaints:** dark-pattern timers, IQ paywalls, surprise auto-renew charges | `[Verified: Reddit / Trustpilot / Medium search, 2026-11-30]` |
| **Lumosity** | Legacy cognitive training | Established legacy brand | Mixed | Free (restricted) + subscription | Recognizable daily workout framing | Aggressive paywalls, auto-renew friction, scientific efficacy skepticism (past FTC settlement), demoralizing graphs | `[Verified: Trustpilot / G2 / Business Insider search, 2026-11-30]` |
| **Simon Tatham's Puzzles** (Chris Boyle port) | Pure offline logic collection | **4.8–4.9★** (15K+ reviews) | **4.8–4.9★** | **100% Free, 0 ads, open source** | Zero ads/dark patterns, 40 procedural offline games, pure deduction | Utilitarian 2000s UI, cramped tap targets on small screens | `[Verified: Google Play & Gizmodo search, 2026-11-30]` |
| **NYT Games** | Multi-game daily puzzle hub | Mainstream benchmark | High | Freemium daily + All-Access bundle | Multi-game portfolio lowers churn, midnight reset habit, friend score sharing | Word-heavy (less numeric/speed variety), subscription paywall for archives | `[Verified: Digiday / NYT / Apple search, 2026-11-30]` |

---

## 3. Search & ASO Demand Signals (Google Play)

Because Google Play provides no public absolute search-volume API, ASO keyword indices below are relative category benchmarks `[Estimate: ASO index patterns reported across AppTweak/ASOTools summaries, 2026-11-30]`:

| Keyword Cluster | Relative Search Demand | Competition | Strategic Fit for Solo Indie |
|---|---|---|---|
| `brain games` / `brain training` | High (~65–85 / 100) | High | Broad category credibility; include in Title/Short Description |
| `math games` / `math puzzle` | Medium–High (~45–75 / 100) | Medium–High | Core intent anchor; must pair with differentiation |
| `daily math puzzle` / `daily brain workout` | Niche–Medium `[Assumption]` | Low–Medium `[Assumption]` | High-intent habit positioning inspired by NYT Games |
| `offline math games` / `no wifi brain games` | Low–Medium (~20–35 / 100) | Low–Medium | Strong organic long-tail wedge for commuters/students `[Verified: ASO search, 2026-11-30]` |

**Key Google Play Indexing Rule:** Google Play indexes the **App Title (30 chars)**, **Short Description (80 chars)**, and **Long Description**, and ranks stability heavily via **Android Vitals** (crash rate, ANR) and **retention** rather than keyword stuffing `[Verified: ASOWorld / Medium search, 2026-11-30]`.

---

## 4. Category Retention & Monetization Benchmarks

- **Retention (Android Casual / Puzzle):**
  - Median cross-genre: **D1 ~22%**, **D7 ~3.5–4%**, **D30 ~0.7–1.5%** `[Verified: GameAnalytics / Galaxy4Games summary, 2026-11-30]`.
  - Healthy Casual/Puzzle: **D1 25–30%**, **D7 4–7%** (top quartile **10–15%+**), **D30 1–2%** (top quartile **3–5%+**) `[Verified: GameAnalytics / Interactive-Catalyst / AppsFlyer summaries, 2026-11-30]`.
  - *Limitation:* Published MMPs skew toward paid-UA mobile games; organic daily-habit apps can differ significantly (higher D7/D30 if daily ritual sticks, or lower D1 if onboarding is unclear) `[Research Interpretation]`.
- **Android eCPMs (2024–2025 Appodeal / Tenjin ranges):**
  - **US:** Rewarded **$9–$27** (typical **$12–$18**); Interstitial **$9–$19.60** (typical **$10–$14**) `[Verified: Playio / Tenjin / Appodeal summary, 2026-11-30]`.
  - **UK:** ~70–80% of US (**$7–$12** Rewarded, **$5–$8.50** Interstitial) `[Verified: search summary, 2026-11-30]`.
  - **India:** **$0.40–$1.20** Rewarded, **$0.20–$0.60** Interstitial `[Verified: search summary, 2026-11-30]`.
  - *Limitation:* Single-network AdMob without mediation generally sits at the lower end of mediated benchmarks, and non-personalized UMP traffic in EEA/UK lowers eCPM `[Research Interpretation]`.
- **IAP Conversion (F2P Casual / Puzzle):**
  - Broad F2P casual/puzzle IAP conversion averages **1.5%–2.5%**, whereas ad-removal-focused light puzzle apps typically settle around **< 1%–1.5%**, and emerging markets like India rely heavily on ads due to very low organic IAP conversion `[Verified: Mistplay / MiriGrowth / Vmobify summaries, 2026-11-30]`.

---

## 5. Sources Accessed (2026-11-30)

1. Matiks (`com.matiks.app`) Play metrics, features, founder background, and review/Reddit critiques: AppBrain (`appbrain.com`), APK.gold (`apk.gold`), Foundra (`foundra.ai`), Hindustan Times (`hindustantimes.com`), Medium UI audit, Reddit `r/matiks` discussions.
2. Crossmath, Math Riddles, Number Sums, Nonogram.com, Simon Tatham's Puzzles: Google Play / AppBrain / AppsPirate / Gizmodo / Trustpilot summaries.
3. Elevate, Peak, Impulse, Lumosity: Nibble, JustUseApp, G2, Trustpilot, Business Insider, Reddit summaries.
4. Retention, eCPM, IAP, ASO & Play Policy benchmarks: GameAnalytics, Appodeal, Tenjin, Mistplay, AppMagic, ASOWorld, Google Play Help (Families Policy & 12-testers/14-days closed testing rule).
*(Note: `search_web` returns Google grounding redirect URLs; exact domain sources are cited above as accessed on `2026-11-30`.)*
