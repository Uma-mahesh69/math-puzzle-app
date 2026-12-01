# Product Requirements Document (PRD): MindForge

*Role: Chief Product Officer & Senior Product Manager | Date: 2026-11-30 | Version: 2.0 (Authoritative)*

> **Supersedes:** `PRD v1.0` (2026-11-27, single-game `MathGrid Daily`). This document is the single source of truth for the transformed multi-game platform.

## 1. Vision & Objectives

Build **MindForge**, a commercial-quality, offline-first Android math & brain-games platform featuring **four distinct playable game modes**, a **Daily Triad** multi-game workout, a **4-Skill Mastery & XP progression system**, and **deterministic Async Friend Challenges**, monetized respectfully without subscriptions or mid-game ad interruptions.

### Objectives & Key Results (Post-Launch Targets)
| Objective | Key Result | Window |
|---|---|---|
| **O1: Multi-game engagement** | Cross-game adoption: `>= 55%` of D1 active players play `>= 2` distinct game modes | Week 4 |
| **O1** | Daily Triad completion rate `>= 45%` of Triad starters | Week 4 |
| **O2: Habit retention** | D1 retention `>= 28%`, D7 retention `>= 11%`, D30 retention `>= 4%` | Week 8 |
| **O3: Organic sharing & growth** | Share or Challenge-Code generation rate `>= 12%` of Daily/Triad finishers | Week 4 |
| **O4: Sustainable indie revenue** | Crash-free users `>= 99.5%`; conservative Month-12 path validated via Week-4/8 gates | Launch → Month 12 |

---

## 2. Complete Feature Inventory & Scope

### Launch Must-Haves (`v2.0`)

| ID | Feature | User Story | Acceptance Criteria |
|---|---|---|---|
| **P1** | **Multi-Game Hub & Navigation** | As a player, I navigate cleanly between `Today`, `Games`, `Progress`, and `Settings` so the app feels like a unified brain club. | 3-tab bottom navigation (`Today`, `Games`, `Progress`) + top-bar Settings button; renders without overflow on `320dp–800dp` at `1.6x` text scale. |
| **P2** | **Game Registry & Modular Engines** | As an engineer/founder, each game mode lives behind a clean engine boundary so modes are independently testable and extensible. | `GameRegistry` defines metadata (id, title, pillar, duration, difficulty support); each game engine has pure-Dart logic & unit tests. |
| **P3** | **Mode 1: MathGrid** | As a player, I solve intersecting arithmetic equation grids (`3×3`, `4×4`, `5×5`) with guaranteed unique solutions. | Reuses `packages/mathgrid_engine` (PEMDAS, MRV + independent Shunting-Yard verifier); Undo, Clear, Hint, Check, crosshair highlight, mid-solve daily save. |
| **P4** | **Mode 2: Ops Sprint** | As a player, I race a 60s clock solving 4 rapid mental-math formats via 4-card tap input. | Deterministic seeded question stream mixing evaluation, missing operand, missing operator, and comparison; adaptive combo multiplier (`1x–4x`); +10s hint boost (once/run); post-run accuracy & missed-item review. |
| **P5** | **Mode 3: Sequence Lab** | As a player, I deduce number sequence rules across a 5-puzzle set and see the exact rule afterward. | Deterministic generator across 7+ pattern families with unambiguous single rule and smart distractors; post-answer Rule Insight reveal; "Rule Clue" hint support. |
| **P6** | **Mode 4: Echo Grid** | As a player, I exercise visual-spatial working memory across 5 escalating memorize-then-recall rounds. | Supports Pattern Recall & Ordered Sequence (`1→2→3...`) rounds across `3×3`–`5×5`; 3 shields per run; "Quick Peek" hint re-flashes remaining targets. |
| **P7** | **Daily Triad Workout & 4 Dailies** | As a player, I complete a 3-stage daily brain workout synced to `00:00 UTC` alongside individual daily modes. | Deterministic UTC date seed (`v2:daily:...` + backward-compatible `v1:daily:...` for MathGrid); Triad tracks stage 1–3 completion, awards Triad Bonus XP, updates Daily Streak, and shows Yesterday's MathGrid read-only. |
| **P8** | **Unified Progression & 4-Skill Mastery** | As a player, I earn XP, level up, unlock milestones, and track skill mastery across all 4 pillars. | Player Level & Rank title; 4 skill ratings (`Logic`, `Speed`, `Patterns`, `Memory`) that never drop when trying new modes; 12+ unlockable milestones; 7-day activity calendar. |
| **P9** | **Honest Async Friend Challenges** | As a player, I share a deterministic Challenge Code + scorecard and play codes sent by friends offline. | Encodes `version + gameId + difficulty + seed + challengerScore` (`MF1-...`); recipient plays identical puzzle/run offline and sees Head-to-Head comparison on completion. |
| **P10** | **Rich Results, Sharing & Replay** | As a player, I see score breakdown, star rating, XP gained, and a spoiler-free share card after every run. | Unified result experience with star rating (`1–3★`), XP delta, Challenge Friend CTA, Share text button, and Play Next / Next Triad Stage CTA. |
| **P11** | **Platform Onboarding & Contextual How-To** | As a new user, I understand MindForge's 4-pillar club in 3 concise steps and can view concise rules inside any game. | 3-card platform onboarding (skippable) + per-game `?` quick-rules sheet inside gameplay screens. |
| **P12** | **Respectful Monetization & Compliance** | As a player, I never hit mid-game ads or subscription traps, and my Pro unlock restores reliably. | Rewarded ads ONLY on user-requested hints/boosts; interstitials ONLY after every 3rd completed standalone run (never mid-game, never between Triad stages, never on app open); zero banners; UMP EEA/UK consent; Play Billing `$2.99` one-time unlock + startup restore; `13+` target audience; test IDs only in Git. |
| **P13** | **Local Persistence & Backward Migration** | As an existing MathGrid Daily user, my streaks, ad-free entitlement, and settings carry forward cleanly. | Reads legacy `mathgrid_player_progress_v1` if `mindforge_player_progress_v2` absent; preserves clock-rollback guard (`StreakRules`). |

### Post-Launch / Deferred (`v2.1+`)
- Daily Triad Archive calendar (unlocked or Pro perk).
- Optional regional pricing tiers / cosmetic paper themes (`Warm Paper`, `Midnight Slate`, `Sage Editorial`).
- Optional opt-in verified cloud leaderboards (only after DAU/revenue justifies server & anti-cheat costs — see [backend-feasibility.md](../05-tech/backend-feasibility.md)).

### Explicit Non-Goals
- No user accounts or mandatory sign-up in v2.0.
- No live 1v1 matchmaking, fake bots, or fabricated global leaderboards.
- No children under 13 targeting.
- No medical, clinical, or IQ-boosting claims.
- No paid marketing spend.

---

## 3. Compliance & Analytics Alignment

- **Analytics Events:** Every event logs `game_id` (`mathgrid` | `ops_sprint` | `sequence_lab` | `echo_grid` | `daily_triad`) cleanly, keeping `FirebaseAnalyticsService` and `FakeAnalyticsService` schemas 100% identical.
- **Compliance:** Target audience `13+` only; Google UMP consent before AdMob initialization; transparent Data Safety declarations; live HTTPS Privacy Policy link in Settings; test ad/billing IDs in source control.
