# Test Strategy: MathGrid Daily

*Role: QA Engineer | Date: 2026-11-27*

## 1. Test Layers

### Layer 1: Pure Dart Engine Tests (`packages/mathgrid_engine/test/`)
- **Evaluator unit tests:** PEMDAS precedence (`×`/`÷` before `+`/`−`), left-to-right tie-breaking, negative intermediates, exact integer division rejection on non-zero remainders or zero divisors.
- **Uniqueness & Generation Property Tests:**
  - Generate **5,000+ distinct seeds per difficulty** (`Easy`, `Medium`, `Hard` = **15,000+ total puzzles**).
  - Assert every puzzle:
    1. Matches its stored known solution across all row & column target equations.
    2. Has **exactly 1** solution verified by an **independent solver** (`IndependentVerifier`, separate algorithm from generator).
    3. Measures mean/p95/max generation time and asserts fast generation (< 100ms budget).
- **Daily Schedule & Clock Edge-Case Tests:**
  - Identical UTC date produces bit-for-bit identical puzzle across repeated runs.
  - Explicit `23:59:59Z` -> `00:00:00Z` rollover triggers new day number and puzzle.
  - Different local timezones representing the same UTC instant resolve to the same daily puzzle.
  - Device clock set backwards does not break daily state or inflate streak counts.

### Layer 2: App Logic & Service Integration Tests (`test/`)
- **Storage & Streak persistence:** Mid-solve daily save/restore, yesterday view-only check, missed-day streak reset, clock rollback guard.
- **Monetisation & Ad Guards (using test doubles / fakes):**
  - Rewarded ad grants hint only on reward earned; failed/offline ad grants no hint.
  - Interstitial triggers only every 3rd completion, never mid-puzzle, never when `isAdFree == true`.
  - Purchase completion & `restorePurchases()` persist `isAdFree` across simulated fresh restart.
- **Analytics event checks:** Minimal & PRD-aligned events emitted with expected parameters.

### Layer 3: Widget & Accessibility Tests (`test/`)
- Onboarding flow, Home screen, Puzzle grid tap + keypad entry + Check + Hint + Completion dialog + Share trigger, Settings toggles & Restore Purchases.
- Small (`320×568`) and large (`800×1280` tablet) screen sizes without RenderFlex overflow.
- High text scaling (`textScaler: TextScaler.linear(1.6)`) without overflow.

### Layer 4: Static Analysis & Android Builds
- `dart analyze` and `flutter analyze` with zero issues.
- `flutter build apk --debug` and `flutter build appbundle --release` (unsigned until founder creates release keystore).
