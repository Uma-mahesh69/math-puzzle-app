# UX Design & Wireframes: MathGrid Daily

*Role: UX Designer | Date: 2026-11-27*

## 1. Screen Inventory

1. **Onboarding Flow (First Launch, 3 concise cards — skippable):**
   - Card 1: Intersecting equations + PEMDAS rule visual.
   - Card 2: Tap to enter digits, tap **Check** to validate, use **Hint** if stuck.
   - Card 3: One shared Daily Puzzle at `00:00 UTC` + unlimited Practice + offline play.
2. **Home Screen:**
   - Top bar: App title, Streak badge (`🔥 N`), Settings gear icon.
   - Hero Card: **Today's Daily Puzzle** (Day `#N`, UTC countdown to next puzzle, Difficulty pill, Status: Ready / In Progress / Solved, CTA: Play / Continue / View & Share). Plus subtle link to **View Yesterday's Puzzle** (read-only).
   - Practice Section: Easy (`3×3`), Medium (`4×4`), Hard (`5×5`) cards showing local solved count & best score.
   - Compact Stats Summary strip: Daily Solved, Best Streak, Total Score.
3. **Puzzle Screen:**
   - Header: Mode badge (Daily `#N` or Practice), Difficulty, Timer (`mm:ss`), Back button.
   - Interactive Equation Grid: Responsive sized cells (`>= 40dp` even on `360dp` screens in Hard `5×5`, `48dp+` in Easy/Medium) with distinct styling for:
     - Given (locked, subtle tinted surface, bold ink)
     - Empty / Selected (high-contrast focus ring)
     - Filled (player digit)
     - Hinted (locked amber badge + lightbulb indicator — color-blind safe!)
     - Incorrect after Check (coral border + `!` / cross micro-badge — color-blind safe!)
   - Action Bar: **Clear**, **Hint** (shows film/ad badge for free users, infinity/sparkle badge for Pro), **Check**.
   - Custom Digit Pad (`0–9` + Backspace) with `>= 48dp` button heights.
   - Completion Modal/Sheet: Time, Score breakdown, Streak update, **Share Result** button (Daily & Practice), **Play Next Practice** / **Done**.
4. **Settings & Store Screen:**
   - **Remove Ads & Unlimited Hints ($2.99 one-time):** Purchase CTA + **Restore Purchases** button + active entitlement badge.
   - Preferences: Sound Effects toggle, Haptic Feedback toggle, Theme mode (System / Light / Dark).
   - Privacy & Compliance: Manage Ad Consent (UMP — shown when privacy options required or always accessible), Privacy Policy link, Replay Tutorial button, App Version.

## 2. ASCII Wireframe — Puzzle Screen

```text
+------------------------------------------+
| <-  Daily #1 · Medium        ⏱ 01:24     |
+------------------------------------------+
|  Order of operations: × ÷ before + −     |
|                                          |
|   [ 4 ] + [   ] × [ 2 ]  =  [10]         |
|     +       −       +                    |
|   [   ] − [ 5 ] + [   ]  =  [ 2]         |
|     ×       +       −                    |
|   [ 3 ] + [   ] − [ 1 ]  =  [ 6]         |
|     =       =       =                    |
|   [19]    [ 2]    [ 5]                   |
|                                          |
+------------------------------------------+
|  [ Clear ]   [ Hint (Ad) ]   [ Check ]   |
+------------------------------------------+
|  [ 1 ]  [ 2 ]  [ 3 ]  [ 4 ]  [ 5 ]       |
|  [ 6 ]  [ 7 ]  [ 8 ]  [ 9 ]  [ 0 ]  [⌫]  |
+------------------------------------------+
```

## 3. Accessibility & Edge States

- **Touch targets:** Keypad and action buttons `>= 48dp` height; grid tiles scale cleanly to fit `320dp–600dp+` widths without horizontal clipping (`FittedBox` / responsive layout).
- **Color-blind safety:** Never rely on color alone:
  - Hinted cells show a subtle corner indicator/icon (`★` / lightbulb) in addition to amber tint.
  - Incorrect cells after Check show a coral border + subtle `✕` dot and shake/message.
- **Text scaling:** Uses `MediaQuery.textScalerOf(context)` safely with `SingleChildScrollView` and clamped cell numerals so large system fonts never overflow or clip buttons.
- **Contrast:** >= 4.5:1 text-to-background contrast in both Light and Dark themes.
- **Offline & Ad Failure States:** Puzzles generate and save 100% locally offline. Hint button shows an informative snackbar if offline or ad fails to load; interstitials are silently skipped if offline or not ready.

## 4. Ad Placement Map (Respectful Monetisation)

| Surface | Ad Type | Trigger | Cap / Rules |
|---|---|---|---|
| Puzzle Screen | Rewarded Video | User explicitly taps **Hint** | Never forced; skipped entirely if Ad-Free purchased |
| Post-Puzzle Transition | Interstitial | After every **3rd** completed puzzle | Never mid-puzzle; never on app start; skipped if offline, not loaded, or Ad-Free purchased |
| Everywhere | Banner Ads | **None** | Zero banner ads in v1 per PRD |
