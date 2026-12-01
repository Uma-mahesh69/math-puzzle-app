# UX Architecture, User Journeys & Wireframes: MindForge

*Role: UX/UI & Interaction Designer | Date: 2026-11-30*

## 1. Design Principles

1. **Calm Precision over Noise:** Inspired by NYT Games and tactile graph-paper notebooks—no flashing banners, no 12-widget home chaos (Matiks critique), no gacha popups.
2. **One-Thumb & Zero-Lag Play:** Generous `>= 48dp` tap targets, card-based choices for speed/sequence modes, responsive keypad/grid for MathGrid, `tabularFigures` on all timers and numbers.
3. **Color-Blind & Low-Vision Safe:** Every state uses shape/icon/border cues alongside color (`lightbulb` for hints, `close` badge for errors, checkmark/shield icons). Full Light & Dark theme parity + `1.6x` text-scale resilience on `320dp` phones.
4. **Honest Edge States:** Clear offline badges, instant local saves, non-blocking ad fallbacks, and zero fake online prompts.

---

## 2. Navigation Architecture

- **Root Shell (`AppShell`):** 3 clean bottom navigation destinations + Top AppBar actions:
  1. **Today (`HomeHub`):** Daily Triad Hero card, 4 Daily Challenges strip, Async Friend Challenge entry ("Enter Challenge Code"), Quick Play CTA.
  2. **Games (`GamesLibrary`):** Rich cards for all 4 modes (**MathGrid**, **Ops Sprint**, **Sequence Lab**, **Echo Grid**), cognitive pillar badges, personal bests, difficulty selector (`Easy` / `Medium` / `Hard`), and Challenge Friend trigger.
  3. **Progress (`ProgressScreen`):** Player Rank & XP bar, 4-Skill Mastery meters (`Logic`, `Speed`, `Patterns`, `Memory`), 7-day activity calendar, Personal Bests matrix, Recent Runs, and 12 Milestones grid.
  - **Top Bar Actions (consistent across tabs):** Streak Flame pill (`🔥 N`), Pro/Level badge, Settings gear (`SettingsScreen`).

---

## 3. Complete Screen Inventory & User Journeys

1. **`OnboardingScreen` (3 skippable cards):**
   - Card 1: **Four Minds, One Club** — Visual grid showing all 4 pillars (`Logic`, `Speed`, `Patterns`, `Memory`).
   - Card 2: **The 5-Minute Daily Triad** — 3-stage daily brain workout at `00:00 UTC` + unlimited offline practice.
   - Card 3: **Fair Play & Async Duels** — Offline-first, zero mid-game ads, challenge friends with deterministic Challenge Codes.
2. **`TodayScreen` (Home Hub):**
   - Compact Rank + XP bar + Daily Streak header.
   - **Daily Triad Card:** Shows Stages 1–3 with individual status pills (`Done ✓` / `Next` / `Locked?` — players can play in order or jump to any stage!), primary CTA (`Start Daily Triad` / `Continue Triad Stage 2` / `Share Triad Result`).
   - **Standalone Daily Strip:** Quick horizontal/grid cards for Today's MathGrid, Ops Sprint, Sequence Lab, Echo Grid + "Yesterday's MathGrid (Read-Only)".
   - **Duel a Friend Card:** Paste/Enter a `MF1-...` Challenge Code to launch an instant offline head-to-head match.
3. **`GamesScreen` (Discoverable Library):**
   - 4 structured game cards with cognitive category, session time, best score, and direct `Easy / Medium / Hard` launch chips + `"Challenge"` button.
4. **`MathGridScreen`:**
   - Upgraded existing `PuzzleScreen`: AppBar (`Undo` or Clear icon, timer, `?` How-to-Play sheet), responsive `PuzzleGrid` with crosshair highlight, `Undo | Hint | Check` action bar, `NumberPad`, and unified `GameResultDialog`.
5. **`OpsSprintScreen`:**
   - Top bar: Progress/Timer countdown bar (`60s` / `45s`), Score, Combo flame (`×1`..`×4`), `?` rules, `+10s Boost` button.
   - Center stage: High-contrast prompt card (with smooth subtle scale/fade transition), 2×2 tactile answer cards (or 3 cards `<`, `=`, `>` for comparisons).
   - Brief `300ms` visual flash (`emerald` / `coral` + correct answer cue) on tap before advancing.
6. **`SequenceLabScreen`:**
   - Top bar: `Puzzle 1/5`, Score, `?` rules, `Rule Clue` hint button.
   - Center stage: Clean horizontal sequence tiles `[ 3 ] [ 7 ] [ 15 ] [ 31 ] [ ? ]` (wraps cleanly on narrow screens!), optional Rule Clue box, 2×2 answer cards, and post-answer **Rule Insight** card (`Rule: ×2 + 1`) + `Next Puzzle` button.
7. **`EchoGridScreen`:**
   - Top bar: `Round 1/5`, `3 Shields ❤️❤️❤️` (shield icons), Score, `?` rules, `Quick Peek` hint button.
   - Phase banner: `"Memorize Pattern"` (with shrinking progress bar) → `"Recall Tiles"` (or `"Tap 1 → 2 → 3 → 4 in order"`).
   - Center square responsive grid (`3×3`, `4×4`, `5×5`) with tactile rounded tiles, subtle pulse on correct tap, shield shake/coral flash on miss.
8. **`GameResultDialog` / Sheet (Unified Results & Share):**
   - Header: Star rating (`1–3★`), Score, XP earned (`+XX XP`), Rank-up callout if triggered, Head-to-Head Duel result banner if playing a Challenge Code!
   - Game-specific insights: Time/Mistakes (MathGrid), Accuracy & Best Streak (Ops Sprint), Rules Mastered (Sequence Lab), Rounds/Shields (Echo Grid).
   - Actions: **Share Scorecard**, **Challenge Friend** (copies/shares `MF1-...` code), **Continue Triad** / **Play Again** / **Done**.
9. **`ProgressScreen`:**
   - Rank Card + XP progress bar.
   - 4-Skill Mastery card (`Logic`, `Speed`, `Patterns`, `Memory`) with plain-language descriptions.
   - Streak & 7-Day Activity strip + Personal Bests across all 4 games.
   - Milestones showcase (unlocked vs. locked with exact requirement).
10. **`SettingsScreen`:**
    - **MindForge Pro ($2.99 one-time):** Ad-free + Unlimited Instant Hints/Boosts + **Restore Purchases** button.
    - Preferences: Sound Effects, Haptic Feedback, Theme (`System` / `Warm Paper Light` / `Midnight Slate Dark`).
    - Privacy & Support: Manage Ad Privacy Options (UMP), Privacy Policy, Replay Onboarding, Version info.

---

## 4. ASCII Wireframe — Today Hub (`TodayScreen`)

```text
+------------------------------------------+
| MindForge         [🔥 4]  [Lv.4]  [⚙]    |
+------------------------------------------+
|  TODAY'S DAILY TRIAD · DAY #4            |
|  3-part brain workout · Resets in 08h 12m|
|  [✓] 1. Ops Sprint     (45s · Speed)     |
|  [▶] 2. Sequence Lab   (5 puzzles)       |
|  [ ] 3. MathGrid       (4×4 Medium)      |
|  [      Continue Triad (Stage 2)      ]  |
+------------------------------------------+
|  CHALLENGE A FRIEND (OFFLINE DUEL)       |
|  Have a code? [ Enter MF1-... Code -> ]  |
+------------------------------------------+
|  ALL DAILY MODES                         |
|  [MathGrid] [Ops Sprint] [Seq] [Echo]    |
|  View Yesterday's MathGrid (Read-Only)   |
+------------------------------------------+
|   [ Today ]   [ Games ]   [ Progress ]   |
+------------------------------------------+
```

---

## 5. Edge States & Ad Placement Map

- **Empty State (Day 0):** Progress screen shows welcoming baseline (`0/12 Milestones`, `"Play any game to calibrate your 4-skill profile"`); Today screen encourages starting Triad Stage 1.
- **Offline State:** All 4 games, Daily Triad, Challenge Codes, XP, and Progress work 100% offline. Hint buttons show a clear non-blocking snackbar if offline/unloaded.
- **Clock Rollback State:** `StreakRules` blocks streak inflation and informs the player calmly on completion.
- **Small Screens (`320×568`) & `1.6x` Font Scaling:** All scrollable bodies use `SingleChildScrollView` / `ListView`; bottom buttons use `FittedBox(fit: BoxFit.scaleDown)` or `Wrap`; grid tiles clamp cleanly.

### Ad Placement Map (Respectful Monetization)
| Surface | Format | Trigger | Cap / Rules |
|---|---|---|---|
| **MathGrid / Ops Sprint / Sequence Lab / Echo Grid** | Rewarded Video | User explicitly taps **Hint / +10s Boost / Rule Clue / Quick Peek** | Opt-in only; skipped if Pro purchased; timer pauses cleanly while ad shows |
| **Post-Run (Standalone Practice / Single Daily)** | Interstitial | After every **3rd** completed standalone run | **Never** mid-game, **never** on app open, **never** between Daily Triad stages (only after Triad completion if eligible & capped), skipped if offline or Pro |
| **All Screens** | Banner Ads | **None** | Zero banner clutter |
