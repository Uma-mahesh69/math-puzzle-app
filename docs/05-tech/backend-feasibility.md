# Backend Feasibility & Future Online Architecture: MindForge

*Role: Mobile Software Architect | Date: 2026-11-30*

## 1. Launch Decision: Zero-Backend + Async Seeded Challenges (`v2.0`)

Under the founder's constraints (`$0` ongoing server budget, no credit card services, solo maintenance alongside studies), **a real-time multiplayer or live leaderboard backend is NOT justified for v2.0**:
- **Why:**
  1. **Cost & Abuse Risk:** Free-tier Firebase/Supabase quotas do not protect against spam writes, bot score submissions, or runaway egress if an app spikes on Shorts/Reddit.
  2. **Anti-Cheat Overhead:** Real-time duels or global scoreboards require server-side authoritative clocks, replay/hash verification, Play Integrity / App Check attestation, and account auth—otherwise top ranks fill with spoofed `999999` scores within days (which destroys user trust worse than having no global leaderboard).
  3. **Cold-Start Liquidity:** Real-time 1v1 matchmaking with `<500` DAU either leaves players waiting in empty lobbies or forces fake bots.
- **Launch Solution:** **Deterministic Seeded Challenge Codes (`MF1-...`)** run 100% offline. Friends share a compact code encoding `(game, difficulty, seed, score)` and compete on the *exact* same generated puzzle/run with zero servers, zero fake bots, and zero fabricated global rankings.

---

## 2. Future Cloud Architecture (Post-Product-Market-Fit, `>= 2,000 DAU` & `$300+/mo`)

When MindForge validates retention (`D7 >= 10%`) and revenue covers infrastructure, online features can be layered cleanly behind service interfaces without rewriting the engines:

| Component | Recommended Service | Cost Trigger | Anti-Cheat & Security Model |
|---|---|---|---|
| **Anonymous Auth** | Firebase Auth (Anonymous + optional Google Sign-In) | Free within limits | Required before writing any remote score |
| **Daily Seed & Score Verification** | Cloud Functions (Node/Dart) or Supabase Edge Functions | Pay-as-you-go (Blaze) | Client submits `(seed, moveLog/answerHash, elapsedMs)`; server replays deterministic engine (`packages/mathgrid_engine`) to validate score before writing! |
| **Abuse Prevention** | Google Play Integrity API + Firebase App Check | Free / usage-based | Rejects rooted/tampered APK API calls |
| **Weekly / Friend Leagues** | Firestore / Postgres partitioned by `weekKey + tier` | ~$5–$25/mo at 5K DAU | Cohort-sized 30-player weekly brackets (Duolingo-style) instead of one unmotivated global table |
| **Estimated Minimum Safe Budget** | — | **`$25–$50/month` cap + billing alerts** | Never deploy live leaderboards without billing caps and server-side replay verification |
