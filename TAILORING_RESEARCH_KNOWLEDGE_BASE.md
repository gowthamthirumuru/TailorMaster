# TailorMaster — Tailoring, Pattern-Drafting & CAD Knowledge Base

> **Purpose:** Consolidated domain research gathered from authoritative Indian vocational manuals (`BharatSkills / NIMI`), Indian blouse-drafting educators, international patternmaking principles (truing, walking, ease, FBA), and open-source apparel CAD standards (`FreeSewing`, `Seamly2D`, `ASTM D6673 / DXF-AAMA`). This document directly informs the math, UI guides, validation rules, and export formats of **TailorMaster**.
>
> **Companion Documents:**
> - [`PROJECT_UNDERSTANDING.md`](file:///a:/TailorMaster/PROJECT_UNDERSTANDING.md) — Reference video & screenshot audit
> - [`DESIGN_PLAN.md`](file:///a:/TailorMaster/DESIGN_PLAN.md) — UI, UX, design tokens & CAD visual system
> - [`IMPLEMENTATION_PLAN.md`](file:///a:/TailorMaster/IMPLEMENTATION_PLAN.md) — Code architecture, formulas & Phase 0–12 build plan
>
> **Last Updated:** 2026-12-19

---

## 1. End-to-End Pipeline: From Customer Measurement → Cloth Marking → Easy Stitching

```mermaid
flowchart LR
    A["1. Measure\n(Body vs Old Blouse\n+ Bra/Padding Note)"] --> B["2. Apply Ease\n(Add Ease ONLY for\nRaw Body Measures!)"]
    B --> C["3. Draft Net Stitch\nLines First\n(True Darts & Curves)"]
    C --> D["4. Walk & True Seams\n(Match Armhole↔Cap,\nPrincess, Patti Lengths)"]
    D --> E["5. Add Seam Allowances\n+ Notches + Drill Holes\n+ Grain / 45° Bias"]
    E --> F["6. Prep & Fold Cloth\n(Pre-Shrink Asthar,\nAlign Selvage/Border)"]
    F --> G["7. Chalk Mark & Cut\n(Cut Lining First →\nTrace Main Fabric)"]
    G --> H["8. Easy-Stitch Aids\n(Staystitch, Parallel Side\nMargins, Snips, Flat Sleeve)"]
```

---

## 2. Taking Measurements Correctly (Body vs Old Stitched Blouse)

**Critical software distinction** found across Indian tailoring guides (`mayinindia.com`, `silai.app`, `frq.in`, `studio113.in`, `peelidori.com`):

### 2.1 Mode A — Direct Body Measurements *(Ease MUST be added by software!)*
- **Innerwear rule:** Always wear the **exact bra** planned for the saree. Padded vs non-padded changes bust apex, shoulder slope, and circumference (`+0.5"` extra bust room needed if adding molded padded cups inside!).
- **Tape tension:** Flat & snug — never digging in, never loose; measure bust on a **normal exhale**, tape level across the back (check in mirror).
- **Key measurements & purpose:**
  - `Full Length`: High-shoulder point (base of neck) straight down to desired hem.
  - `Upper Chest` *(High Bust)*: Horizontally under armpits **above** bust mounds — determines skeletal frame, shoulder width, and prevents deep/boat neck gaping!
  - `Center Chest` *(Full Bust)*: Fullest point across bust apex.
  - `Underbust / Waist`: Snug right below bust where lower blouse band sits.
  - `Full Shoulder`: Across upper back from bone edge to bone edge.
  - `Apex-to-Apex` *(Point-to-Point)*: Horizontal gap between bust tips (anchors front dart/katori centers).
  - `Shoulder-to-Apex` *(Front Dart Point)*: High-shoulder point down to bust apex.
  - `Armhole Round`: Snug loop around shoulder joint/armpit (arm slightly lifted).
  - `Front / Back Neck Depth`: Vertically (or diagonally — **ask explicitly** in app!) from high-shoulder point to neck curve.
  - `Sleeve Length & Round`: Shoulder joint to hem + opening circumference (+ `Middle Hand / Bicep` for comfort).

### 2.2 Mode B — Measuring a Well-Fitting Old Stitched Blouse *(NO extra ease added!)*
> **Massive App Opportunity:** Many Indian customers hand over a favorite old blouse instead of getting measured! Adding a `"Measure Source: Body | Stitched Blouse"` toggle prevents double-adding ease.

Lay flat, smooth wrinkles, measure **finished** seams (ignore warped/stretched cotton!):
- `Bust Width` (armpit seam to armpit seam) × **2** = Finished Bust
- `Waist Width` (bottom hem corner to corner) × **2** = Finished Waist
- `Shoulder` = Straight across back seam-to-seam
- `Length` = High shoulder seam straight down to hem
- `Neck Depth` = Vertical drop from shoulder midpoint down to curve bottom
- `Sleeve Length & Hem` = Shoulder seam to sleeve edge; flat sleeve opening × **2**

### 2.3 Ease Allowance Standards (Body Measurements Only!)
| Zone | Indian Fitted Saree Blouse Ease (Total Round) | Why |
| --- | --- | --- |
| **Bust (Center Chest)** | **`+1.5"` to `+2.0"`** (`+0.5"` more if adding padded cups!) | Breathing & arm expansion; *zero ease* chokes! |
| **Upper Chest** | **`+0.5"`** | Keeps upper chest & deep necklines flat against skin |
| **Underbust / Waist** | **`0"` to `+0.5"`** (up to `+1.0"` comfort) | Anchors blouse below bust without digging when seated |
| **Armhole / Sleeve Round** | **`+1.0"` to `+1.5"`** | Prevents pinching and blouse riding up when raising arms |

*Regional Note:* **South Indian (*Ravike*)** silhouettes typically run closer to minimal/snug ease for heavy Kanjeevaram drape support; **North Indian / modern lehenga cholis** range from ultra-snug party fit to relaxed ease.

---

## 3. Core Drafting Calculations & Proportional Formulas

### 3.1 Deep-Neck Shoulder Reduction (`Kandha Girna` Prevention!)
When back neck goes deep (`9"–11"`), upper-back structural anchor vanishes. Using `Full Shoulder / 2` lets straps slide down the arms!

| Bust Size | Actual Full Shoulder | Reduced Deep-Neck Half-Shoulder (`9–11"` Back) | Max Top Neck Width (`Gala`) | Armhole Depth Guide |
| --- | ---: | ---: | ---: | ---: |
| **28–30** | `13.0–13.5"` | **`4.75–5.00"`** | **`2.00"`** | `5.00–5.25"` |
| **32–34** | `14.0–14.5"` | **`5.00–5.25"`** | **`2.00–2.125"`** | `5.50–5.75"` |
| **36–38** | `15.0–15.5"` | **`5.25–5.50"`** | **`2.25"`** | `6.00–6.25"` |
| **40–42** | `16.0–16.5"` | **`5.75–6.00"`** | **`2.25–2.50"`** | `6.50–6.75"` |
| **44–46** | `17.0+"` | **`6.25–6.50"`** | **`2.50"`** | `7.00"` |

- **Top Neck Width Formula (Deep Neck):** `Bust / 12` to `Bust / 10`, **capped at `2.0"–2.5"`** at shoulder edge (can flare wider **lower down** into Matka/Round/Pot shape, NOT at the top strap!).
- **Shoulder Reduction by Back Neck Depth:**
  - `High / Close / Collar (0–3")`: subtract `0"` (keep true `Full Shoulder / 2`)
  - `Boat Neck (3.5–4.5")`: subtract `0.25"` (wide glamorous shoulder line!)
  - `4"–6"` depth: subtract `0.5"`
  - `7"–9"` depth: subtract `0.75"–1.25"`
  - `10"–12"+` depth: subtract `1.25"–2.0"` *(verify against `Upper Chest` so strap remains ≥ `2.0"`–`2.5"` wide!)*
- **Shoulder Slope:** Drop outer armhole tip **`0.5"`** downward toward armhole so strap hugs natural shoulder angle instead of pushing outward.
- **Hollow-Back Anti-Gape Dart:** For arched/hollow backs with deep back open, pinch a small **`0.5"`** dart along upper center-back neck edge before attaching hook/eye patti!
- **Deep-Back Hardware Check:** When `backNeckDepth > 9.5"`, suggest a **back Dori (tie-string)** or **hidden bra-strap snap loops** inside shoulder seams.

### 3.2 High Bust vs Full Bust (Cup Delta — FBA vs Indian Multi-Dart / Katori)
- **`cupDelta = FullBust - UpperChest`**
  - `1"` ≈ B cup; `2"` ≈ C cup; `3"+` ≈ D/DD+ cup.
- **Western FBA method:** Pick block size from **High Bust** (locks shoulder/armhole/neck), then **slash & spread** vertically/horizontally around bust apex, concentrating extra volume into **1 large dart** (per half-front: `intake = excess / 2`) and automatically adding **vertical front length** so front hem doesn't ride up!
- **Indian Multi-Dart method (3-Dart / 4-Dart):** Distributes the same bust volume smoothly across **3 or 4 smaller darts** pointing toward apex (Main Bottom, Armhole, Center-Front/Hook Side, optional 4th Side-Waist Dart!). Smaller individual wedges = smoother cup with zero pointy tips!
- **Heavy Bust Solution (`cupDelta >= 3"`):** Recommend **Katori (Single or Double)** or **Princess Cut**, which converts bulky wedges into sculpted 3D curved seams!

### 3.3 Single & Double Katori Cup Formulas
- **Raw Katori Box Width (base draft):** `Chest / 6` *(typical ready reference: `32→4.5"`, `34→5.0"`, `36→5.5"`, `38→6.0"`, `40→6.5"`)*; height `5.0"–5.5"` from neck intersection down.
- **CRITICAL — Expand on Separate Paper (Never Cut Raw Template!):**
  - Keep neck & top join edges exact (`+0.25"–0.375"` seam allowance).
  - **Extend BOTH lower-left & lower-right sides outward `+1.0"` to `+1.25"`**!
  - At bottom center, drop dart point **`2.5"–3.0"` height**, width **`1.25"` each side (`2.5"` total)** — stitching folds the bowl into a 3D cup!
- **Double Katori Conversion (Ideal for Sizes `38–46`):**
  1. Slice expanded Single Katori horizontally **`0.5"–0.75"` above vertical midpoint**.
  2. Close bottom dart on **Lower Katori** (converts dart into clean curved seam).
  3. Extend bottom edge of **Upper Katori** downward `0.75"–1.0"` for clean seam overlap/contouring.
  4. Add `0.25"–0.375"` seam allowance along both newly cut horizontal joining edges.
- **Golden Rule:** Always cut Katori cups on **45° Cross-Grain / Bias (*tirchi rekha*)** so the fabric stretches softly across the bust curve!

### 3.4 Armhole, Sleeve Cap Height, Ease & Walking Seams
- **Armhole Depth:** `Chest / 6 + ease` *(approx. `5.0"` for 28 up to `7.0"` for 46)*; always scoop **Front Armhole `0.5"–0.75"` deeper inward** than Back Armhole to eliminate armpit puffing!
- **Sleeve Cap Height:**
  - General block formula: `ArmholeDepth / 3` to `Chest / 4 - (1.0" to 1.5")` *(higher cap = tailored/less fabric under arm; lower cap = more arm-lift freedom like casual shirts!)*.
  - Indian short/elbow blouse typical range: `2.5"` (cap/short small sizes), `3.0"` (sizes 32–36), `3.5"` (sizes 36–42), `3.75"–4.0"` (sizes 44–46).
- **Sleeve Cap Ease (Crucial!):**
  - Western tailored jacket/dress sleeve: **`1.0"–1.5"`** (`2.5–3.8 cm`) longer than total bodice armhole curve.
  - **Fitted Indian cotton/silk blouse:** typically **`0.5"–0.75"`** total ease (tighter sleeve fabric, zero visible gathers at crown — concentrates ease softly around upper crown, **zero ease near underarm notches!**).
  - Knits / stretch / casual drop-shoulder: **`0.0"–0.5"`**.
- **Walking the Seams:** Roll sleeve **stitching line** against bodice **stitching line** (NOT cut edges!) matching:
  - Underarm seam intersection
  - **Single Notch = Front**, **Double Notch = Back**, **Center Notch = Shoulder Seam**
  - *Our CAD engine MUST enforce this mathematically via arc-length measurement along net stitch lines!*

### 3.5 Standard Grading Rules (Per `+2"` Chest Size Jump — Indian Sizing)
| Dimension | Full Garment Jump (`+2"` size) | Half/Quarter Pattern Shift |
| --- | ---: | ---: |
| **Chest / Full Bust** | `+2.00"` | `+0.50"` per quarter panel |
| **Waist** | `+1.50" to +2.00"` | `+0.375" to +0.50"` per quarter panel |
| **Full Shoulder (`Teera`)** | `+0.50"` | `+0.25"` per half-pattern |
| **Armhole Depth (`Mudda`)** | `+0.25" to +0.33"` | Drop chest line `+0.25"` |
| **Blouse Length** | `+0.50" to +0.75"` | Add at hem/waistline |
| **Neck Width & Depth** | `+0.25"` | `+0.125"` outward/downward *(re-check deep-neck cap!)* |

*(Odd sizes like 35, 37, 39 interpolate smoothly by half!)*

---

## 4. Truing, Seam Allowances & Cutting Mechanics for Easy Stitching

### 4.1 The 5 Golden Pattern-Making Rules (In-House Patterns / Industry Standard)
1. **Always Draft & True on NET STITCH LINES first** — NEVER calculate lengths along outer seam-allowance edges! Add seam allowances outward **last**.
2. **Dart Folding / "Roof Peak" Truing:** When a dart cuts across a seam edge, virtually **fold the dart closed**, draw a smooth straight/curved edge across the fold, then unfold. This creates the small triangular **"peak" / "roof"** extending slightly outward — without it, closing the dart pulls the edge short and leaves an ugly notch/dip!
3. **Underarm Perpendicularity:** Side-seam meets underarm curve smoothly (avoid sharp `V` points that pucker when opened!). Keep top `0.5"` near center-front/back fold lines **perpendicular (`90°`)** to the fold so necks/hems don't form a "beak" or dip when unfolded!
4. **Corner Mitering & Bulk Reduction:** On sharp corners (V-necks, collars, cuffs, deep hems), bevel/clip excess seam allowance diagonally (`45°`) inside the corner before turning right-side out.
5. **Notches & Drill Holes:** Place **1 notch = Front**, **2 notches = Back**, apex/dart tip = **drill hole or punch dot `0.5"–1.0"` inside point** (never punch outside dart tip).

### 4.2 Standard Indian Saree Blouse Seam Allowances
| Seam / Edge | Allowance | Tailoring Purpose |
| --- | ---: | --- |
| **Shoulder Seam** | **`0.50"`** (`1.25 cm`) | Stable; often double-stitched |
| **Neckline (Front & Back)** | **`0.25"–0.50"`** (`0.6–1.25 cm`) | Narrow `0.25"` lets curves turn flat for piping/facing |
| **Armhole (Scye)** | **`0.50"`** (`1.25 cm`) | Clean flat sleeve attachment |
| **Side Seams (Body & Sleeve)** | **`1.50"–2.00"`** (`3.8–5.0 cm`) | **Alteration reserve!** Draw 2–3 parallel let-out stitch lines! |
| **Katori / Princess Joining Curves** | **`0.25"–0.375"`** (`0.6–0.95 cm`) | Prevents bulky ripples on tight 3D curves |
| **Cross Patti / Yoke Joins** | **`0.50"`** (`1.25 cm`) | Crisp horizontal band attachment |
| **Hook & Eye Placket (`FO`/`BO`)** | **`0.50"`** (`+0.5"–0.75"` overlap) | Clean double-fold placket so skin doesn't peek between hooks! |
| **Bottom Hem** | **`0.50"`** (lined) / **`1.25"–1.50"`** (unlined fold) | Turn-under finish |

### 4.3 Straight Cut vs Cross Cut (`45° Bias`) & Cloth Prep
| Aspect | Straight Cut (`0°/90°` grain) | Cross Cut (`45°` True Bias / *Ureb*) |
| --- | --- | --- |
| **Stretch** | Rigid, zero stretch | Maximum natural diagonal stretch |
| **Fit** | Structured, crisp, holds shape for years | Molds tightly around bust curves, fewer armhole wrinkles |
| **Fabric Waste** | Economical (`0.80–1.00 m`) | Higher waste (`1.00–1.25 m`) |
| **Best Fabrics** | Cotton, linen, stiff brocade | Soft silk, satin, cotton-silk blends, Katori cups! |
| **Risk** | Restrictive if sizing is off | Can stretch/twist out of shape if staystitching skipped! |

**Cloth Cutting & Meterage Checklist:**
- **Standard Widths:** `36"` (tight on Size `42–44+`!) and `44"` (preferred for `40+` & elbow sleeves).
- **Meterage:** `0.80 m – 1.00 m` standard short-sleeve blouse; `1.10 m – 1.25 m` for elbow/full sleeves or sizes `42–46+` / cross-cut!
- **Lining (`Asthar`, e.g., 2×2 Rubia cotton):** **ALWAYS pre-shrink (wash & press)** before cutting! Cut **lining FIRST** on folded cloth, verify symmetry, then lay lining pieces onto main fabric (aligning saree **border** straight across sleeve hem & respecting **one-way motif direction**!).
- **Neck Bias Strip (*Cross Piece*):** Cut `1.25"–1.5"` wide strips at exact **`45°`** from scrap corners; join diagonally to match full neckline length!

### 4.4 Easy-Stitching Sequence (Great to Include in Marking Guide!)
1. **Staystitch** curved necklines & armholes immediately after cutting (prevents bias stretching!).
2. Attach **lining (`asthar`)** to main fabric along neckline & bottom; **snip small relief cuts** inside tight curves (stopping `1–2mm` before stitch line), flip right-side out & **press flat**.
3. Stitch **front darts** from wide base → sharp tip (**leave thread tails and tie hand-knot — DO NOT backstitch at apex**, prevents pointy pucker!).
4. Attach **Cross Patti / Yoke** enclosing raw dart bottoms cleanly.
5. Join **shoulders** (right sides together, **double-stitch** for strength).
6. Finish **neck piping / bias facing**.
7. Attach **sleeves using Flat Method** (match crown notch to shoulder seam, stitch outward left then right — **verify front scoop matches front armhole!**).
8. Stitch **side seams** with **2–3 parallel alteration lines** spaced `0.25"` apart inside the `1.5"–2.0"` margin!
9. Attach **Hook & Eye (`Kaj-Button`) patti** + finish waist hem.

---

## 5. South Indian vs North Indian Blouse Traditions
| Feature | South Indian (*Ravike*) | North Indian (*Choli / Designer*) |
| --- | --- | --- |
| **Fit Priority** | Snug, high-structure support for heavy Kanjeevaram/silk pallu | Aesthetic contour, wider styling variety (saree & lehenga) |
| **Shoulder & Armhole** | Narrower shoulders, deeper front scoop to prevent slip under heavy pallu | Wider/softer slopes depending on boat/sweetheart/halter cuts |
| **Sleeves** | Classic elbow or 3/4th showcasing wide silk borders | Short/cap, puff, net, sleeveless, or designer sleeves |
| **Typical Front Cuts** | 3-Dart / 4-Dart cross-cut or Madras cut with firm patti | Princess cut, Single/Double Katori, Sabyasachi yoke hybrids |
| **Closures** | Often Back Open (`BO`) or traditional Front Open (`FO`) | Often deep open back with decorative `dori` / `latkan` |

---

## 6. Fit Doctor: Symptom → Root Cause → Exact Numeric Pattern Fix
*(Can power an interactive **"Fix My Fit"** assistant in TailorMaster!)*

| Visible Defect | Root Cause | Exact Adjustment in `TailorMaster` |
| --- | --- | --- |
| **Tight diagonal lines from armpit to bust** | Chest / armhole too tight | Increase `Upper Chest` / `Center Chest` `+0.5"–1.0"` OR let out side seam `+0.25"–0.5"` |
| **Loose pinchable folds at armhole** | Armhole too deep/wide or missing front scoop | Reduce `Armhole Height` `0.25"–0.5"`, deepen front armhole scoop to `0.65"–0.75"` |
| **Bunching/strangling right under armpit** | Armhole cut too high | Increase `Armhole Height` `+0.25"–0.5"` (scoop lower) |
| **Shoulders sliding off arms** | Half-shoulder too wide or neck top too broad for deep back | Reduce `Effective Half Shoulder` `0.25"–0.5"`, cap top `Neck Width` ≤ `2.25"`, check `0.5"` shoulder slope, suggest back `dori` |
| **Front hem riding up (midriff shows)** | Missing front vertical length over bust apex (`cupDiff`) | Increase `Front Length` / `extraFrontLen` `+0.5"–1.0"` + deepen main dart (`FBA`) |
| **Neckline gaping away from chest** | Neck cut too wide or bias edge stretched during sewing | Narrow `Front/Back Neck Broad` `0.25"–0.5"`, add `0.5"` upper-neck dart, remind user to **staystitch**! |
| **Sleeve puckers on top of shoulder** | Too much sleeve cap ease or mismatched notches | Lower `Sleeve Cap Ease` toward `0.5"` or verify `arcLen(cap)` vs `armhole` |
| **Blouse pulls upward when lifting arms** | Sleeve cap too high OR armhole too tight | Lower `Sleeve Cap Height` `0.25"–0.5"` & widen `bicep` `+0.5"` |
| **Pointy dart tips ("cone shape")** | Dart ends directly on apex or backstitched at tip | End dart legs `0.75"–1.25"` back from apex dot; tie thread tails by hand |

---

## 7. Digital Pattern Representation & Open-Source CAD Standards

### 7.1 Lessons from **FreeSewing (`@freesewing/core`)**
- **Parametric-First Paradigm:** Pattern is a pure function `f(measurements, options) -> Parts`.
- **Clean Object Hierarchy:**
  - `Point (x, y)` — relative geometric construction + Bézier control points (`cp1`, `cp2`).
  - `Path` — chained `.move()`, `.line()`, `.curve()` with semantic flags (`seam`, `cut`), exact arc-length, intersection, and splitting helpers.
  - `Part` — independent modular garment piece (reusable sleeve/collar/pocket across garment families!).
  - `Snippet` — reusable point-anchored vector symbols (notches, drill holes, grainline arrows, buttons, logos).
  - `Store` — shared computed key-value bus so independent parts stay decoupled (e.g., bodice writes `armholeLength` & `neckLength`; sleeve & collar read them!).
- **Takeaway for `TailorMaster`:** Mirror this exact design in Dart `pattern_core`! Our `DraftingContext` acts as FreeSewing's `Store` + `AnchorPoint` map!

### 7.2 Lessons from **Seamly2D / Valentina**
- **Decouple Body Data from Pattern Rules:**
  - `.vit` = individual customer measurement table (our `measurement_profiles` table!).
  - `.vst` = standard multi-size grading table (our `standard_blouse_sizes.dart`!).
  - `.val` = declarative parametric recipe (XML history of dependencies!).
- **3-Mode Pipeline Architecture:**
  1. **Draw Mode** → Construct net points, lines, curves, darts on true stitch line.
  2. **Detail Mode** → Extract closed piece loops, add per-edge seam allowances (mitering/squaring corners), notches, grainlines, piece labels.
  3. **Layout Mode** → Nest pieces onto virtual fabric width (`36"`, `44"`, `60"`, or `24"` plotter roll).
- **Takeaway for `TailorMaster`:** Follow this exact 3-stage pipeline strictly inside `packages/pattern_core`!

### 7.3 **ASTM D6673 / DXF-AAMA** Industry Layer Standard
Upgrade our `dxf_exporter.dart` to use **official ASTM D6673 numeric layer names** so exported `.dxf` files open natively in **Gerber, Lectra, Optitex, CLO3D, Browzwear, LightBurn, and AutoCAD** without remapping!

| ASTM Layer # | Official Feature | TailorMaster Mapping |
| :---: | --- | --- |
| **`1`** | **Piece Boundary (Cut Line + Piece Text)** | Outer closed `CUT` perimeter polyline |
| **`4`** | **Notches** | V-notch / slit-notch alignment ticks (`≤4mm`) |
| **`7`** | **Grainline** | Double-headed `GRAINLINE` / `45° BIAS` line |
| **`8`** | **Internal Lines** | Fold lines, dart legs, pleat guides, placement boxes |
| **`11`** | **Internal Cutouts** | Backdrops (`Diamond`, `A-Cut`, `Wing`, `Pot Neck` inner holes!) |
| **`13`** | **Drill Holes** | Bust apex punch dot, dart-end punch circles |
| **`14`** | **Sew Lines** | Inner true `STITCH` seam contour |

*(Keep human-readable alias notes in our SVG export `<g id="layer-1-cut">` etc. so both humans and CAD apps love our output!)*

---

## 8. 10 High-Impact Upgrades to Fold Into TailorMaster (Directly From This Research!)

1. **`Measure Source` Toggle:** **`Body Measurements` (auto-adds ease)** vs **`Stitched Old Blouse` (zero extra ease!)** — prevents the #1 real-world ruining mistake!
2. **`Padded Cups (+0.5")` Toggle** in measurement/customization step — auto-expands bust ease & smooths apex dome!
3. **`Straight Cut` vs `Cross Cut (45° Bias)` Selector** — rotates front/katori grainline `45°` and dynamically recalculates fabric meterage (`0.85m → 1.15m`)!
4. **Dart Folding ("Roof Peak") Truing Algorithm** — mathematically fold each dart closed in `pattern_core`, blend the outer seam curve, and generate the proper outward peak on every cut perimeter!
5. **Back-to-Front Armhole Perpendicularity & 90° Fold Rule** — guarantee tangent horizontal entry at `X = 0` fold lines so necks/hems never form a sharp "beak"!
6. **Deep-Back Hardware Tips** — when `backNeckDepth > 9.5"`, automatically display tip: *"Add back dori or hidden bra-strap snap loops."*
7. **Easy-Stitching Tips Inside Marking Guide** — include `Staystitch curve`, `Relief snips`, `Tie dart apex by hand (no backstitch!)`, `Flat sleeve method`, and `2–3 parallel alteration stitch lines inside side seam`!
8. **Border & Pre-Shrink `Asthar` Reminder** — inside Fabric Layout / Marking Guide, remind user to **pre-shrink 2×2 Rubia lining**, cut lining first, and align saree border straight on sleeve hem!
9. **Official ASTM D6673 Layer Numbers (`1, 4, 7, 8, 11, 13, 14`)** in `dxf_exporter.dart` for instant industrial CAD compatibility!
10. **Future `"Fit Doctor"` Screen** — user taps symptom (e.g., *"Armhole bunching"*, *"Shoulder slipping"*, *"Front riding up"*), app automatically adjusts the draft's exact parameters and bumps `Trial 2` revision!

---

## 9. Authoritative Resources & Further Reading Index
- **Official Indian Vocational Curriculum:** [BharatSkills — DGT / NIMI (Dress Making & Sewing Technology)](https://bharatskills.gov.in) — Free official CTS/CITS theory & practical PDFs for Indian saree blouse, choli-cut, salwar, and kids drafting.
- **Open-Source Parametric Pattern Engine:** [FreeSewing Developer Docs](https://freesewing.dev) — `Point`, `Path`, `Part`, `Snippet`, `Store` architecture & parametric drafting best practices.
- **Open-Source CAD Desktop Suite:** [Seamly2D Documentation](https://seamly.io) — `.vit` / `.vst` / `.val` decoupling, Draw → Detail → Layout modes, variables & notch rules.
- **Apparel CAD Data Standard:** ASTM D6673 / DXF-AAMA layer guide ([Dorthe Hansen CAD reference](https://dorthehansen.com)).
- **Indian Blouse Drafting & Deep-Neck Charts:** `radhikatutorials.in` (deep-neck shoulder reduction & Katori expansion), `textilelearner.net` (blouse/katori construction & lining), `mayinindia.com` (seam allowances, body vs stitched blouse ease), `sizehub.in` (blouse fit defects diagnosis), `villefashion.com` (border placement, grainline & asthar layout), `fashiondot.in` (Indian size grading rules).
- **Curve Mechanics, Sleeve Caps & Truing:** `dresspatternmaking.com` (sleeve cap height vs armhole, ease, seam walking), `inhousepatterns` / `thecreativecurator.com` / `fabrics-store.com` (dart folding, truing, notches, net-line-first workflow).
