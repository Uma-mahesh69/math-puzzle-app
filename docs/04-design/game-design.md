# Game Design Document: MindForge Portfolio

*Role: Mobile Game Director & Game Designer | Date: 2026-11-30*

---

## 1. Portfolio Overview

MindForge unites **four procedurally generated, offline-first mental games** under a single **Daily Triad** ritual, a **4-Skill Mastery** model, and deterministic **Async Challenge Codes**.

| ID | Game Title | Pillar | Session Duration | Input Model | Hint Mechanic |
|---|---|---|---|---|---|
| `mathgrid` | **MathGrid** | Deductive Logic | 1.5–4 min | Tap grid cell + digit pad + Check | Reveal 1 blank/wrong cell |
| `ops_sprint` | **Ops Sprint** | Arithmetic Speed | 60 sec (45s Triad) | 4-option tap cards (no keyboard) | +10s Time Boost (once/run) |
| `sequence_lab` | **Sequence Lab** | Pattern Reasoning | 60–90 sec | 4-option tap cards (5 puzzles/run) | Reveal Rule Clue text |
| `echo_grid` | **Echo Grid** | Working Memory | 45–90 sec | 2-phase Memorize → Grid tap (5 rounds) | Quick Peek (1.0s re-flash) |

---

## 2. Game 1: MathGrid (Deductive Equations)

- **Purpose:** Deep constraint-satisfaction anchor; tests multi-step arithmetic deduction.
- **Rules:** Fill blank tiles (`0–9`, `1–9` adjacent to `×`/`÷`) so every row & column satisfies `= <target>` using standard PEMDAS precedence and exact integer division. Tap **Check** to validate (no live error spoilers).
- **Difficulty Tiers:**
  - **Easy (`3×3`):** `+`, `−`; 5 blanks; par `120s`; base `100` pts.
  - **Medium (`4×4`):** `+`, `−`, `×`; 8 blanks; par `240s`; base `250` pts.
  - **Hard (`5×5`):** `+`, `−`, `×`, `÷` (max 1 `÷`/equation); 11 blanks; par `420s`; base `500` pts.
- **Content Pipeline:** `packages/mathgrid_engine` (`Mulberry32` + `PuzzleSolver` MRV + `IndependentPuzzleVerifier` Shunting-Yard proof). Zero unsolvable or multi-solution boards.
- **Scoring & Stars:** `base + speedBonus(0..150) - hints*25 - mistakes*15` (min `50`). `3★`: 0 hints, ≤1 mistake, ≤ par; `2★`: ≤1 hint; `1★`: solved.
- **Day-1 Balance Improvement:** Daily MathGrid continues the global UTC difficulty cadence (`Mon/Thu Easy`, `Tue/Fri/Sun Medium`, `Wed/Sat Hard`), while the Daily Triad opens with approachable **Ops Sprint** & **Sequence/Echo** warm-ups and clearly offers an instant Easy Practice warm-up if a brand-new player lands on a Hard day.

---

## 3. Game 2: Ops Sprint (Arithmetic Speed & Focus)

- **Purpose:** Fast, rhythmic 60-second calculation workout delivering "esport flow" without server matchmaking anxiety or typing lag.
- **Target Motivation:** Beat personal high score & combo streak; sharpen calculation speed.
- **Core Loop:**
  1. Player starts a `60s` run (`45s` in Daily Triad Stage 1) driven by a deterministic `SeededRng`.
  2. Each prompt uses one of **4 rotating formats** so repetition never dulls attention:
     - **Evaluate:** `14 × 6 = ?` (or multi-step `8 × 4 + 7 = ?` at higher tiers)
     - **Missing Operand:** `? + 29 = 74` or `84 ÷ ? = 7`
     - **Missing Operator:** `18 [?] 4 = 72` (options `+`, `−`, `×`, `÷`)
     - **Quick Compare:** `7 × 8` vs `6 × 9` (options `<`, `=`, `>`)
  3. **Smart Distractors:** Generated close to the true answer (`±1`, `±2`, `±10`, sign/operation slip) and guaranteed distinct—never trivial random numbers far from the result.
  4. **Adaptive Ramp:** Every 4 consecutive correct answers steps internal level upward (within tier bounds: Easy = 1–2 digit `+ −` & small `×`; Medium = 2-digit `+ − × ÷`; Hard = 2-step PEMDAS, larger `×/÷`, squares/doubles).
- **Scoring & Stars:**
  - Correct answer: `+20 × multiplier` (multiplier rises `1x → 2x → 3x → 4x` every 4 streak).
  - Wrong answer: resets streak to `0` (`1x`), `-5` pts (clamped `>= 0`), brief `350ms` visual correction feedback so players see the right answer without losing flow.
  - End-of-run bonus: accuracy `>= 90%` adds `+40` Precision Bonus.
  - Stars: tiered by score & accuracy (`>= 85%` + threshold = `3★`).
- **Hint:** **"+10s Boost"** (available once per run; triggers Rewarded Ad for free users, instant for Pro). Pauses clock cleanly during ad display!
- **Replayability:** Post-run summary highlights **Solved, Accuracy %, Best Streak, and Missed Prompts Review** so players learn immediately.

---

## 4. Game 3: Sequence Lab (Number Patterns & Rule Induction)

- **Purpose:** Analytical pattern recognition with an **"Aha!" learning loop**—directly fixing competitor complaints (*Math Riddles*) about unexplained or ambiguous sequence answers.
- **Core Loop:**
  1. Each run contains **5 deterministic sequence puzzles** escalating smoothly from Puzzle 1 to Puzzle 5.
  2. Every sequence shows 5 visible numbers and 1 `?` slot (either final term or interior missing term on higher tiers), e.g. `3, 7, 15, 31, 63, ?`.
  3. **Unambiguous Rule Families (7 verified generators):**
     - Constant arithmetic step (`+d` / `−d`)
     - Geometric multiplier (`×r`)
     - Multiply-and-shift (`×a + b` / `×a − b`)
     - Increasing differences / second-order arithmetic (`+2, +4, +6, +8...`)
     - Alternating two-step rule (`+a, ×b, +a, ×b` or `+a, −b`)
     - Fibonacci-style sum (`t[n] = t[n-1] + t[n-2] + c`)
     - Squares / cubes with offset (`n² + c`)
  4. **Verification Guarantee:** Each generated sequence asserts unique 4-option choice values (true answer + 3 rule-plausible near-miss distractors) and a human-readable **Rule Explanation string** (`Rule: ×2 + 1` or `Differences grow by +3`).
  5. After tapping an option, the card reveals `Correct` or `Incorrect` AND displays the exact **Rule Insight** banner before advancing.
- **Scoring & Stars:**
  - Base `60`–`120` pts per puzzle by tier + first-try accuracy bonus (`+30` per puzzle) + speed factor; max ~`600`–`750` pts.
  - Hint: **"Rule Clue"** reveals a non-spoiler structural hint (e.g., *"Try checking `×2` plus or minus a small number"*).

---

## 5. Game 4: Echo Grid (Working Memory & Spatial Attention)

- **Purpose:** Non-arithmetic cognitive contrast! Gives users a refreshing visual-spatial working memory challenge when they want a break from numbers.
- **Core Loop (5 Escalating Rounds, 3 Shields):**
  - Each run alternates/progresses through two clean tactile sub-mechanics:
    1. **Pattern Echo:** A `3×3` / `4×4` / `5×5` grid illuminates `k` tiles (`3` to `8` targets) for a clear `1.5s–2.4s` Study bar countdown. Tiles hide; player taps the exact locations.
    2. **Order Echo:** Numbered nodes `1, 2, ..., k` appear on the grid. After the brief preview (or immediately when the player taps `1`!), the numbers mask into blank tiles and the player taps `2 → 3 → ... → k` in exact ascending order!
  - **Shield System (Fair Failure):** Player gets **3 shields** per 5-round run. Tapping a wrong tile flashes coral, deducts 1 shield (never wipes the whole run on one slip), and lets them continue; clearing a round without mistakes earns a **Clean Round** bonus.
- **Difficulty Tiers:**
  - **Easy:** `3×3` → `4×4`, `3–5` targets, generous `2.2s` study window.
  - **Medium:** `4×4`, `4–7` targets, `1.8s` study window, mixes Pattern & Order rounds.
  - **Hard:** `4×4` → `5×5`, `5–9` targets, `1.4s` study window, heavy Order Echo.
- **Hint:** **"Quick Peek"** re-illuminates remaining unfound targets for `1.0s` (Rewarded Ad for free users, instant for Pro).

---

## 6. Central Experience: The Daily Triad (`00:00 UTC`)

- Every UTC day unlocks one shared **Daily Triad** across three distinct cognitive stages:
  1. **Stage 1 — Ops Sprint (45s Daily Warm-Up):** Medium-calibrated seeded sprint.
  2. **Stage 2 — Pattern or Recall:** **Sequence Lab** on even UTC day numbers, **Echo Grid** on odd UTC day numbers (with all 4 standalone Daily modes still accessible from the Daily switcher or Games tab!).
  3. **Stage 3 — MathGrid Daily:** Global UTC daily grid.
- Completing all 3 stages marks **Today's Triad Complete**, increments the **Daily Triad Streak**, awards **+150 Triad Bonus XP**, and builds a **Unified Triad Share Card**:
```text
MindForge Daily #4 · Triad Complete ✅
🔥 Streak: 4 | ⭐ Total: 1,140 pts
⚡ Ops Sprint: 340 pts (92%)
🧩 Sequence Lab: 480 pts (5/5)
🔢 MathGrid: 320 pts · 01:54
⬜🟩🟩⬜
🟩🟨🟩🟩
⬜🟩⬜🟩
🟩🟩🟨⬜
```

---

## 7. Progression: XP, Ranks, 4-Skill Mastery & Milestones

- **XP & Player Rank:**
  - Every completed run awards XP (`20–120 XP` + `+150 XP` Daily Triad bonus + `+50 XP` Challenge Win bonus).
  - Smooth level curve: Level `L` requires `100 * L` XP to advance. Ranks: `1–2 Explorer`, `3–5 Tactician`, `6–9 Analyst`, `10–14 Strategist`, `15+ Grandmaster`.
- **4-Skill Mastery (`0–100` per skill: Logic, Speed, Patterns, Memory):**
  - Updated with an **upward-friendly weighted moving average** (`70%` previous + `30%` new performance if higher, or gentle `90%/10%` blend if lower, floored so **trying a new game mode NEVER lowers your other skills**).
- **12 Launch Milestones (Real Gameplay Feats):**
  1. *First Spark* (Complete your first game)
  2. *Triad Finisher* (Complete your first Daily Triad)
  3. *Three-Day Habit* (3-day Daily streak)
  4. *Weekly Club* (7-day Daily streak)
  5. *Pure Deduction* (Solve a MathGrid with 0 hints & 0 mistakes)
  6. *Hard Grid Master* (Solve a Hard 5×5 MathGrid)
  7. *Combo Runner* (Reach 12+ streak in Ops Sprint)
  8. *Precision Sprinter* (Finish Ops Sprint with `>= 95%` accuracy)
  9. *Rule Decoder* (Score `5/5` in Sequence Lab)
  10. *Photographic Pulse* (Clear all 5 Echo Grid rounds with 0 shields lost)
  11. *All-Rounder* (Play all 4 distinct game modes)
  12. *Friendly Rival* (Complete an Async Friend Challenge)

---

## 8. Async Friend Challenges ("Duel by Code")

- **Format:** `MF1-<GAME>-<DIFF>-<SEED>-<SCORE>`
  - `<GAME>`: `GRD` (`mathgrid`), `SPR` (`ops_sprint`), `SEQ` (`sequence_lab`), `ECH` (`echo_grid`)
  - `<DIFF>`: `E` (`easy`), `M` (`medium`), `H` (`hard`)
  - `<SEED>`: base-36 unsigned 31-bit integer (compact, unambiguous alphanumeric!)
  - `<SCORE>`: base-36 integer score achieved by challenger (plus optional check digit so typos are caught cleanly!)
  - Example: `MF1-SEQ-M-1K9F2-B4` (readable, easily pasted in WhatsApp/Discord).
- **Fairness:** Both players play the exact same deterministic `SeededRng` puzzle/question stream/grid sequence offline! On completion, the receiver sees **You vs. Friend** (`Win`, `Tie`, or `Difference`) and can immediately generate a reply Challenge Card.
