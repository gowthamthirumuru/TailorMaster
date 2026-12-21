# Sweetheart Neck

- **Model ID:** `nck_sweetheart`
- **Category:** Front & Back Necklines
- **Group:** Sweetheart & Romantic
- **Origin:** Market
- **Architecture Tier:** `T1`
- **Current Engine Status:** Existing (BasicNeckStyle.sweetheart)
- **Difficulty:** Intermediate
- **Placement:** Front & Back
- **Tags:** `Bridal`, `Romantic`, `Padded-Friendly`

## Overview & Silhouette Cue
Classic romantic double-arched heart-top neckline accentuating center collarbone.

## Required Body Measurements & Bounds
- `fullShoulderMm`, `strapWidthMm`, `frontNeckDepthMm`, `backNeckDepthMm`
- Standard Depth Range: **F: 6.5"–8.0" · B: 8.5"–10.5"**
- Neck Half-Width Rule: **2.5"–3.25"**

## Parametric Drafting Formulas
- Mirrored arched cubic Bezier lobes dipping sharply inward to central heart cleft (`CF depth = D`, lobe crest `0.8 * D`).
- Minimum remaining shoulder strap invariant: `strapWidthMm >= 1.0"` (except halter/off-shoulder overrides)

## Seam Allowances & Grainline
- Neckline finish allowance: `0.375"` (9.5 mm) for bias piping/facing/bagged lining; add **`0.25"` stay-tape line** on bias/deep-plunge curves
- Inherits parent bodice grain (`0°` straight or `45°` cross-cut bias)

## ASTM Layers & Curve Specs
- ASTM L1 Cut Boundary, L4 Internal Stitch Line, L8 Clip/Corner Notches (critical for sharp V, square, scallop, and cusp points!), L14 Label.

## Marking Guide Engine Strategy
- Plot lobe peak, outer corner, and center cleft valley clearly using 7-dot `curve_plotter` guide.

## Compatibility Guards
- Placement: **Front & Back**.
- If `backNeckDepth >= 8.5"` or `width >= 3.25"`, auto-recommend `Dori + Latkan` or slight shoulder inward taper (`-0.25"`) to prevent shoulder slip.
- `Close/High/Jewel` require `BO` hook placket, `Keyhole`, or invisible side-zip for head clearance.

## Phase 2 Visual Thumbnail Cue
- Classic romantic double-arched heart-top neckline accentuating center collarbone.

## Phase 4 3D Representation Notes
- Clean inner neck-edge lip trim normal, sharp mitered vertices on angular/pot/cusped profiles, and smooth stay-flat chest hugging curve without clipping collarbones.

## Reference Visuals
- [`references/demo_screenshots/03_neck_default_tab.png`](../../../../references/demo_screenshots/03_neck_default_tab.png)
- [`references/demo_screenshots/09_front_neck_v_square_pentagon.png`](../../../../references/demo_screenshots/09_front_neck_v_square_pentagon.png)
- [`references/demo_screenshots/10_back_neck_model_necks.png`](../../../../references/demo_screenshots/10_back_neck_model_necks.png)
- [`references/demo_screenshots/11_back_neck_pot_neck_variations.png`](../../../../references/demo_screenshots/11_back_neck_pot_neck_variations.png)
- [`references/market_research/necks/_screenshots/sewguide_60_necklines_overview.png`](../_screenshots/sewguide_60_necklines_overview.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/necks/_screenshots/sewguide_boat_neck_bateau.png`](../_screenshots/sewguide_boat_neck_bateau.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/necks/_screenshots/sewguide_neck_depth_round_scoop_v.png`](../_screenshots/sewguide_neck_depth_round_scoop_v.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/necks/_screenshots/sewguide_neck_depth_square_sweetheart_boat.png`](../_screenshots/sewguide_neck_depth_square_sweetheart_boat.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/necks/_screenshots/sewguide_necklines_poster.png`](../_screenshots/sewguide_necklines_poster.png) *(internal research only — do NOT bundle in APK)*
