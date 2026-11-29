# Pre-mortem: Why This App Failed After 6 Months

*Role: Strategy Analyst | Date: 2026-11-27*

> **Learning note:** A pre-mortem imagines the project has already failed and asks "why?" before you start. It's the opposite of a post-mortem (which asks after failure). Real teams do this to surface risks that optimism hides. Each failure mode below gets a mitigation — not to eliminate risk, but to reduce it enough to proceed.

## Top 10 Failure Modes

### 1. Insufficient Organic Discovery (Likelihood: HIGH)
**What went wrong:** The app never broke through Play's algorithm. With no paid marketing, no audience, and established competitors with millions of downloads, DAU stayed below 50.
**Mitigation:** Invest heavily in ASO from day one. Target long-tail keywords ("daily math puzzle", "math challenge share"). Build the share mechanic as the primary growth engine. Submit to indie game communities. [Assumption: ASO effectiveness for indie apps]

### 2. The Share Mechanic Didn't Go Viral (Likelihood: HIGH)
**What went wrong:** Daily puzzle results weren't interesting enough to share. People didn't understand the shared grid, or the puzzle wasn't "social" enough.
**Mitigation:** Test the share format with real users during closed testing. Make results visually distinctive, spoiler-free, and immediately understandable. Study Wordle's grid format. Include streak counter and difficulty indicator. [Assumption]

### 3. Developer Burnout / Time Constraints (Likelihood: HIGH)
**What went wrong:** At 12 hours/week alongside studies, progress was too slow. Features took 3× longer than estimated. Motivation died after weeks without traction.
**Mitigation:** Ship absolute minimum v1 as fast as possible. Hard scope limit — if it's not must-have, it waits. 30% buffer in every estimate. Celebrate small milestones. [Assumption]

### 4. Puzzle Design Wasn't Engaging Enough (Likelihood: MEDIUM)
**What went wrong:** Generated puzzles felt mechanical and repetitive. Difficulty curve was wrong — too easy (boring) or too hard (frustrating). Users churned after day 3.
**Mitigation:** Invest in the difficulty model. Playtest with diverse skill levels during closed testing. Track solve times and completion rates. Plan to iterate generation algorithm based on data. [Assumption]

### 5. Retention Dropped After Week 1 (Likelihood: MEDIUM)
**What went wrong:** D1 retention ~30%, but D7 dropped below 10% and D30 near zero. Without progression or social features, no reason to return.
**Mitigation:** Daily puzzle mechanic is the primary retention tool. Add streak tracking, simple progression (difficulty tiers), weekly/monthly stats. Keep these in v1 scope. [Estimate: based on casual game retention benchmarks]

### 6. Ad Revenue Was Lower Than Projected (Likelihood: MEDIUM)
**What went wrong:** eCPMs were lower than benchmarks because the app's small user base didn't attract premium advertisers. Blended eCPM was $3–5 instead of $7–15. Revenue at 200 DAU was $5–10/month.
**Mitigation:** Set realistic expectations. Business model already shows 200 DAU is not enough. Focus on DAU growth, not eCPM optimization, in first 6 months. Consider mediation (AdMob + other networks). [Estimate: based on indie developer reports]

### 7. Google Play Policy Rejection or Suspension (Likelihood: MEDIUM-LOW)
**What went wrong:** App rejected/suspended for a policy violation — ad implementation, data safety declarations, or target audience. Recovery took weeks, killing momentum.
**Mitigation:** Complete compliance plan before submission. Use test ad IDs during development. Triple-check Data Safety form. Declare target audience correctly. Privacy policy live before submission. [Verified: Google Play policy enforcement is strict for new accounts]

### 8. Technical Debt Slowed Feature Development (Likelihood: MEDIUM-LOW)
**What went wrong:** Early shortcuts made it painful to add features or fix bugs. Puzzle engine tangled with UI; testing unreliable.
**Mitigation:** Enforce architecture from the start: puzzle engine as a pure, testable library separate from UI. Write tests alongside code. Keep dependencies minimal and pinned. [Assumption]

### 9. The Closed Testing Gate Blocked Launch (Likelihood: LOW-MEDIUM)
**What went wrong:** Couldn't recruit or retain 12 testers for 14 consecutive days. Or production access denied due to low engagement during testing.
**Mitigation:** Line up 20 testers before submitting. Brief testers on expectations: install, use daily for 2+ weeks. Start recruitment in Stage 2. [Verified: 12 testers for 14 days is current requirement]

### 10. A Competitor Launched a Similar "Daily Math" App (Likelihood: LOW)
**What went wrong:** A well-funded studio saw the same opportunity and launched with a marketing budget, capturing the niche first.
**Mitigation:** Speed to market matters but isn't decisive. Focus on community and unique mechanics. The share mechanic + community create a moat over time. First-mover advantage is weaker than execution advantage. [Assumption]
