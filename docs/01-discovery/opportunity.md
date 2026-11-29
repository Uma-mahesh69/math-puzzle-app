# Opportunity Analysis

*Role: Product Manager | Date: 2026-11-27*

## Verified Market Gaps

1. **No "Wordle for math."** No math puzzle app has combined a daily challenge with a viral shareable-results mechanic at scale. Numberle variants exist but are too simple and haven't achieved critical mass. [Assumption: based on absence in competitor features and search results]

2. **Content exhaustion.** Multiple top apps (Math Riddles, Math Master, Math Puzzles & Brain Teasers) have review complaints about running out of puzzles. Procedural generation with mathematically verified unique solutions directly fixes this. [Verified: review themes]

3. **Ad frustration.** The #1 complaint across every competitor. An app with a genuinely respectful ad model—rewarded-only hints, rare interstitials, reliable ad-removal purchase—can differentiate on user experience. [Verified: universal across reviews]

4. **Solution ambiguity.** Users of Math Riddles and others complain about puzzles with multiple valid answers being marked wrong. Mathematical verification of unique solutions is a technical moat. [Verified: review themes]

5. **Broken purchases.** Crossmath users report ad-removal purchases not persisting across reinstalls. Proper Play Billing implementation with purchase restoration is a trust differentiator. [Verified: Crossmath reviews]

## Three Candidate Concepts

### Concept A: "MathGrid Daily"
A daily crossmath-style grid puzzle where every cell is part of intersecting arithmetic equations. One puzzle per day (same for everyone via date-seed), plus unlimited procedurally generated practice puzzles. Results shareable as an emoji grid. Clean, minimal UI.

### Concept B: "Number Chain Challenge"
A daily number-sequence puzzle: identify the pattern and predict the next numbers. Chain multiple patterns for higher scores. Social leaderboard.

### Concept C: "Equation Builder"
Given a target number and a set of digits/operations, build the unique equation that produces the result. Daily challenge + infinite practice. Difficulty scales with the number of operations.

## Scoring

| Criterion (Weight) | A: MathGrid | B: Number Chain | C: Equation Builder |
|---------------------|-------------|-----------------|---------------------|
| Differentiation (25%) | 9 | 6 | 7 |
| Solo dev feasibility (25%) | 8 | 7 | 8 |
| Retention potential (20%) | 9 | 6 | 7 |
| Monetisation potential (15%) | 8 | 6 | 7 |
| Policy risk (15%) | 8 | 8 | 8 |
| **Weighted total** | **8.55** | **6.55** | **7.40** |

## Recommendation: Concept A — MathGrid Daily

**Rationale:**
- The crossmath grid format is proven at 10M+ downloads (Crossmath), but no one combines it with Wordle-style daily + share
- Grid generation is algorithmically well-understood → feasible for a solo developer
- Natural hint moments (reveal a cell) create organic rewarded-ad placements
- The daily mechanic drives retention; the share mechanic drives organic growth
- Mathematical verification of unique solutions is a defensible technical differentiator

**Risk:** Crossmath is a strong incumbent. Mitigation: we compete on the daily/share mechanic and ad model, not on grid puzzles alone.
