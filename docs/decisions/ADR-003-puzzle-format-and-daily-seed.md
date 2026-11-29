# ADR-003: Puzzle Format, Uniqueness Verification & Daily Seed

**Date:** 2026-11-27  
**Status:** Accepted  
**Role:** Game Designer & Tech Lead

## Context

The PRD specifies a crossmath-style grid of intersecting horizontal and vertical equations with single-digit (`0–9`) inputs, guaranteed unique solutions, three difficulty tiers (Easy `3×3`, Medium `4×4`, Hard `5×5`), and a globally consistent daily puzzle at `00:00 UTC`.

## Decisions

1. **Grid Sizes & Operators**
   - **Easy (`3×3`):** 9 number cells, 3 row equations + 3 column equations, `+` and `−`, 5 blank cells (4 givens).
   - **Medium (`4×4`):** 16 number cells, 4 row + 4 column equations, `+`, `−`, `×`, 8 blank cells (8 givens).
   - **Hard (`5×5`):** 25 number cells, 5 row + 5 column equations, `+`, `−`, `×`, `÷` (at most one exact integer `÷` per equation), 11 blank cells (14 givens).
   - **Digit domain:** `0–9` overall (`1–9` required for operands adjacent to `×` or `÷` to avoid degenerate `0 × X = 0` ambiguity and zero-division).
   - **Operator precedence:** Standard mathematical order of operations (`×` and `÷` evaluated left-to-right before `+` and `−`). Division must be exact integer division (`dividend % divisor == 0`, `divisor != 0`).

2. **Deterministic Cross-Platform PRNG**
   - Use an explicit 32-bit `Mulberry32` PRNG seeded by an FNV-1a hash of `"daily:<YYYY-MM-DD>"` (or integer practice seed) rather than relying on `dart:math.Random` internals, ensuring bit-for-bit identical daily puzzles across all devices and Dart versions.

3. **Independent Uniqueness Verification**
   - The generator constructs a valid filled grid and operators, then carves cells down to the target blank count while checking uniqueness.
   - Before returning any puzzle, an **independent** exact solver (`PuzzleSolver`) with domain propagation + MRV backtracking counts solutions up to 2 and rejects any puzzle where `solutionCount != 1`.

4. **Daily UTC Rollover & Clock-Rollback Protection**
   - Day boundary is `00:00:00 UTC`. Daily difficulty follows a deterministic weekly cadence: Mon/Thu = Easy, Tue/Fri/Sun = Medium, Wed/Sat = Hard.
   - Local storage persists `maxUtcDateSeen` and `completedDailyDates`. If the device clock is set backward (`todayUtc < maxUtcDateSeen`), completed dates cannot be re-scored for streak credit and existing streak state is preserved without corruption.

## Cost of Reversal

Low before launch; after launch, changing daily seed hashing or weekly difficulty cadence would alter puzzles for a given date, so seed version `v1:` prefix is included in daily seed keys.
