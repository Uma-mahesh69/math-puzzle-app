# Existing Project Audit

*Date: 2026-11-30 | Roles: Product Manager, Game Director, UX Lead, Mobile Architect, QA Lead*

## 1. Executive Verdict

The repository contains a **clean, well-tested, single-game prototype** (`MathGrid Daily`) rather than a complete consumer math & brain-games product. Its pure-Dart arithmetic grid engine (`packages/mathgrid_engine`) and platform service abstractions (`AppConfig`, `GoogleUmpConsentService`, `PlayBillingService`, `AdMobAdsService`, `StreakRules`) are genuinely reusable engineering assets. However, the **product strategy, information architecture, game portfolio, progression model, market research rigor, and commercial assumptions are too narrow and fragile** to win as a standalone commercial product on Google Play.

---

## 2. Baseline Verification (2026-11-30)

### Git & Workspace State
- Branch: `main` (HEAD `d74273f Backup project state before agent recovery`).
- Uncommitted working tree changes across 11 tracked/untracked items (`docs/04-design/ux.md`, `docs/07-launch/app-ads.txt.template`, `docs/07-launch/release-checklist.md`, `docs/STATUS.md`, `lib/screens/home_screen.dart`, `lib/screens/onboarding_screen.dart`, `lib/screens/puzzle_screen.dart`, `lib/widgets/puzzle_grid.dart`, `test/widget_test.dart`, `.flutter-plugins-dependencies`, adaptive launcher icon resources, `docs/07-launch/kpi-spec.md`, `docs/07-launch/launch-plan.md`, `install.cmd`).
- All uncommitted code/doc work is preserved.

### Automated Baseline Results
- **`packages/mathgrid_engine`:**
  - `dart analyze`: **0 issues**.
  - `dart test`: **13/13 passed** (including `5,000` Easy + `5,000` Medium + `5,000` Hard uniqueness-verified puzzles; mean generation `0.04ms` Easy, `0.07ms` Medium, `0.12ms` Hard).
- **Root Flutter app (`lib/` + `test/`):**
  - `flutter analyze --no-pub --no-fatal-infos`: **0 errors, 0 warnings** (`12` `deprecated_member_use` infos for `package:flutter/material.dart` in Flutter 3.50.1).
  - `flutter test --no-pub`: **11/11 passed** (6 widget tests + 5 controller/monetisation/streak tests).
- **Android APK Artifact:** `build/app/outputs/flutter-apk/app-debug.apk` does not currently exist in the workspace (container `/tmp` SDKs were absent on boot and need local re-provisioning to build).

---

## 3. Strategic & Product Diagnosis (12 Audit Questions)

### 1. Is the existing product vision too narrow?
**Yes.** `docs/03-product/PRD.md` defines the product solely as one intersecting arithmetic-grid puzzle (`MathGrid Daily`), deferring "Multiple puzzle types" to `Could Have (v1.2+)` (`C4`). Competing head-on against entrenched 10M+ download Crossmath apps with a single grid mechanic gives users no breadth, no mood variety (e.g., 60-second sprint vs. 4-minute deduction), and a weak switching reason.

### 2. Does the application feel like a complete product or merely one playable game?
**Merely one playable game + Settings.** There is no multi-game hub, no dedicated Daily Workout experience, no Statistics/Mastery screen, no player progression beyond a raw integer score sum, and no interactive challenge/duel loop.

### 3. Does its information architecture support a multi-game platform?
**No.** `lib/app.dart` routes straight to `HomeScreen` (single `ListView` with Daily Hero + 3 Practice cards), `GameController` is tightly coupled to `MathGridPuzzle` and `DailyPuzzleSession` (a single `List<List<int?>>` board), and there is no `GameRegistry` or bottom/tab navigation shell.

### 4. Does the current onboarding explain the larger product?
**No.** `lib/screens/onboarding_screen.dart` teaches only MathGrid's intersecting-equation grid (`2×2` preview, Check button, UTC daily). It does not introduce a multi-skill cognitive game platform or let players pick/feel a wider experience.

### 5. Is there a compelling reason to explore different games?
**Not applicable yet** (only one game exists). Even within MathGrid, exploration between Easy/Medium/Hard relies only on a passive `"Suggested"` badge after 3 solves (`home_screen.dart` lines 94–98).

### 6. Is there an engaging progression system across games?
**No.** `PlayerProgress` only tracks `totalScore`, `currentStreak`, `bestStreak`, and per-difficulty `practiceSolved`/`bestScore`/`bestTime`. There is no XP/rank progression, no skill-domain mastery (e.g., Arithmetic Speed, Deductive Logic, Pattern Recognition, Working Memory), no badges/milestones, and no daily multi-game goal.

### 7. Is the current home screen designed around customer needs or merely around the implemented game?
**Around the implemented game.** Opening the app presents one Daily MathGrid card and three static difficulty cards. A user looking for a 60-second morning mental warm-up, pattern challenge, or variety workout has no options.

### 8. Are user statistics meaningful?
**Weak.** The home screen shows a 3-box summary (`Daily Solved`, `Best Streak`, `Total Score`). `PRD.md` item `S1` (dedicated Statistics screen with solve times, completion rates, streak history) was never built. Players cannot see strengths, accuracy, or improvement over time.

### 9. Does the current game provide enough depth?
**Solid core, limited depth.** `packages/mathgrid_engine` has real mathematical rigor (exact integer PEMDAS, zero-adjacency guards on `×`/`÷`, MRV solver + independent Shunting-Yard verifier). However:
- Grids are limited to single-digit `0–9` cells (`3×3`, `4×4`, `5×5`).
- No star/tier rating on solves, no errorless streak/combo bonus, and no hint-free mastery callout.
- Daily difficulty cadence (`Wed/Sat = Hard`) creates a harsh Day-1 cliff for new users (acknowledged in uncommitted `home_screen.dart` via a warning banner).

### 10. Are the current monetization assumptions commercially sensible?
**Partially sensible in ethics, overly optimistic in numbers.**
- **What is strong:** Zero forced mid-puzzle ads, zero banner clutter, rewarded-first hint ads, reliable Play Billing restore.
- **Commercial flaws in `docs/01-discovery/business-model.md`:**
  1. Assumes **40–60% US/UK DAU** (`50%` base) with `$0` paid UA from an India-based founder—unrealistic unless distribution explicitly wins Tier-1 communities, because India/RoW organic installs typically yield lower eCPMs (`~$0.40–$1.20` rewarded vs. `$9–$27` US).
  2. Applies monthly IAP conversion (`0.5%–2.0%`) directly to **DAU** as if existing DAU repeatedly buys a **one-time** `$2.99` IAP every month. One-time IAP conversion applies to **unique new/active non-payers**, not recurring monthly DAU!
  3. Omits **ad fill rates**, **UMP non-personalized eCPM impact**, and **store listing conversion funnel**.
  4. Single-game rewarded hint dependency (~0.5 views/session) collapses for strong players who rarely take hints.

### 11. Which existing features are useful, redundant, incomplete, or harmful?
- **Keep & Elevate:** `packages/mathgrid_engine`, `StreakRules` (clock-rollback guard), `AppConfig`, `GoogleUmpConsentService`, `PlayBillingService` (startup restore), `AdMobAdsService` (respectful cap), `AppColors`/`AppTheme` tactile paper/slate aesthetic, responsive `PuzzleGrid` & `NumberPad`.
- **Incomplete:** Statistics/Profile (`S1`), multi-game hub, daily multi-challenge workout, asynchronous shareable challenges, build/stage review records (`docs/06-build/`, `docs/reviews/` are empty).
- **Misaligned / Harmful to Positioning:** `MathGrid Daily` single-game branding (`AndroidManifest.xml`, `store-listing.md`), Wed/Sat unbuffered Hard cliff for Day-1 players, and unverified competitor claims in `docs/01-discovery/market-scan.md`.

### 12. Which technical components can be reused?
- `packages/mathgrid_engine` (reused as the **Grid Equations** engine package).
- `AppConfig`, `StorageService` (migrate cleanly from `mathgrid_player_progress_v1` so existing users never lose progress), `AdsService`, `ConsentService`, `BillingService`, `AnalyticsService`, `FeedbackService`, `StreakRules`, `AppTheme` (extended into a unified platform design system).

---

## 4. Document-to-Code Contradictions Identified

1. **`PRD.md` vs. `lib/`:** `PRD.md` lists `S2` (Onboarding), `S3` (Dark mode), `S4` (Sound/Haptics) as `Should Have (v1.1)`, yet all three are already built in `v1.0`, whereas `S1` (Statistics screen) is still missing.
2. **`market-scan.md` vs. `00-operating-manual.md`:** `market-scan.md` labels Google Play stats and review themes as `[Verified]` without source URLs or access dates, and mischaracterizes **Matiks** as a `500K+` grid-Sudoku clone—missing that Matiks is an IIT-Guwahati-founded, VC-backed real-time 1v1 mental-math esports & brain-games platform (`com.matiks.app`).
3. **`analytics_service.dart` vs. `test/fakes.dart`:** Parameter keys drift slightly between `FirebaseAnalyticsService` (`ad_loaded_success`, `personalised_or_non`, integer `1/0` for `is_first_open`) and `FakeAnalyticsService` (`loaded_success`, `consent_mode`, boolean `is_first_open`).
4. **`ADR-003` vs. `daily_schedule.dart`:** `ADR-003` describes the seed key as `"daily:<YYYY-MM-DD>"` while `daily_schedule.dart` uses `'v1:daily:$dateKey'`.
5. **`STATUS.md` vs. `docs/06-build/` & `docs/reviews/`:** `STATUS.md` reports Stage 3+4 completion, while `docs/06-build/` and `docs/reviews/` contain only `.gitkeep`.
6. **Untracked Root Artifact:** `install.cmd` (a Windows Antigravity CLI installer script) sits untracked in the repo root; preserved untouched per git hygiene rules.
