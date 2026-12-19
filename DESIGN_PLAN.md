# TailorMaster — Master Design Plan (UI, UX, Design System & CAD Visual Specification)

> **Role of This Document:** Complete visual, interaction, UX, responsive-layout, and CAD-annotation blueprint for **TailorMaster** V1 (Pattern-Drafting & Cutting Markings — **Blouse Variants First**), with clean forward hooks for future garments (Churidar, Kurti, Kids) and Boutique Suite modules.
>
> **Companion Documents:**
> - [`PROJECT_UNDERSTANDING.md`](file:///a:/TailorMaster/PROJECT_UNDERSTANDING.md) — Discovery audit of all references & 25 extracted 4K screenshots
> - [`IMPLEMENTATION_PLAN.md`](file:///a:/TailorMaster/IMPLEMENTATION_PLAN.md) — Exact math formulas, Dart/Flutter architecture, DB schema, serializers, tests & Phase 0–12 release plan
> - [`TAILORING_RESEARCH_KNOWLEDGE_BASE.md`](file:///a:/TailorMaster/TAILORING_RESEARCH_KNOWLEDGE_BASE.md) — Tailoring domain research, cloth marking/stitching rules, Fit Doctor & ASTM D6673 CAD specs
>
> **Locked V1 Decisions:**
> 1. **Scope:** Pattern-drafting & cutting markings only (lean Customer + Measurement profiles needed for repeat drafting; no heavy GST/POS/inventory/staff ERP in V1).
> 2. **Stack:** **Flutter (Dart)** — Android & iOS phone-first, tablet-ready, Windows desktop-ready later.
> 3. **Rollout:** Sequential, one output & variant at a time — **On-Screen Marking Guide → Tiled A4/A3 PDF → A0/24" Roll PDF → Projector Mode → Plotter/Laser Vector (`.plt` / `.dxf` / `.svg`)**.
> 4. **Garments:** **Blouse variants first** (`3-Dart` → `4-Dart` → `Princess` → `Katori` → `Sabyasachi`, FO/BO, WP/WOP, modular sleeves/necks/collars/backdrops/patches).
> 5. **Formula Source:** Built-in standard Indian tailoring drafting engine + self-validation muslin protocol (no external master chart required to start).

---

## 1. Design Philosophy & Brand Identity

### 1.1 Product Personality: *Calm Drafting Atelier × Precision CAD Instrument*
Tailoring apps often look either cluttered/outdated (tiny clipped boxes, harsh maroon toolbars like Gen 1 references) or overly decorative like fashion magazines (low readability on a cutting table). **TailorMaster** merges:
- **Warm editorial calm** (drafting-paper neutrals, Royal Navy & Antique Gold accents, generous spacing — inspired by the modernized Gen 2 reference palette in [`unnamed.webp`](file:///a:/TailorMaster/references/unnamed.webp) and [`unnamed (5).webp`](file:///a:/TailorMaster/references/unnamed%20%285%29.webp)).
- **Surgical CAD precision** (monospaced tabular numerals for measurements, crisp color-coded line semantics, generous unclipped input fields, zero ambiguity between **Cut Line** and **Stitch Line**).
- **Shop-floor pragmatism** (usable one-handed beside a sewing machine, readable under warm boutique lights or bright daylight, zero-glare high-contrast Projector Mode, large ≥48dp touch targets).

### 1.2 Brand Identity
- **App Name:** `TailorMaster`
- **Tagline:** `Precision Pattern Studio`
- **Logo Mark Concept:** Clean minimalist monoline emblem combining a **tailor's French curve / chalk arc** and a subtle **diamond apex/crosshair** forming an abstract `TM` inside a softly rounded square (`22%` corner radius). Renders cleanly at 1024px app icon, 24px header mark, and monochrome PDF stamp.
- **Voice & Tone:** Direct, respectful, practical, zero jargon without a tooltip. Use authentic Indian tailoring terms users already know (`Cross Patti`, `Armhole`, `Apex / Dart Point`, `Hook Side`, `Side Seam`, `Asthar / Lining`, `FO / BO`, `WP / WOP`) with brief helper hints for beginners.

### 1.3 Core UX Principles (Non-Negotiable)
1. **Never Clip a Measurement:** Every numeric field displays up to `999.99` with unit suffix (`in` or `cm`) clearly visible at standard font scale and 1.3× accessibility scale.
2. **Never Confuse Cut Line vs Stitch Line:** Every screen, guide, PDF, and projector view uses the exact same universal line language and legend.
3. **Zero Hardware Required on Day 1:** A tailor with only a phone, measuring tape, and chalk gets full value immediately via the **Step-by-Step Marking Guide**.
4. **One Focus Per Screen on Phone, Side-by-Side Studio on Tablet:** Never force desktop split-panes onto a 6" phone.
5. **Single Source of Truth:** Changing a measurement, neck shape, sleeve, or `FO/BO` flag updates the **2D technical sketch**, **drafted pattern pieces**, **marking guide**, **PDF**, and **vector export** simultaneously.
6. **Warn Early, Never Lose Work:** Auto-save drafts locally on every committed change. Warn gently about unusual measurements (e.g., `Waist > Center Chest`) without blocking intentional custom fits.

---

## 2. Design System & Token Specification

### 2.1 Color System

#### Default Theme: `Royal Navy & Gold` (Light Drafting Paper)
| Token Name | Hex | Role / Usage | Contrast Check |
| --- | --- | --- | --- |
| `color.bg.canvas` | `#F7F5F0` | Main app background (warm drafting-paper off-white; reduces eye strain vs `#FFFFFF`) | — |
| `color.bg.surface` | `#FFFFFF` | Cards, bottom sheets, form fields, pattern paper area | — |
| `color.bg.surfaceMuted` | `#EFECE5` | Inactive tab wells, read-only derived fields, subtle chip fills | — |
| `color.bg.selectedTint` | `#EAEFF6` | Active card wash / selected measurement row highlight | — |
| `color.primary` | `#162A46` | Primary buttons, active navigation, top headings, active chips | `13.9:1` on `#FFFFFF` (AAA) |
| `color.primaryHover` | `#1F3A60` | Pressed/hover primary state | — |
| `color.accent` | `#B88A2E` | Subtle gold highlights, active indicators, PRO/calibrated badges, apex highlights | `3.1:1` graphics / use `#8C671C` (`5.1:1` AA) for text! |
| `color.accentSoft` | `#F7EED7` | Gold badge background, tip banner fill | — |
| `color.ink.primary` | `#141C2B` | Primary text, headings, measurement values | `16.4:1` on `#FFFFFF` |
| `color.ink.secondary` | `#4A5568` | Labels, captions, inactive icons | `7.1:1` on `#FFFFFF` (AAA) |
| `color.ink.muted` | `#64748B` | Placeholders, disabled helper labels, grid tick numbers | `4.6:1` on `#FFFFFF` (AA) |
| `color.border.subtle` | `#E2DDD3` | Card borders, dividers, inactive chip outlines | — |
| `color.border.strong` | `#162A46` | Selected style card outline (2dp), focused field border | — |
| `color.semantic.success` | `#0F766E` | Valid fit, calibration verified, saved toast, armhole match OK | `5.3:1` on `#FFFFFF` |
| `color.semantic.warning` | `#B45309` | Unusual measurement ratio, slight armhole ease warning | `4.9:1` on `#FFFFFF` |
| `color.semantic.error` | `#B91C1C` | Impossible geometry (e.g., neck > length), open-path error, destructive delete | `6.1:1` on `#FFFFFF` |
| `color.semantic.info` | `#1D4ED8` | Educational tips, step guide pointers, derived formula info | `6.6:1` on `#FFFFFF` |

#### Optional Studio Themes (Post-MVP Polish / Settings — Inspired by Gen 2 Reference)
| Theme | Primary | Accent | Canvas Tint |
| --- | --- | --- | --- |
| `Royal & Gold` *(default)* | `#162A46` | `#B88A2E` | `#F7F5F0` |
| `Atelier Crimson` *(homage to Gen 1)* | `#6E1F2E` | `#C99A49` | `#FAF6F5` |
| `Ocean Breeze` | `#0E4D64` | `#2AA198` | `#F2F8F8` |
| `Sage & Sand` | `#3A5A40` | `#A3B18A` | `#F6F5F0` |
| `Lavender Dream` | `#4A3566` | `#B5838D` | `#F7F4F9` |
| `Blush & Berry` | `#6D2E46` | `#D49AA3` | `#FBF5F6` |
| `Peach Fizz` | `#7C3F2C` | `#D98A5F` | `#FCF6F2` |

#### Projector High-Contrast Palettes (Mandatory for Phase 10)
| Mode | Canvas | Cut Line | Stitch Line | Darts/Apex | Labels/Grid | When to Use |
| --- | --- | --- | --- | --- | --- | --- |
| **Projector Dark** *(for light/pastel fabrics)* | `#000000` | `#FFFFFF` (3px) | `#00E5FF` (2px dashed) | `#FFD600` | `#94A3B8` | White, cream, yellow, light cotton/silk |
| **Projector Light** *(for dark/black fabrics)* | `#FFFFFF` | `#000000` (3px) | `#D9006C` (2px dashed) | `#0055FF` | `#64748B` | Black, maroon, navy, emerald fabrics |
| **Projector Neon Green** *(universal studio)* | `#000000` | `#39FF14` (3px) | `#FF3B9A` (2px dashed) | `#FFE600` | `#6EE7B7` | Medium-tone printed & floral fabrics |

### 2.2 CAD Line Language & Pattern Semantics (Universal Across Every Output)
| Layer / Element | Screen Style (Light) | Print PDF Style | HPGL `.plt` Pen | DXF Layer | Visual Cue & Label |
| --- | --- | --- | --- | --- | --- |
| **Cutting Line** | Solid `2.0dp` `#0F172A` | Solid `0.45mm` `#000000` | `SP1` | `CUT` | Outer perimeter — closed loop! |
| **Stitch / Seam Line** | Dashed `[6, 4]` `1.25dp` `#2F55D4` | Dashed `[3, 2]` `0.25mm` `#2F55D4` | `SP2` | `STITCH` | Inner true finished size line |
| **Seam Allowance Fill** | Subtle hatch or `6%` `#2F55D4` tint *(toggleable)* | Optional faint gray fill | None | `SEAM_INFO` | Clearly shows margin (`2.0"`, `0.5"`, etc.) |
| **Fold Line** | Long-dash-dot `[10,3,2,3]` `1.75dp` `#B91C1C` | Same `0.35mm` `#B91C1C` | `SP4` | `FOLD` | Marked `◄── ON FOLD (DO NOT CUT) ──►` |
| **Darts & Apex** | Solid `1.25dp` `#B45309` + filled `3.5dp` apex dot + crosshair | Solid `0.25mm` `#B45309` | `SP3` | `DART` | Legs + fold center + punch circle |
| **Notches** | Solid `1.5dp` `#0F172A` (`4mm` V-notch or T-tick inward) | `4mm` V-notch | `SP1` | `NOTCH` | Matches shoulder/armhole/sleeve center/side seams |
| **Grainline / Bias** | Double-headed arrow `1.0dp` `#0F766E` | Same `0.2mm` | `SP5` | `GRAIN` | `GRAINLINE ↕` or `45° BIAS ⤢` |
| **Construction Grid** | `0.5dp` `#E2E8F0` (minor) / `0.9dp` `#CBD5E1` (major) | Optional `0.1mm` `#D1D5DB` | None | `GRID` | Inches (`0.5"` minor, `1"`/`5"` major) or cm (`1cm`/`5cm`) |
| **Piece Title Block** | Semi-bold `12sp` `#141C2B` + meta `10sp` | `10pt` / `8pt` | `LB` label | `TEXT` | Piece name, Customer, Size, `CUT 1 ON FOLD` or `CUT 2`, Draft ID, Date |
| **Dimensions / Callouts** | Pill badge `#FFFFFF` w/ `#162A46` border & leader arrows | Crisp `7.5pt` arrow dims | None | `DIM` | Shown in Marking Guide & toggleable on Canvas/PDF |

### 2.3 Typography System
- **Primary UI Font:** `Plus Jakarta Sans` (clean, warm-modern, crisp Indian-English readability, generous x-height) — bundled offline in `assets/fonts/`. *(Fallback: system sans / Roboto / SF Pro).*
- **Numeric / CAD / Measurement Font:** `JetBrains Mono` OR `Plus Jakarta Sans` with **`FontFeature.tabularFigures()`** strictly enabled on **every** measurement field, ruler tick, dimension badge, page count, and coordinate callout so digits never jitter during live slider/input updates!

| Token | Size / Line-Height | Weight | Usage |
| --- | --- | --- | --- |
| `type.display` | `26sp / 32sp` | `700 Bold` | Onboarding titles, Home hero greeting |
| `type.h1` | `22sp / 28sp` | `700 Bold` | Screen titles, PDF cover title |
| `type.h2` | `18sp / 24sp` | `600 SemiBold` | Section headers, bottom sheet titles, piece name |
| `type.h3` | `15sp / 20sp` | `600 SemiBold` | Card titles, step titles, tab labels |
| `type.body` | `14sp / 20sp` | `400 Regular` | Body copy, marking instructions, warnings |
| `type.bodyStrong` | `14sp / 20sp` | `600 SemiBold` | Button labels, active filter chips, key values |
| `type.metric` | `18sp / 22sp` `tnum` | `600 SemiBold` | Measurement input text, ruler readout, fit badge |
| `type.label` | `12sp / 16sp` | `500 Medium` | Input field labels, metadata chips, legend text |
| `type.caption` | `11sp / 14sp` | `500 Medium` | Ruler numbers, badge codes (`FO`, `WP`, `CUT 2`) |

### 2.4 Spacing, Radii, Elevation & Motion Tokens
- **Spacing Scale (4dp base):** `4`, `8`, `12`, `16`, `20`, `24`, `32`, `40`, `48` dp.
  - Screen horizontal padding: `16dp` (phone), `24dp` (tablet).
  - Card internal padding: `16dp`.
  - Grid gutter between style cards: `12dp`.
- **Radii:**
  - Inputs & compact buttons: `10dp`
  - Cards & preview wells: `16dp`
  - Bottom sheets & modals: `24dp` (top corners)
  - Filter chips & pills: `999dp`
- **Elevation (Subtle, Neutral, Zero Colored Glows):**
  - `elev.0`: Flat bordered card (`1dp` `#E2DDD3`) — default for forms & catalog grid.
  - `elev.1`: Soft raised (`0 2px 8px rgba(20,28,43,0.06)`) — sticky bottom CTA bar, floating canvas controls.
  - `elev.2`: Modal / Sheet (`0 8px 24px rgba(20,28,43,0.12)`) — bottom sheets, keypad overlay, toast banners.
- **Motion & Haptics:**
  - `motion.fast` = `140ms` (`Curves.easeOutCubic`) — chip selection, toggle switches, tab indicator.
  - `motion.base` = `240ms` (`Curves.easeInOutCubic`) — step transitions, sketch swaps, sheet reveal.
  - `motion.canvas` = `320ms` (`Curves.easeOutQuart`) — zoom-to-piece focus, fit-to-screen animation.
  - Haptics: `HapticFeedback.selectionClick()` on size preset & style pick; `lightImpact()` on step complete / grid snap; `mediumImpact()` on calibration lock.
  - **Reduced Motion:** Respect `MediaQuery.disableAnimations` — switch to instant crossfades/cuts.

---

## 3. Responsive Layout System & Navigation Architecture

### 3.1 Breakpoints
| Class | Width | Device Examples | Studio Layout Strategy |
| --- | --- | --- | --- |
| **Compact** | `< 600dp` | Standard phones (portrait) | Bottom nav (4 tabs) + 5-step wizard with sticky bottom bar; bottom-sheet customizer on Pattern Canvas |
| **Medium** | `600–839dp` | Foldables, small tablets, phones landscape | 3-column catalog grid; side-by-side sketch + form where comfortable |
| **Expanded** | `840–1199dp` | 10"–11" Android/iPad tablets | Left navigation rail (72dp) + **Two-pane Studio** (left `380dp` controls, right live canvas/sketch) — matching Gen 2 reference flow! |
| **Large / Desktop** | `≥ 1200dp` | 13" tablets, Windows cutting stations | Full rail + wider `420dp` controls + CAD toolbar + wide Pattern Canvas / Nesting Sheet |

### 3.2 Primary Navigation (V1 — Clean & Lean)
**4 Top-Level Destinations** (Bottom Navigation Bar on Phone / Left Rail on Tablet):
1. **Home** (`Icons.home_outlined` / filled) — Quick start, recent drafts, continue editing, quick size chart
2. **Studio** (`Icons.architecture` / compass) — Opens/resumes the 5-step Blouse Pattern Studio wizard
3. **Drafts** (`Icons.folder_copy_outlined`) — Saved pattern library (search, filter, duplicate, export)
4. **Customers** (`Icons.people_outline`) — Customer directory & saved measurement profiles (Settings gear in AppBar top-right!)

*Why no cluttered 10-icon sidebar in V1?* Because V1 is strictly **Pattern-Drafting & Cutting Markings**! Future modules (`Boutique Billing`, `Inventory`, `Staff`, `Design Tools/Maggam`, `Analytics`) slot cleanly into the Navigation Rail / More tab in Post-V1 without cluttering V1.

---

## 4. Complete Information Architecture & User Flow

```mermaid
flowchart TD
    Launch["Splash / First-Run Onboarding"] --> Home["Home Dashboard"]
    Home -->|"New Blouse Pattern"| S1["Studio 1: Style Builder\n(Body + Sleeve + Neck + Backdrop)"]
    Home -->|"Resume Draft"| S5["Studio 5: Pattern Canvas"]
    Home -->|"From Customer"| S4["Studio 4: Measurements"]
    Customers["Customers Tab"] --> CustDetail["Customer Detail & Profiles"]
    CustDetail -->|"New Draft w/ Saved Measures"| S1
    Drafts["Drafts Library"] --> S5

    S1 --> S2["Studio 2: Technical Sketch\n& Color / Fabric Preview"]
    S2 --> S3["Studio 3: Customer Link\n(Skip / New / Existing)"]
    S3 --> S4
    S4 -->|"Get Pattern"| S5

    S5 -->|"Live Sheet"| Custom["Customization Controls\n(16+ Draft Parameters + Undo/Redo)"]
    Custom --> S5
    S5 --> OutHub["Output & Marking Hub"]

    OutHub --> O1["1. On-Screen Step-by-Step\nMarking Guide"]
    OutHub --> O2["2. Tiled A4 / A3 PDF\n(Calibration + Share)"]
    OutHub --> O3["3. Full-Scale A0 / 24'' Roll PDF"]
    OutHub --> O4["4. Projector Mode\n(4-Corner Calibration)"]
    OutHub --> O5["5. Plotter / Laser Export\n(.plt / .dxf / .svg)"]
```

---

## 5. Screen-by-Screen Design Blueprint

### 5.1 Screen 0 — Splash & First-Run Onboarding (2 Lightweight Cards)
- **Splash:** Navy `#162A46` field, crisp gold monogram centered, subtle fade into Home (≤800ms, never artificial delay).
- **Onboarding (shown once, skippable):**
  - **Step 1 — Pick Your Unit & Default Margin:** Toggle `Inches (in)` [default] vs `Centimeters (cm)`, default side seam (`1.5"` / `2.0"`), default fit (`Regular` / `Snug` / `Comfort`).
  - **Step 2 — How Do You Cut?:** Visual multi-select hint cards (`Chalk & Tape on Cloth`, `A4/A3 Printer`, `24" Plotter / Shop Print`, `Overhead Projector`) — highlights the user's preferred Output mode first in the Output Hub (all modes remain accessible!).
- **CTA:** `Start First Pattern →`

### 5.2 Screen 1 — Home Dashboard
```text
┌─────────────────────────────────────┐
│ [TM] TailorMaster            [⚙]    │
├─────────────────────────────────────┤
│  Create a new pattern               │
│ ┌─────────────────────────────────┐ │
│ │  ✂  New Blouse Pattern          │ │ ← Primary Navy hero card
│ │  3-Dart, 4-Dart, Princess,      │ │   w/ subtle gold curve line
│ │  Katori & Sabyasachi      [ → ] │ │
│ └─────────────────────────────────┘ │
│  [Churidar · Soon]  [Kids · Soon]   │ ← Disabled subtle teaser chips
│                                     │
│  Quick Actions                      │
│  ┌───────────┐ ┌───────────┐        │
│  │ Quick     │ │ Size      │        │
│  │ Size 28–46│ │ Chart Ref │        │
│  └───────────┘ └───────────┘        │
│                                     │
│  Recent Drafts          View all →  │
│  ┌─────────────────────────────────┐│
│  │ [mini svg] 3-Dart Boat Neck FO  ││
│  │ Priya · Size 36 · Updated 2h    ││
│  └─────────────────────────────────┘│
│  ┌─────────────────────────────────┐│
│  │ [mini svg] Princess Cut BO WP   ││
│  │ Walk-in · Size 40 · Yesterday   ││
│  └─────────────────────────────────┘│
├─────────────────────────────────────┤
│  Home    Studio    Drafts  Customers│
└─────────────────────────────────────┘
```
- **Empty State (first launch):** Shows a warm card: *"Try a sample Size 36 3-Dart Blouse to see live cutting markings in 10 seconds"* with 1-tap `Open Sample Draft` button!

### 5.3 Screen 2 — Studio Step 1: Garment & Style Builder
Replaces the cramped Gen 1 left rail with clean mobile-first layered navigation.
```text
┌─────────────────────────────────────┐
│ ←  New Blouse        Step 1 of 5    │
│ ━━●━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━ │ ← Progress bar
├─────────────────────────────────────┤
│ [ Blouse ✓ ] [ Churidar 🔒] [Kids🔒]│
│                                     │
│ Component Tabs (scrollable):        │
│ [Body*] [Sleeve] [F-Neck] [B-Neck]  │
│ [Backdrop] [Collar] [Patch]         │
│                                     │
│ Search: [ Search styles...     🎤 ] │
│ Filter: [All][3 Dart][4 Dart]       │
│         [Princess][Katori][Sabya..] │
│ Opening: ( FO ) ( BO )  Belt: (WP)(WOP)
│                                     │
│ ┌──────────┐ ┌──────────┐           │
│ │  [SVG] ✓ │ │  [SVG]   │           │
│ │ 3-Dart   │ │ 3-Dart   │           │
│ │ Basic FO │ │ Basic BO │           │
│ │ [3D][WP] │ │ [3D][WP] │           │
│ └──────────┘ └──────────┘           │
│ ┌──────────┐ ┌──────────┐           │
│ │  [SVG]   │ │  [SVG]   │           │
│ │ 3-Dart   │ │ 3-Dart   │           │
│ │ Boat FO  │ │ Close BO │           │
│ └──────────┘ └──────────┘           │
├─────────────────────────────────────┤
│ Mini Preview Pill: 3-Dart FO ·      │
│ Basic Sleeve · Round / Round        │
│                    [ Preview → ]    │
└─────────────────────────────────────┘
```
- **Tablet (`≥840dp`):** Shows the live Front/Back technical sketch permanently in the right pane as the user taps cards on the left!
- **Card Visual Rule:** Every card renders a **crisp monochrome navy vector line-art thumbnail** (exact same geometry engine!), highlighted with `2dp` `#162A46` border, `#EAEFF6` fill, and top-right `#0F766E` checkmark when selected.
- **Voice Search Mic:** Tapping mic filters style names by voice (e.g., `"boat neck"`, `"double puff"`, `"pot neck"`).
- **Compatibility Guard:** If a user picks `Boat Neck` body + `Deep Round Back`, gently note *"Boat neck front pairs best with boat/keyhole back — update or keep custom?"* instead of silently breaking shoulder reduction!
- **Component Badge Counts:** Shows `Total Items` cleanly right-aligned (e.g., `12 styles`, `18 sleeves`), never crowded.

### 5.4 Screen 3 — Studio Step 2: Live Technical Sketch & Fabric Preview
```text
┌─────────────────────────────────────┐
│ ←  Style Preview     Step 2 of 5    │
│ ━━━━━━●━━━━━━━━━━━━━━━━━━━━━━━━━━━━ │
├─────────────────────────────────────┤
│  3-Dart Basic FO · Basic Sleeve ·   │
│  Round F-Neck · U-Deep B-Neck       │ ← Tappable breadcrumb chips (jump back)
│                                     │
│  [ Both ] [ Front ] [ Back ]        │
│ ┌─────────────────────────────────┐ │
│ │                                 │ │
│ │      ╭───╮        ╭───╮         │ │
│ │    ╱─┤   ├─╲    ╱─┤   ├─╲       │ │ ← Crisp SVG sketch filled w/
│ │    ╲ │───│ ╱    ╲ │   │ ╱       │ │   solid color or clipped
│ │      ╰───╯        ╰───╯         │ │   uploaded fabric photo!
│ │                                 │ │
│ │     FRONT          BACK         │ │
│ │     ●  ○  (swipe to inspect)    │ │
│ └─────────────────────────────────┘ │
│                                     │
│  [ 🎨 Color ] [ 🧶 Fabric ] [ ✕ Clear]
│  ─────────────────────────────────  │
│  Swatch Row: [Sw1][Sw2][Sw3][+Camera]
│  Color Hue Bar: [═════════════════] │
│  Tint / Shade:  [═════▓═══════════] │
│  Scale Slider:  [──────●──────]     │ ← Tile scale of uploaded fabric photo
├─────────────────────────────────────┤
│ [ ← Edit Style ]  [ Next: Customer →]
└─────────────────────────────────────┘
```
- **Camera / Gallery Fabric Capture:** Let the user snap a photo of the customer's silk saree/border right in the shop, auto-crop square tile, pinch/slide scale inside the blouse outline!
- **Border / Piping Accent (V1.5 nice touch):** Option to preview contrast piping/border line color around neck & sleeve hem.

### 5.5 Screen 4 — Studio Step 3: Customer Selection (Lean for V1)
- **Top Segmented Control:** `Quick Draft (No Customer)` | `New Customer` | `Existing`
- **Quick Draft Mode:** Skips straight to Measurements with 1 tap (names draft e.g. `Blouse — Size 36 — 19 Dec`)! Zero friction when someone just wants to test a draft or cut for themselves.
- **New Customer Fields:** Auto-generated `Customer ID` (`TM-0001`), `Full Name *`, `Phone` (optional, quick WhatsApp label later), `Notes` (e.g., *"Prefers deep back, tight armhole"*).
- **Existing Customer Search:** Instant filter by name or phone; shows chip summary of last saved measurement set (`Size 38 · Last used 3 weeks ago`) with button `Use Last Measurements`.

### 5.6 Screen 5 — Studio Step 4: Smart Measurement Entry
**Solves the #1 flaw of Gen 1 (tiny clipped boxes, guessing which measurement means what).**
```text
┌─────────────────────────────────────┐
│ ←  Measurements      Step 4 of 5    │
│ ━━━━━━━━━━●━━━━━━━━━━━━━━━━━━━━━━━━ │
├─────────────────────────────────────┤
│  Preset Size: [ Size - 40  ▾ ]      │ ← 28..46 (fills all 13 fields)
│  Unit: ( in ✓ | cm )   [? Guide]    │
│                                     │
│ ┌─────────────────────────────────┐ │
│ │   [Interactive Body Diagram]    │ │ ← Highlights exact tape line
│ │   Showing: Front Dart Point     │ │   for currently focused field!
│ │   "High shoulder to bust apex"  │ │
│ └─────────────────────────────────┘ │
│                                     │
│  CORE MEASUREMENTS (2-col phone ok  │
│  because width >= 165dp per input!) │
│  ┌──────────────┐ ┌──────────────┐  │
│  │ Length       │ │ Upper Chest  │  │
│  │ 15.00    in  │ │ 40.00    in  │  │
│  └──────────────┘ └──────────────┘  │
│  ┌──────────────┐ ┌──────────────┐  │
│  │ Center Chest │ │ Waist Round  │  │
│  │ 40.00    in  │ │ 34.00    in  │  │
│  └──────────────┘ └──────────────┘  │
│  ┌──────────────┐ ┌──────────────┐  │
│  │ Full Shoulder│ │ Strap Width  │  │
│  │ 15.50    in  │ │ 2.50     in  │  │
│  └──────────────┘ └──────────────┘  │
│  ... (all 13 fields + conditional   │
│      extra fields for sleeve/neck)  │
│                                     │
│  ⚠ Warning (if any): Waist seems    │
│    close to Chest — double-check?   │
│                                     │
│  [ Clear ]  [ Save Profile ]        │
│  [ Trial Versions (1) ▾ ]           │
├─────────────────────────────────────┤
│ [ ← Back ]      [ Get Pattern ✦ → ] │
└─────────────────────────────────────┘
```
- **Custom Tailor Keypad (Docked on Focus):** Large digits `0–9`, `.`, `⌫`, **Quick Fraction Chips**: `[ .25 ] [ .50 ] [ .75 ]`, plus `[ Prev Field ] [ Next Field ]` so a tailor holding a tape taps through all 13 fields in ~25 seconds!
- **All 13 Core Fields** (full unclipped labels, zero truncation!):
  1. `Length` (Blouse ready length)
  2. `Upper Chest` (High bust above apex)
  3. `Center Chest` (Full bust at apex)
  4. `Waist Round` (Finished waist — renamed clearly from `Waist Loose`)
  5. `Full Shoulder` (Shoulder tip to tip across back)
  6. `Strap Width` (Finished shoulder strap — `Shoulder Width`)
  7. `Front Neck Depth` (High shoulder point to front neck)
  8. `Back Neck Depth` (High shoulder point to back neck)
  9. `Front Dart Point` (Apex length from high shoulder point)
  10. `Armhole Round` (Total armscye loop)
  11. `Sleeve Length` (Shoulder cap to sleeve hem)
  12. `Sleeve Round` (Hem opening circumference)
  13. `Middle Hand Round` (Bicep / upper-arm circumference — used for armhole check & longer sleeves!)
- **Dynamic Optional Fields (appear only when needed):**
  - *Elbow / 3/4th / Full Sleeve:* `Elbow Round`, `Wrist Round`
  - *Princess / Katori:* `Apex-to-Apex` (optional override; auto-computed as `CenterChest / 10` if blank)
  - *High Collar / Close Neck:* `Neck Round`
- **Trial Measurement History:** Every save can optionally be tagged `Initial`, `Trial 1`, `Final Fit` so the tailor never overwrites a working record.

### 5.7 Screen 6 — Studio Step 5: Drafted Pattern Canvas & Live Customization *(Hero Screen!)*
```text
┌─────────────────────────────────────┐
│ ←  3-Dart Basic BO · 40"  [Undo][Redo]
│                            [Layers] │
├─────────────────────────────────────┤
│  Fit Check: ✓ Armhole 18.0" ↔       │ ← Live compact status pill
│  Sleeve Cap 18.6" (+0.6" ease OK)   │   (turns amber if out of range!)
│ ┌──┬──────────────────────────────┐ │
│ │  │ 0    5    10   15   20  (in) │ │ ← Sticky top & left rulers
│ ├──┼──────────────────────────────┤ │
│ │40│    ╭──────────────╮          │ │
│ │35│  ╲╱   SLEEVE       ╲╱        │ │ ← Pinch-zoom (0.25×–8×),
│ │30│    ┌─┐                       │ │   pan, double-tap fit,
│ │25│  ──┘ └─────┐                 │ │   tap piece to focus!
│ │20│      •     │  FRONT          │ │
│ │15│  ┌─┐       │   ┌────┐        │ │
│ │10│  │ └───┬─┐ │   │PATTI│       │ │
│ │ 5│  │BACK │ │ │   │    │        │ │
│ │ 0│  └─────┴─┘ │   └────┘        │ │
│ └──┴──────────────────────────────┘ │
│  Legend: — Cut  -- Stitch  -.- Fold │
│  FABs: [Fit] [Dims] [Guide]         │
├─────────────────────────────────────┤
│ ▲ Customize Drafting (16 params)    │ ← Draggable Bottom Sheet!
│   (Peek / Half / Full height)       │
├─────────────────────────────────────┤
│ [ Marking Guide ]   [ Export / Cut →]
└─────────────────────────────────────┘
```
- **Interactive Canvas Features:**
  - Smooth 60fps `CustomPainter` driven by `InteractiveViewer` + sticky dynamic ruler margins (ruler ticks adapt smoothly: `0.25"`, `0.5"`, `1"`, `2"`, `5"` based on zoom level!).
  - **Tap any piece** (`Back`, `Front`, `Cross Patti`, `Sleeve`) → highlights that piece, shows floating quick card (`16.0" × 12.0" · CUT 1 ON FOLD`), with `Zoom Here` and `Mark Step-by-Step` actions.
  - **Layers Popover:** Toggle checkboxes for:
    - Cut Line *(locked ON in export)*
    - Stitch Line (`✓`)
    - Seam Allowance Shading (`✓`)
    - Darts & Apex (`✓`)
    - Notches & Grainlines (`✓`)
    - Grid (`✓`)
    - Dimension Arrows (`✓`)
    - Exclude Front / Back Seam Allowance *(replaces ambiguous `Front Without` / `Back Without` checkboxes with crystal-clear wording!)*
  - **Draggable Customization Bottom Sheet:** Grouped cleanly into 4 collapsible tabs so the user is never overwhelmed by 16 flat boxes:
    1. **Seams & Ease:** `Side Seam Allowance` (`2.0"`), `Hook / Placket Allowance` (`0"` BO / `0.5"` FO), `Top/Bottom Margin` (`0.5"`), `Shoulder Shape` (`Straight` / `Sloped 0.5"` / `Sloped 0.75"`), `Include Seam Allowance` (`Front` / `Back` toggles).
    2. **Neck & Shoulder:** `Front Neck Broad` (`3.5"`), `Back Neck Broad` (`3.5"`), `Deep-Neck Shoulder Reduction` *(auto read-only w/ optional manual override!)*, `Full Shoulder` *(read-only)*, `Effective Half Shoulder` *(read-only)*.
    3. **Darts & Bust:** `Front Dart Distance / Apex Offset` (`3.0"`–`4.0"`), `Main Dart Height` (`2.5"`), `Main Dart Half-Width` (`1.4"`), `Armhole Dart Intake` (`0.5"`), `Front Hook Side Rise` (`2.0"`).
    4. **Patti & Sleeve:** `Patti Hook Side Height` (`4.0"`), `Patti Stitch Side Height` (`1.5"` — clearly labeled as side-seam end height!), `Armhole Round` (`18.0"`), `Armhole Height` *(computed read-only)*, `Sleeve Cap Height / Arm Stitch Height` (`3.5"` + `Auto-Match Ease` button!).
  - **Auto-Reset:** `Reset to Formula Defaults` button with undo support!

### 5.8 Screen 7 — Output #1: On-Screen Step-by-Step Marking Guide *(Zero-Hardware Hero Feature!)*
Designed so **anyone with chalk, ruler, and tape** can transfer the exact drafted pattern straight onto brown paper or folded cloth!
```text
┌─────────────────────────────────────┐
│ ←  Marking Guide    [Back][Front].. │
│                     [Patti][Sleeve] │
├─────────────────────────────────────┤
│  Piece: BACK PART                   │
│  Cut 1 on FOLD · Fold placed at X=0 │
│ ┌─────────────────────────────────┐ │
│ │      [Focused Piece Diagram]    │ │ ← Current step's exact line/
│ │      (Step 3 edge highlighted   │ │   point pulses in Gold #B88A2E
│ │       in bold Gold w/ arrow!)   │ │   with bold dimension label!
│ │          ←── 5.75" ──→          │ │
│ └─────────────────────────────────┘ │
│  Step 3 of 8                 [✓ Done]
│ ┌─────────────────────────────────┐ │
│ │ Mark Shoulder Line              │ │
│ │ From top-left fold corner (A),  │ │
│ │ measure 5.75" RIGHT along the   │ │
│ │ top line and mark point (B).    │ │
│ │                                 │ │
│ │   Tip: Reduced by 2.0" from     │ │
│ │   7.75" half-shoulder for 10"   │ │
│ │   deep back neck to prevent     │ │
│ │   shoulder slipping.            │ │
│ └─────────────────────────────────┘ │
├─────────────────────────────────────┤
│ [ ← Prev Step ]      [ Next Step → ]│
└─────────────────────────────────────┘
```
- **Includes:** Fabric prep checklist (`Fold width needed`, `Grainline`, `Pin paper/cloth flat`), numbered landmark points `A, B, C, D...`, curve midpoint offsets (so drawing French curves by hand is foolproof!), **mark-done checklist** saved with the draft!
- **Toggle:** `Stitch + Margin Together` vs `Mark Net Stitch First, Then Add Allowance`.

### 5.9 Screen 8 — Output #2: True-Scale Tiled A4 / A3 PDF Export
```text
┌─────────────────────────────────────┐
│ ←  Print PDF (Tiled)                │
├─────────────────────────────────────┤
│  Paper Size:  ( A4 ✓ )  ( A3 )      │
│  Orientation: ( Auto ✓ ) (Port)(Land)
│  Overlap Margin: [ 10 mm / 0.4" ▾ ] │
│  Include: [✓] Grid  [✓] Stitch Line │
│           [✓] Darts [✓] Piece Info  │
│                                     │
│  Tile Map Preview (6 pages total):  │
│  ┌───────┬───────┬───────┐          │
│  │ R1C1  │ R1C2  │ R1C3  │          │ ← Shows exact pieces crossing
│  │ [Slv] │ [Slv] │       │          │   each sheet; skips blank pages!
│  ├───────┼───────┼───────┤          │
│  │ R2C1  │ R2C2  │ R2C3  │          │
│  │ [Frt] │ [Bck] │ [Pat] │          │
│  └───────┴───────┴───────┘          │
│                                     │
│  ⚠ IMPORTANT: Print at 100% /       │
│    "Actual Size" (NOT Fit to Page). │
│    Measure the 2"×2" / 5×5 cm test  │
│    square on Page 1 before cutting! │
├─────────────────────────────────────┤
│ [ Preview PDF ]  [ Save / Share → ] │
└─────────────────────────────────────┘
```
- **Blank-Tile Suppression:** Automatically omits empty white tiles to save paper and ink!
- **Assembly Marks:** Diamond registration targets at each corner intersection + row/column index (`R1C2 — Tape RIGHT edge to R1C3`) + small `1:12` mini assembly map on Page 1!
- **Share Sheet:** Direct share to WhatsApp, Gmail, Drive, or native Android/iOS printer dialog.

### 5.10 Screen 9 — Output #3: Full-Scale A0 / 24" Roll PDF (Print Shop)
- Width selector: `24" Roll (610mm)`, `36" Roll (914mm)`, `A0 (841×1189mm)`.
- Interactive **Auto-Nest** preview showing pieces packed tightly with minimal paper waste!
- Readout badges: `Estimated Sheet Length: 31.5"`, `Fabric Needed (36" width): 1.00 m`, `Fabric Needed (44" width): 0.85 m`.

### 5.11 Screen 10 — Output #4: Projector Cutting Mode
**Zero-paper direct-to-fabric projection.**
- **Sub-Screen 10A — Calibration Setup:**
  - Displays a crisp `20×15` cm (or `8"×6"`) glowing grid with **4 draggable corner handles** (`TL`, `TR`, `BR`, `BL`).
  - User projects onto a physical cutting mat (or marks 4 corners with a steel ruler!), drags the 4 corners via phone touch screen (with fine `±1px` / `±5px` D-pad nudgers!) until the projected grid lines align **1:1** with the physical mat!
  - Saves calibration under named presets (`"Cutting Table — Height 145cm"`, `"Shop Floor — Wall Mount"`).
- **Sub-Screen 10B — Live Projection Canvas:**
  - Pure chrome-free full-screen view (auto-hiding minimal floating pill toolbar after 3s idle!).
  - Palette switcher: `Dark (Light Cloth)` / `Light (Dark Cloth)` / `Neon Green (Prints)`.
  - Controls: `Mirror Flip` (for folded/reverse cloth!), `Rotate 90° / 180°`, `Drag Individual Piece`, `Line Thickness (1–5px)`, `Wake Lock ON`, `Verify Test Square Overlay`.
  - Tap corner badge to show/hide floating controls so stray touches on the table don't shift the scale! (**Scale Lock toggle!**)

### 5.12 Screen 11 — Output #5: Plotter & Vector Export (`.plt` / `.dxf` / `.svg`)
- Format tabs: `HPGL (.plt)` | `DXF-AAMA (.dxf)` | `SVG (.svg)`
- Settings:
  - Output units (`mm` / `inches`)
  - Paper roll width (`24"` / `36"` / `48"` / `Fit Content`)
  - Layer filter toggles (`CUT`, `STITCH`, `DART`, `NOTCH`, `GRAIN`, `TEXT`)
  - Curve flattening tolerance (`0.1mm` default / `0.05mm` ultra-smooth)
  - Pen mapping preview for `.plt` (`SP1` Cut, `SP2` Stitch, `SP3` Dart, `SP4` Fold)
- Preview summary before save: piece count, total cut path length (helps estimate laser/plotter time!), bounding box `W × H`, and file size.

### 5.13 Screen 12 & 13 — Drafts Library & Customers Directory
- **Drafts Library:** Card grid/list with mini vector thumbnail, garment tag (`3-Dart BO`), size chip (`40"`), customer name, last edited date, output badges (`PDF`, `Guide`). Search + filter chips by family + sort (`Newest`, `Customer`, `Size`). Swipe/menu actions: `Duplicate`, `Rename`, `Export PDF`, `Delete (Undo toast)`.
- **Customers Directory:** Alphabetical searchable list with avatar initial, phone, count of saved profiles & drafts. **Customer Detail** shows:
  - Profile card + quick `New Draft for [Name]` CTA
  - **Measurement Profiles** (e.g., *Regular Blouse*, *Deep Bridal Blouse*, *Trial 1 — Slightly Tighter Armhole*) with diff comparison view!
  - **Past Drafts** list with 1-tap `Re-Draft` or `Re-Export`.

### 5.14 Screen 14 — Settings & Preferences
- **Units & Drafting Defaults:** `Inches / Centimeters`, default `Side Seam`, default `Hook Seam`, default `Shoulder Shape`, Regional Fit Preset (`Standard Balanced`, `South Indian Snug`, `Mumbai Comfort`, `Custom`).
- **Appearance:** 7 studio themes, projector default palette, `Show Construction Grid by default`.
- **Hardware & Calibration:** Saved projector calibrations, default printer paper (`A4`/`A3`), default PDF overlap margin, test `Print Calibration Ruler Only` button!
- **Data & Safety:** `Export All Data (Backup .zip)`, `Restore from Backup`, `Storage Used`, `Reset Sample Data`.
- **Support & Legal:** *How to Measure* guide, *How to Tape Tiled PDFs*, *Muslin Test-Fit Checklist*, Open-Source Licenses, Privacy Policy, App Version.

---

## 6. Component Library Spec (Reusable Flutter Widgets)

| Component | Variants / States | Notes |
| --- | --- | --- |
| `TmButton` | `primary`, `secondary`, `ghost`, `danger`, `loading`, `disabled` | Min height `48dp`, radius `10dp`, crisp ink ripple |
| `TmMeasurementField` | `empty`, `focused`, `filled`, `readOnlyDerived`, `warning`, `error` | Full-width unclipped value + unit badge + focus glow + info icon |
| `TmTailorKeypad` | `inches`, `cm` | Docked 4×4 numeric pad + `.25`/`.50`/`.75` chips + Prev/Next traversal |
| `TmStyleCard` | `default`, `selected`, `disabledComingSoon` | `1:1.1` aspect, vector line-art thumbnail, badge chips (`FO`, `BO`, `WP`, `WOP`) |
| `TmFilterChipRow` | `singleSelect`, `multiSelect` | Horizontally scrollable with fade mask edges |
| `TmTechnicalSketch` | `frontOnly`, `backOnly`, `both`, `colorFill`, `fabricTexture` | Renders directly from vector style definition — never blurry raster PNGs! |
| `TmPatternCanvas` | `interactive`, `thumbnail`, `markingFocus`, `projector` | Single shared `PatternPainter` renderer configured by `RenderMode`! |
| `TmRulerBars` | `inches`, `cm` | Dynamic zoom-aware top & left sticky ruler tracks |
| `TmFitBadge` | `optimal` (green), `tight` (amber), `mismatch` (red) | Displays `Armhole vs Sleeve Cap` ease readout |
| `TmBodyGuideDiagram` | 13 highlight states (1 per blouse measurement) | Minimalist vector dress-form showing animated tape line for active input |
| `TmBottomSheet` | `peek`, `half`, `expanded` | Smooth drag handle, scrim option, scroll handoff |
| `TmBanner` | `info`, `warning`, `error`, `success` | Inline callout for validation, print-at-100% warning, calibration status |

---

## 7. Accessibility, Localization & Shop-Floor Ergonomics

- **Touch Targets:** Every tappable button, chip, icon, corner handle, and step button ≥ **`48×48dp`**.
- **Contrast:** Minimum `4.5:1` for body text, `3:1` for large text/CAD strokes (verified gold text uses `#8C671C`, never light `#C89B3C` on white!).
- **Font Scaling:** Support OS font scaling up to `1.3×` without overflowing buttons or clipping numbers (measurement fields wrap or scroll cleanly).
- **Screen Readers (`Semantics`):** Label every piece button, measurement input with unit (`"Full Shoulder, 15.5 inches"`), and validation banner.
- **Color-Blind Safety:** Never rely on color alone! Differentiate **Cut** (solid thick), **Stitch** (dashed), **Fold** (dash-dot + `FOLD` text), and **Dart** (triangles + apex dot) by **line style + text label**, not just hue.
- **Shop-Floor Mode:** Keep screen awake (`wakelock_plus`) while in **Marking Guide** or **Projector Mode** so a tailor with chalky hands never has to unlock the phone repeatedly!
- **Localization-Ready (`gen-l10n`):** Every string lives in ARB files from Day 1 (`app_en.arb`), keeping ~30% width headroom for future Telugu, Tamil, Hindi, Kannada, and Malayalam translations!

---

## 8. Self-Contained Design QA Checklist (Before Shipping Each Screen)
- [ ] Tested on **360×640 compact phone**, **390×844 standard phone**, **800×1280 10" tablet**, and **landscape split-pane**.
- [ ] Every measurement field displays `15.75 in` / `102.50 cm` cleanly with zero clipping or ellipsis.
- [ ] Pattern legend visible whenever Cut & Stitch lines appear together.
- [ ] Empty, Loading, Error, and Validation Warning states implemented — no blank white screens.
- [ ] Projector Dark/Light/Neon palettes verified legible on real white, black, and patterned cloth.
- [ ] Tiled PDF Page 1 calibration square warning unmissable at a glance.
