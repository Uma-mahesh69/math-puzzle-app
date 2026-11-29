# Game Design Document: MathGrid Daily

*Role: Game Designer | Date: 2026-11-27*

## 1. Core Concept & Rules

**MathGrid Daily** is an original intersecting-equation grid puzzle:
- Every row and every column forms a complete arithmetic equation ending in `= <target>`.
- Some number cells are pre-filled (locked clues); the remaining cells are empty.
- The player taps any empty cell and enters a single digit (`0–9`) using the on-screen number pad.
- **Order of operations:** Standard arithmetic precedence (`×` and `÷` left-to-right before `+` and `−`). Division is always exact integer division with no remainders.
- **Submission checking:** Errors are checked only when the player taps **Check** (not live per keystroke), preventing trial-and-error guessing. Incorrect cells are highlighted so the player can revise them.

## 2. Difficulty Tiers

| Tier | Grid Size | Equations | Allowed Operators | Blanks (Givens) | Target Gen Time |
|------|-----------|-----------|-------------------|-----------------|-----------------|
| Easy | `3 × 3` (9 cells) | 3 row + 3 col | `+`, `−` | 5 blanks (4 givens) | < 10 ms |
| Medium | `4 × 4` (16 cells) | 4 row + 4 col | `+`, `−`, `×` | 8 blanks (8 givens) | < 20 ms |
| Hard | `5 × 5` (25 cells) | 5 row + 5 col | `+`, `−`, `×`, `÷` (max 1 `÷`/eq) | 11 blanks (14 givens) | < 40 ms |

### Difficulty Progression
- **Daily Mode:** Deterministic weekly rotation by UTC weekday (Mon/Thu: Easy, Tue/Fri/Sun: Medium, Wed/Sat: Hard) so everyone gets the same difficulty and puzzle each day.
- **Practice Mode:** Players choose Easy, Medium, or Hard freely, with a local solved counter and difficulty recommendation banner encouraging progression as they master each tier.

## 3. Procedural Generation & Uniqueness Proof

1. Seed explicit `Mulberry32` PRNG (`SeededRng`) from the puzzle seed (`"v1:daily:YYYY-MM-DD"` or practice seed).
2. Sample a complete solution grid of digits `0–9` (constraining operands adjacent to `×`/`÷` to `1–9` to prevent degenerate `0 × x = 0` ties) and sample row/column operators respecting tier rules and exact integer division.
3. Evaluate every row and column equation to compute target results (re-sampling if targets fall outside clean readable bounds, e.g. `[-50, 200]`).
4. Shuffle cell coordinates and greedily carve cells up to the target blank count:
   - Tentatively remove a cell.
   - Run exact uniqueness solver (`countSolutions(..., limit: 2)`).
   - Keep the cell blank only if `solutionCount == 1`; otherwise restore it and try the next candidate.
5. Verify the finished puzzle with an **independent** second solver pass (`IndependentVerifier`) before returning. If target blank count wasn't reached on a rare grid, restart with next attempt counter deterministically derived from the seed.

## 4. Daily Seed, Time Zones & Clock Tampering

- **Boundary:** `00:00:00 UTC`.
- **Epoch:** Day `#1` = `2026-11-27` UTC (days earlier than epoch clamp to `#1` cleanly while still hashing the actual UTC date string).
- **Yesterday's Puzzle:** Accessible read-only from the Daily card ("View Yesterday") showing the board/solution without awarding streak credit.
- **Clock Rollback Protection:** Persist `maxUtcDateSeen` and `completedDailyDates`. If the system clock moves backwards (`todayUtc < maxUtcDateSeen`), already-completed days cannot re-increment streaks, and active streaks are computed from contiguous completed UTC dates without corrupting `bestStreak`.

## 5. Hint System

- Tapping **Hint** selects an unrevealed target cell (preferring an empty cell, or an incorrect cell if all cells are filled).
- **Free users:** Triggers a rewarded ad. If offline or the ad fails to load/complete, no cell is revealed and a clear snackbar explains why.
- **Ad-free users (purchased):** Reveals the cell immediately with no ad.
- Hinted cells are locked and tracked (`hinted` state) for both scoring and the spoiler-free share grid.

## 6. Scoring & Streaks

- **Base points:** Easy = `100`, Medium = `250`, Hard = `500`.
- **Speed bonus:** Up to `+150` based on solve time under par (`Easy 120s`, `Medium 240s`, `Hard 420s`).
- **Accuracy & hint adjustment:** `-15` per wrong submission check, `-25` per hint used; minimum `50` points on any valid solve.
- **Daily streak:** Consecutive UTC days solved (`currentStreak`, `bestStreak`). Missing >= 1 UTC day resets `currentStreak` to `0` (until today is solved, setting it to `1`).

## 7. Spoiler-Free Share Format

```text
MathGrid Daily #1 (Medium)
⏱️ 01:42 | 🔥 Streak: 4 | ⭐ 315 pts
⬜🟩🟩⬜
🟩🟨🟩🟩
⬜🟩⬜🟩
🟩🟩🟨⬜
```
Legend: `⬜` = given clue, `🟩` = solved by player, `🟨` = revealed via hint. No solution digits appear anywhere in the shared text.

## 8. Originality Checklist

- Original title ("MathGrid Daily"), original warm paper/slate-emerald visual identity, original spoiler-free emoji grid mapping, original procedural generator + independent solver.
- No copied puzzles, brand names, icons, or UI assets from Crossmath, Math Riddles, or Sudoku.com.
