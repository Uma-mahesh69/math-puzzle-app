# Technical Architecture & Data Model: MindForge

*Role: Mobile Software Architect | Date: 2026-11-30*

## 1. Modular Platform Boundaries

```text
math-puzzle-app/
├── packages/
│   └── mathgrid_engine/                # Pure Dart library (zero Flutter imports)
│       ├── lib/mathgrid_engine.dart
│       └── lib/src/
│           ├── models.dart             # Shared Difficulty, Operator, GameId, MathGridPuzzle
│           ├── prng.dart               # Deterministic Mulberry32 + FNV-1a seed hash
│           ├── evaluator.dart          # Exact integer PEMDAS evaluator
│           ├── solver.dart             # Domain-propagating MRV solver
│           ├── independent_verifier.dart # Shunting-Yard uniqueness verifier
│           ├── generator.dart          # Seeded MathGrid generator
│           ├── daily_schedule.dart     # UTC dates, epoch day#, Triad schedule, MathGrid scoring
│           ├── ops_sprint_engine.dart  # Deterministic Ops Sprint question & distractor generator
│           ├── sequence_lab_engine.dart# 7-family Sequence Lab generator + rule explanation
│           ├── echo_grid_engine.dart   # Deterministic Pattern & Order Echo round generator
│           └── challenge_codec.dart    # MF1-... deterministic Challenge Code encode/decode
├── lib/
│   ├── main.dart                       # Bootstrap, AppConfig, AppController init
│   ├── app.dart                        # MaterialApp, MindForgeTheme, AppShell / Onboarding
│   ├── config/app_config.dart          # Safe test defaults + optional git-ignored local JSON
│   ├── games/
│   │   └── game_registry.dart          # Metadata, pillar colors, rules, launch descriptors
│   ├── models/
│   │   ├── player_progress.dart        # XP, Rank, 4-Skill Mastery, Daily Triad, Milestones, History
│   │   └── game_run_result.dart        # Unified completion result & Triad/Duel metadata
│   ├── controllers/
│   │   └── game_controller.dart        # Platform coordinator (Triad, Daily, XP, Skills, Ads, Billing)
│   ├── services/                       # Storage (w/ v1->v2 migration), Ads, Consent, Billing, Analytics, Feedback
│   ├── theme/app_theme.dart            # Warm Paper & Midnight Slate + 4 pillar tokens
│   ├── screens/
│   │   ├── app_shell.dart              # 3-tab shell (Today, Games, Progress) + AppBar
│   │   ├── today_screen.dart           # Daily Triad Hero, All Dailies, Duel-by-Code entry
│   │   ├── games_screen.dart           # 4-game discovery cards + Practice + Challenge triggers
│   │   ├── progress_screen.dart        # Rank/XP, 4-Skill Mastery, 7-day strip, PBs, 12 Milestones
│   │   ├── onboarding_screen.dart      # 3-slide MindForge intro
│   │   ├── settings_screen.dart        # Pro IAP, Restore, Sound/Haptics, Theme, UMP, Privacy Policy
│   │   ├── puzzle_screen.dart          # Mode 1: MathGrid gameplay
│   │   ├── ops_sprint_screen.dart      # Mode 2: Ops Sprint 60s gameplay
│   │   ├── sequence_lab_screen.dart    # Mode 3: Sequence Lab 5-puzzle gameplay
│   │   └── echo_grid_screen.dart       # Mode 4: Echo Grid memory gameplay
│   └── widgets/
│       ├── puzzle_grid.dart            # MathGrid board widget
│       ├── number_pad.dart             # Responsive 0-9 + Backspace pad
│       ├── completion_dialog.dart      # Unified Results, Stars, XP, Duel compare, Share & Challenge
│       └── how_to_play_sheet.dart      # Reusable per-game rules bottom sheet
```

## 2. Data Model (`PlayerProgress` v2)

Stored as JSON under `mindforge_player_progress_v2` in `SharedPreferences`, with **automatic one-way migration** from `mathgrid_player_progress_v1` so prior streaks, scores, preferences, and `isAdFree` carry over seamlessly:
- **Preferences & Entitlement:** `onboardingCompleted`, `soundEnabled`, `hapticsEnabled`, `themeModeIndex`, `isAdFree`.
- **Daily & Streak Guard:** `currentStreak`, `bestStreak`, `lastDailyCompletedUtcDate`, `maxUtcDateSeen`, `completedDailyDates` (`Set<String>`), `activeDailySession` (MathGrid mid-solve snapshot), `dailyTriadStates` (per-date stage completions & scores for Ops Sprint, Stage 2 Pattern/Memory, MathGrid), `dailyModeCompleted` (tracks individual daily solves across all 4 games).
- **Progression:** `xp`, `skillRatings` (`logic`, `speed`, `patterns`, `memory` in `0..100`), `unlockedMilestones` (`Set<String>`), `activeDates` (`Set<String>` for 7-day activity calendar).
- **Per-Game Statistics:** `gamesPlayedByKey` (`"<gameId>:<difficulty>"`), `bestScoreByKey`, `bestTimeByKey`, `totalScore`, `recentRuns` (last 15 `RunHistoryEntry` records).
- **Monetization Cap:** `completedPuzzlesSinceAd` (reset on interstitial display or Pro purchase).

## 3. Daily Seed Versioning & Backward Compatibility

- MathGrid daily continues using `'v1:daily:$dateKey'` so existing daily seeds remain stable.
- New daily modes use `'v2:daily:<gameId>:$dateKey'` (`ops_sprint`, `sequence_lab`, `echo_grid`) via `Mulberry32` + `fnv1a32`, guaranteeing deterministic global puzzles at `00:00:00 UTC`.
- Daily Triad stages for a given UTC date:
  - Stage 1: `ops_sprint` (45s daily seed)
  - Stage 2: `dayNumber.isEven ? sequence_lab : echo_grid`
  - Stage 3: `mathgrid`

## 4. Schema Alignment (Analytics)

Both `FirebaseAnalyticsService` and `FakeAnalyticsService` share identical event names and parameter keys (`game_id`, `puzzle_type`, `difficulty`, `puzzle_id`, `solve_time_seconds`, `hints_used`, `score`, `stars`, `ad_loaded_success`, `personalised_or_non`, `is_first_open`).
