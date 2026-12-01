# Test Strategy: MindForge

*Role: QA & Release Engineer | Date: 2026-11-30*

## 1. Pure Dart Engine Layer (`packages/mathgrid_engine/test/`)
1. **MathGrid (`mathgrid_engine`):** PEMDAS evaluator, Mulberry32 determinism, UTC rollover & clock-rollback tests, **15,000+ uniqueness-verified puzzles** (`5,000` Easy/Medium/Hard).
2. **Ops Sprint (`ops_sprint_engine_test.dart`):** Deterministic seeded streams, all 4 prompt kinds generated cleanly, division always exact integer, all 4 options distinct and valid, zero negative/overflow anomalies across `1,000+` seeds per tier.
3. **Sequence Lab (`sequence_lab_engine_test.dart`):** All 7 rule families generate non-empty rule explanations, 4 unique options containing exact answer, deterministic seeded runs across `1,000+` seeds per tier.
4. **Echo Grid (`echo_grid_engine_test.dart`):** Pattern & Order Echo rounds have unique coordinates inside `[0, size)`, target count bounds respected, deterministic across `1,000+` seeds per tier.
5. **Challenge Codec (`challenge_codec_test.dart`):** Round-trip encode/decode across all 4 games, all difficulties, max seeds/scores, and rejection of corrupted/invalid codes.

## 2. Platform Controller, Progression & Monetization (`test/`)
- **Backward Migration (`v1 -> v2`):** Legacy `mathgrid_player_progress_v1` JSON migrates streaks, completed dates, scores, settings, and `isAdFree`.
- **Daily Triad Progression:** Completing Stage 1 → 2 → 3 awards Triad Bonus XP, increments streak once per UTC day, respects clock-rollback guards.
- **4-Skill Mastery & Milestones:** Playing each mode increases XP, updates only the corresponding skill upward-friendly (never penalizing other skills for trying a new game), and unlocks milestones accurately.
- **Monetization & Ad Guards:**
  - Rewarded hints/boosts gate on ad completion when free, bypass ad when Pro.
  - Interstitial triggers only every 3rd standalone completion, never mid-game, never between Triad stages, never when Pro.
  - Purchase + Restore persist `isAdFree` across simulated fresh install.

## 3. Widget & Accessibility Tests (`test/`)
- Onboarding 3-slide completion → `Today` hub.
- Bottom navigation switching across `Today`, `Games`, `Progress`, and `Settings`.
- End-to-end playable flows for **MathGrid**, **Ops Sprint**, **Sequence Lab**, and **Echo Grid** + Challenge Code launch.
- Small (`320×568`) and tablet (`800×1280`) layouts at `1.6x` text scale with zero overflow exceptions in Light & Dark modes.

## 4. Static Analysis & Android Build
- `dart analyze` and `dart test` in `packages/mathgrid_engine`.
- `flutter analyze` and `flutter test` in root.
- `flutter build apk --debug` targeting installable Android APK.
