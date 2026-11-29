# Product Requirements Document (PRD)

*Role: Product Manager | Date: 2026-11-27 | Version: 1.0*

> **Learning note:** A PRD is the single source of truth for what you're building. It tells every team member (or future-you) what the product does, for whom, and why — without prescribing how to build it. User stories describe behavior from the user's perspective, and acceptance criteria define "done" in testable terms.

## Vision

A clean, respectful math puzzle game that gives everyone a daily mental challenge worth sharing. One puzzle, same for everyone, every day — plus unlimited practice. No ambiguous answers, no ad overload, no content cap.

## Objectives and Key Results

| Objective | Key Result | Timeline |
|-----------|-----------|----------|
| O1: Validate product-market fit | KR1: D7 retention ≥ 12% | Week 4 post-launch |
| O1 | KR2: Share rate ≥ 10% of daily solvers | Week 4 post-launch |
| O2: Reach revenue target | KR3: 500 DAU | Month 12 |
| O2 | KR4: $100/month revenue | Month 12 |
| O3: Ship with quality | KR5: Zero P0/P1 bugs at launch | Launch day |
| O3 | KR6: Pass Google Play review on first submission | Launch day |

## v1 Scope

### Must Have (MVP)

| ID | Feature | User Story |
|----|---------|-----------|
| M1 | Daily puzzle | As a player, I get one new puzzle each day (same for everyone) so I can compare with friends |
| M2 | Puzzle grid | As a player, I see a crossmath-style grid of intersecting equations and fill in the missing numbers |
| M3 | Unique solutions | As a player, every puzzle has exactly one valid answer so I'm never unfairly marked wrong |
| M4 | Procedural generation | As a player, I never run out of puzzles because they're generated algorithmically |
| M5 | Difficulty tiers | As a player, I can choose Easy, Medium, or Hard so the challenge fits my skill |
| M6 | Practice mode | As a player, I can play unlimited practice puzzles beyond the daily puzzle |
| M7 | Shareable results | As a player, I can share my daily result as a spoiler-free emoji grid |
| M8 | Streak tracking | As a player, I see my current and best streak of consecutive daily solves |
| M9 | Rewarded ads for hints | As a player, I can watch an ad to reveal one cell as a hint |
| M10 | Interstitial ads | As a player, I see an ad occasionally between puzzles (every 3–4 completions) |
| M11 | Ad-removal purchase | As a player, I can buy once ($2.99) to remove all ads and get unlimited hints |
| M12 | Purchase restoration | As a player, my purchase persists across reinstalls and devices |
| M13 | GDPR/UK consent | As a player in the EU/UK, I'm asked for ad consent before seeing personalised ads |
| M14 | Privacy policy | As a player, I can access the privacy policy from within the app |
| M15 | Offline play | As a player, I can play puzzles without internet (ads show when online) |

### Should Have (v1.1)

| ID | Feature |
|----|---------|
| S1 | Statistics screen (solve times, completion rates, streak history) |
| S2 | Onboarding tutorial (3–4 screens explaining the rules) |
| S3 | Dark mode |
| S4 | Sound effects and haptic feedback (with toggle) |

### Could Have (v1.2+)

| ID | Feature |
|----|---------|
| C1 | Weekly/monthly challenge puzzles |
| C2 | Achievement badges |
| C3 | Animated celebrations on solve |
| C4 | Multiple puzzle types (not just crossmath grid) |
| C5 | Leaderboard (anonymous, opt-in) |

### Non-Goals (Explicitly Out of Scope)

- User accounts or login
- Backend server (all data local)
- Multiplayer or real-time features
- Children under 13 as target audience
- Paid marketing or advertising spend
- iOS version (Android first)
- Subscription monetisation

## Acceptance Criteria (Must-Have Features)

### M1: Daily Puzzle
- [ ] A new puzzle is available each day at 00:00 UTC
- [ ] The same puzzle is generated for all users on the same date (date-based seed)
- [ ] Yesterday's puzzle can still be viewed but not replayed for streak credit
- [ ] The daily puzzle persists if the app is closed mid-solve

### M2: Puzzle Grid
- [ ] Grid displays as intersecting horizontal and vertical equations
- [ ] Player taps empty cells and enters a digit (0–9)
- [ ] Incorrect entries are shown after submission, not in real-time
- [ ] Grid size varies by difficulty (Easy: 3×3, Medium: 4×4, Hard: 5×5) [Estimate: exact sizes TBD in game design]

### M3: Unique Solutions
- [ ] Every generated puzzle has exactly one valid answer
- [ ] A solver function verifies uniqueness before the puzzle is served
- [ ] Property-based tests prove this across 10,000+ generated puzzles

### M4: Procedural Generation
- [ ] Puzzles are generated from a seed (date string for daily, random for practice)
- [ ] Generation completes in < 100ms on a mid-range Android device
- [ ] The generator never produces an unsolvable or multi-solution puzzle

### M5: Difficulty Tiers
- [ ] Easy, Medium, Hard available for practice mode
- [ ] Daily puzzle difficulty rotates or is fixed at Medium [Decision: TBD in game design]
- [ ] Difficulty affects grid size and operation complexity

### M6: Practice Mode
- [ ] Unlimited puzzles available on demand
- [ ] Player selects difficulty before starting
- [ ] Practice puzzles do not affect streak

### M7: Shareable Results
- [ ] After solving the daily puzzle, a "Share" button generates a text string
- [ ] The string includes: app name, day number, difficulty, solve time, and an emoji grid showing which cells were solved vs. hinted
- [ ] The string does NOT reveal the solution (spoiler-free)
- [ ] Sharing uses the system share sheet

### M8: Streak Tracking
- [ ] Current streak increments when today's daily puzzle is completed
- [ ] Streak resets to 0 if a day is missed
- [ ] Best streak is persisted locally
- [ ] Streak is visible on the home screen

### M9: Rewarded Ads for Hints
- [ ] Player can tap a "Hint" button to reveal one cell's correct value
- [ ] Before revealing, a rewarded ad is shown (using test ad ID during development)
- [ ] If the ad fails to load (e.g., offline), the hint is unavailable
- [ ] After ad-removal purchase, hints are free and unlimited

### M10: Interstitial Ads
- [ ] An interstitial ad is shown after every 3rd completed puzzle (practice or daily)
- [ ] Never shown mid-puzzle
- [ ] Uses test ad ID during development
- [ ] Skippable after 5 seconds

### M11: Ad-Removal Purchase
- [ ] A "Remove Ads" button is accessible from settings or a banner
- [ ] Triggers Google Play Billing flow for $2.99 one-time purchase
- [ ] After purchase, all ads stop and hints become free
- [ ] Purchase status is checked on every app start

### M12: Purchase Restoration
- [ ] On app start, the app queries Google Play for existing purchases
- [ ] If a valid purchase is found, ads are disabled and hints unlocked
- [ ] Works across reinstalls and device changes (same Google account)

### M13: GDPR/UK Consent
- [ ] On first launch, the app checks user location via Google UMP SDK
- [ ] If in EEA/UK/Switzerland, a consent dialog is shown before any ad request
- [ ] If consent is denied, only non-personalised ads are shown
- [ ] Consent choice is persisted and can be changed from settings

### M14: Privacy Policy
- [ ] A "Privacy Policy" link is available in the app's settings/about screen
- [ ] Opens the policy in the system browser
- [ ] Policy is hosted on GitHub Pages (free)

### M15: Offline Play
- [ ] Daily and practice puzzles work without internet
- [ ] Ads are simply not shown when offline
- [ ] Streak and game state are saved locally (SharedPreferences or Hive)

## Monetisation Rules

1. Rewarded ads: shown ONLY when the user requests a hint. Never forced.
2. Interstitial ads: shown after every 3rd completed puzzle. Never mid-puzzle.
3. No banner ads.
4. No video ads on app start.
5. The ad-removal purchase removes ALL ads and unlocks unlimited hints.
6. Use Google AdMob test ad IDs until the founder explicitly approves production IDs.

## Analytics Event List

| Event | Parameters | Purpose |
|-------|-----------|---------|
| `app_open` | timestamp, is_first_open | DAU tracking |
| `puzzle_start` | puzzle_type (daily/practice), difficulty, puzzle_id | Engagement |
| `puzzle_complete` | puzzle_id, solve_time_seconds, hints_used, difficulty | Retention/difficulty calibration |
| `puzzle_abandon` | puzzle_id, time_spent, cells_filled | Drop-off analysis |
| `hint_requested` | puzzle_id, hint_number | Monetisation health |
| `rewarded_ad_shown` | puzzle_id, ad_loaded_success | Ad revenue tracking |
| `interstitial_shown` | after_puzzle_count | Ad frequency monitoring |
| `share_tapped` | puzzle_id, share_method | Viral growth tracking |
| `purchase_started` | product_id | Conversion funnel |
| `purchase_completed` | product_id, price | Revenue |
| `purchase_restored` | product_id | Restoration reliability |
| `consent_shown` | — | Compliance |
| `consent_granted` | personalised_or_non | eCPM impact |

## Compliance Requirements

1. **Target audience:** Declare 13+ (teens and adults). Do NOT select any age group including children under 13.
2. **Data Safety:** Declare AdMob (advertising ID, shared with ad networks), Firebase Analytics (app usage, device info), Crashlytics (crash data). All encrypted in transit.
3. **Privacy policy:** Must be live at a public URL before submission. Must match Data Safety declarations.
4. **GDPR/UK consent:** Must use Google UMP SDK. Show consent dialog before first ad request for EEA/UK users.
5. **Content rating:** Complete IARC questionnaire. Expected: Everyone / PEGI 3.
6. **app-ads.txt:** Host at developer website URL declared in Play Console.
7. **Testing track:** 12 testers for 14 consecutive days before production access.
8. **No real ad/billing IDs in source code.** Use test IDs; production IDs via local config excluded from Git.

## Open Questions

1. Exact grid sizes per difficulty tier — to be decided in game design document.
2. Daily puzzle difficulty — fixed at Medium, or rotating? TBD in game design.
3. App name — working title "MathGrid Daily"; final name TBD (need to check Play Store availability).
4. Privacy policy domain — will use GitHub Pages; exact URL TBD.
