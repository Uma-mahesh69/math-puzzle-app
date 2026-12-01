# Visual Identity & Design System: MindForge

*Role: UX/UI Designer | Date: 2026-11-30*

## 1. Brand Visual Direction

**"Tactile Editorial Club"** — inspired by crisp graph-paper notebooks, NYT Games clarity, and calm ink typography. Warm cream paper in Light Mode; deep slate ink in Dark Mode. Distinct pillar colors subtly distinguish the 4 cognitive games while staying 100% harmonious inside one brand.

## 2. Color System (WCAG AA Contrast Verified)

### Core Surfaces & Ink
| Token | Warm Paper (Light) | Midnight Slate (Dark) | Role |
|---|---|---|---|
| `background` | `#F7F6F2` | `#0F172A` | Scaffold canvas |
| `surface` | `#FFFFFF` | `#1E293B` | Cards, grid tiles, sheets |
| `givenTile` | `#E9ECEF` | `#334155` | Locked tiles & neutral pills |
| `primaryInk` | `#141B24` | `#F8FAFC` | Primary headings & numerals |
| `secondaryInk` | `#52606D` | `#94A3B8` | Subtitles, metadata |
| `border` | `#CBD5E1` | `#475569` | Subtle 1px card & tile borders |
| `accent` (Teal-Emerald) | `#0F766E` | `#2DD4BF` | Primary CTAs, selected state |
| `accentSoft` | `#E6F4F1` | `#134E4A` | Selected tile & badge tint |
| `hintInk` / `hintFill` | `#B45309` / `#FEF3C7` | `#FCD34D` / `#451A03` | Hints, streaks, stars |
| `errorInk` / `errorFill` | `#B91C1C` / `#FEE2E2` | `#FCA5A5` / `#450A0A` | Errors, shield miss |

### Cognitive Pillar Accents (Subtle Badges & Mode Headers Only)
| Pillar / Game | Light Ink / Fill | Dark Ink / Fill | Icon |
|---|---|---|---|
| **Logic (`MathGrid`)** | `#0F766E` / `#E6F4F1` | `#2DD4BF` / `#134E4A` | `Icons.grid_4x4_rounded` |
| **Speed (`Ops Sprint`)** | `#B45309` / `#FEF3C7` | `#FCD34D` / `#451A03` | `Icons.bolt_rounded` |
| **Patterns (`Sequence Lab`)** | `#4338CA` / `#EEF2FF` | `#A5B4FC` / `#1E1B4B` | `Icons.auto_graph_rounded` |
| **Memory (`Echo Grid`)** | `#0369A1` / `#E0F2FE` | `#7DD3FC` / `#0C4A6E` | `Icons.memory_rounded` |

## 3. Typography & Motion

- **Font Family:** Clean geometric system sans (`Roboto` on Android) with `FontFeature.tabularFigures()` on every timer, score, streak, XP bar, and puzzle digit so numerals never jitter horizontally.
- **Hierarchy:**
  - Screen Title: `20–22sp` `FontWeight.w800`, tight `-0.3` tracking.
  - Card Headline: `16–18sp` `FontWeight.w800`.
  - Body / Rules: `14–15sp` `height: 1.45`.
  - Micro-labels / Pills: `11–12sp` `FontWeight.w700`.
- **Motion:** Purposeful `120ms–220ms` ease-out transitions on tile selections, study-bar countdowns, and milestone unlocks; zero gratuitous bounce or distracting background particles.

## 4. Component System

- **`EditorialCard`:** `16dp` radius, `0` elevation, `1px` `border` at `70%` alpha.
- **`PillarBadge`:** Compact rounded pill (`8dp` radius) pairing pillar icon + short label.
- **`PrimaryButton` / `TonalButton`:** Minimum `48dp` height across all forms and game controls.
- **`HintActionButton`:** Explicitly signals `Ad` icon for free users vs. `Lightbulb` icon for Pro—never misleading.

## 5. App Icon Direction

- Preserves the clean deep-teal (`#0F766E`) adaptive squircle canvas with a `2×2` tactile grid motif featuring `+` / `=` / glowing amber node (`#F59E0B`) representing the fusion of arithmetic, logic, pattern, and memory.
