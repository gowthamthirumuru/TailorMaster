# Princess Cut Blouse (Armhole)

- **Model ID:** `bl_princess_armhole`
- **Category:** Blouse Construction Families
- **Group:** Paneled / Cup
- **Origin:** Market
- **Architecture Tier:** `T1`
- **Current Engine Status:** Existing (BlouseFamily.princess)
- **Difficulty:** Intermediate
- **Tags:** `Bridal`, `Party`, `Padded-Friendly`, `Seamless`, `FO/BO`, `WP/WOP`

## Overview & Silhouette Cue
Distinctive continuous curved vertical seam sweeping from armhole mid-curve smoothly over bust peak down to waist hem.

## Pattern Pieces Emitted
- Center Front Panel
- Side Front Panel (curved cup wing)
- Back Part
- Optional Cross Patti (WP)
- Sleeve (Cut 2)

## Required Body Measurements
- All 13 core `BlouseMeasurements`

## Parametric Drafting Formulas
- Splits front along smooth Bezier princess seam running from waist dart base `(frontDartDistance, waistY)` → bust apex → armhole midpoint `(ahX, ahY)`
- Dart fullness `middleDartHalfWidth * 2` removed gracefully from BOTH waist segment and armhole curve (`0.5"–1.0"` scoop between CF & side panel)
- Zero-SA stitch arc lengths of Center Front curve & Side Front curve enforced equal within `±1.5 mm`
- Seamless underbust shaping removes visible horizontal dart lines — ideal for heavy brocade/maggam & padded cups

## Seam Allowances, Grainline & Fabric Rules
- Princess joining seam `0.5"` (12.7 mm), side seam `1.5"`, neck/armhole `0.5"`. Grain: `0°` straight on Center Front; `0°` or slight bias on Side Front.

## ASTM Layers & Cutout/Dart Specs
- ASTM L1, L4, L7, L8 (apex notch + armhole curve match notch), L14.

## Marking Guide Engine Strategy
- Mark Center Front first with `curve_plotter` dots along princess curve; transfer apex & midpoint notches immediately to Side Front.

## Compatibility & Option Guards
- FO/BO: Yes. WP/WOP: Yes. Padded: **Ideal**. Sleeves: All 42. Necks: All 48. Collars: All 18. Back Drops: All 34. Patches: All 26.

## Phase 2 Visual Thumbnail Cue
- Distinctive continuous curved vertical seam sweeping from armhole mid-curve smoothly over bust peak down to waist hem.

## Phase 4 3D Representation Notes
- Smooth molded bust curvature with continuous piped/stitched princess seam contour wrapping toward the armhole.

## Reference Visuals
- [`references/demo_screenshots/18_3d_view_princess_cut.png`](../../../../references/demo_screenshots/18_3d_view_princess_cut.png)
- [`references/market_research/blouses/_screenshots/sewguide_princess_cut_back_draft.png`](../_screenshots/sewguide_princess_cut_back_draft.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_princess_cut_finished.png`](../_screenshots/sewguide_princess_cut_finished.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_princess_cut_front_draft.png`](../_screenshots/sewguide_princess_cut_front_draft.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_sari_blouse_back_draft.png`](../_screenshots/sewguide_sari_blouse_back_draft.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_sari_blouse_fold_layout.png`](../_screenshots/sewguide_sari_blouse_fold_layout.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_sari_blouse_front_darts.png`](../_screenshots/sewguide_sari_blouse_front_darts.png) *(internal research only — do NOT bundle in APK)*
