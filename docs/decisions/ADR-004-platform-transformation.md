# ADR-004: Platform Transformation to MindForge (4-Mode Offline Brain & Math Club)

**Date:** 2026-11-30
**Status:** Accepted
**Roles:** Chief Product Officer, Mobile Game Director, Software Architect

## Context

The initial `MathGrid Daily` v1 prototype implemented a single crossmath grid puzzle. Phase 1 Audit and Phase 2 Market Research (`2026-11-30`) established that:
1. A single arithmetic grid faces heavy substitution risk against 10M+ Crossmath incumbents and provides insufficient variety or retention breadth.
2. Reference competitor **Matiks** (`com.matiks.app`, 5M+ Play downloads) succeeds by making math & brain training feel fast, multi-modal, and competitive, but draws 1–3★ complaints for first-launch UI overload, gacha card events, rating anxiety, and requires server-side matchmaking.
3. Brain trainers (**Elevate**, **Peak**, **Impulse**, **Lumosity**) suffer severe backlash for `$35–$45/yr` subscription walls, daily play caps, and unproven cognitive claims.

## Decisions

1. **Transform Product Identity to MindForge (Multi-Game Daily Math & Brain Club):**
   - Launch with **4 distinct, procedurally verified offline games**: **MathGrid** (Deductive Logic), **Ops Sprint** (Arithmetic Speed), **Sequence Lab** (Pattern Reasoning with Rule Insight), and **Echo Grid** (Spatial Working Memory).
   - Anchor daily habit with the **3-Stage Daily Triad** (`00:00 UTC`), **4-Skill Mastery** (`Logic`, `Speed`, `Patterns`, `Memory`), **XP/Ranks**, and **12 Milestones**.
2. **Preserve Android `applicationId` (`com.mathgriddaily.mathgrid_daily`):**
   - Keep `applicationId` and Dart package root `mathgrid_daily` unchanged to avoid irreversible Play/Firebase identity churn, while updating the user-facing app label (`MindForge`) and migrating `mathgrid_player_progress_v1` seamlessly into `mindforge_player_progress_v2`.
   - *Consequence:* If the founder creates a brand-new Play listing before publishing, they may optionally choose a fresh `applicationId` before the very first Play Store upload; once published, `applicationId` is permanent.
3. **Zero-Server Async Friend Challenges (`MF1-...`) Instead of Live Multiplayer:**
   - Encode deterministic seed + difficulty + game + challenger score into a shareable offline Challenge Code. Defer live cloud leaderboards until `>= 2,000 DAU` and server-side replay anti-cheat can be funded.

## Cost of Reversal

- **Application ID:** Trivial before first Play Console upload; irreversible after first upload.
- **Modular Engines:** Low; every game engine lives independently inside `packages/mathgrid_engine` and `lib/games/game_registry.dart`.
