# Visual Identity & Style Guide: MathGrid Daily

*Role: UX / Brand Designer | Date: 2026-11-27*

## 1. Brand Personality

Crisp, calm, tactile — inspired by graph-paper notebooks and modern editorial logic games. Zero visual clutter, zero neon casino aesthetics.

## 2. Color Palette (WCAG AA >= 4.5:1 Verified)

### Light Theme ("Warm Paper")
- **Background:** `#F7F6F2`
- **Card / Surface:** `#FFFFFF`
- **Tinted Cell (Given):** `#E9ECEF`
- **Primary Ink:** `#141B24`
- **Secondary Ink:** `#52606D`
- **Primary Accent (Deep Teal-Emerald):** `#0F766E` (white text `#FFFFFF`, contrast ~5.4:1)
- **Selected Cell Ring:** `#0F766E` (`2.5px` stroke, `#E6F4F1` fill)
- **Hint Accent (Warm Amber):** `#B45309` text / `#FEF3C7` fill
- **Error Accent (Coral Red):** `#B91C1C` text / `#FEE2E2` fill
- **Operator / Result Badge:** `#E2E8F0` fill / `#1E293B` ink

### Dark Theme ("Midnight Slate")
- **Background:** `#0F172A`
- **Card / Surface:** `#1E293B`
- **Tinted Cell (Given):** `#334155`
- **Primary Ink:** `#F8FAFC`
- **Secondary Ink:** `#94A3B8`
- **Primary Accent:** `#2DD4BF` (dark ink `#042F2E` on filled buttons)
- **Selected Cell Ring:** `#2DD4BF` (`2.5px` stroke, `#134E4A` fill)
- **Hint Accent:** `#FCD34D` text / `#451A03` fill
- **Error Accent:** `#FCA5A5` text / `#450A0A` fill

## 3. Typography

- Use clean system geometric/sans (`Roboto` on Android) with `tabularFigures` (`FontFeature.tabularFigures()`) for timers, scores, and grid digits so numbers never jitter as timers tick.
- Grid digits: bold `20–24sp` (responsive to cell size).
- Operators (`+`, `−`, `×`, `÷`, `=`): medium `16–20sp`.

## 4. App Icon Concept & Assets

- **Original Icon (`ic_launcher`):** Rounded square in deep teal (`#0F766E`) featuring a clean `2×2` grid motif with `+` and `=` symbols in warm cream (`#F7F6F2`) and one highlighted emerald-gold solved tile (`#F59E0B`).
- **Assets List:**
  - `assets/config/app_config.example.json` (committed template for product IDs, ad IDs, privacy URL)
  - `assets/config/app_config.local.json` (git-ignored local overrides for production IDs)
  - Android adaptive launcher icons (`mipmap-anydpi-v26` + PNG fallbacks)
