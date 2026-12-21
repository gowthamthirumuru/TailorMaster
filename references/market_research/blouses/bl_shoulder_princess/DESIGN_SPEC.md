# Shoulder Princess Cut Blouse

- **Model ID:** `bl_shoulder_princess`
- **Category:** Blouse Construction Families
- **Group:** Paneled / Cup
- **Origin:** Market
- **Architecture Tier:** `T1`
- **Current Engine Status:** New (shoulder_princess_blouse.dart)
- **Difficulty:** Intermediate
- **Tags:** `Structured`, `Tailored`, `Modern`, `Padded-Friendly`, `Office`, `Collar-Ready`

## Overview & Silhouette Cue
Clean vertical-curved seam starting directly in the middle of the shoulder strap and flowing straight over the bust apex to the waist.

## Pattern Pieces Emitted
- Center Front Panel (shoulder to waist)
- Side Front Panel (shoulder to side seam)
- Back Part (plain or matching back princess)
- Sleeve (Cut 2)

## Required Body Measurements
- All 13 core `BlouseMeasurements`

## Parametric Drafting Formulas
- Princess seam originates at **shoulder seam midpoint**: `P_sh = (neckBroad + strapWidth * 0.5, shoulderY)`
- Smooth S-curve joins `P_sh` → bust apex `(frontDartDistance, frontDartPointMm)` → waist base `(frontDartDistance, waistY)`
- Upper shoulder dart `0.25"–0.5"` absorbed at `P_sh` for contoured chest flatness (eliminates neckline gaping)
- Lower waist dart `2.0"–2.5"` sculpted along side panel edge below apex with matching concave curve
- Equal arc-length invariant checked across Center & Side panels above and below apex separately

## Seam Allowances, Grainline & Fabric Rules
- Princess seam `0.5"`, side seam `1.5"`, neck/armhole `0.375"–0.5"`. Grain: `0°` straight on both panels.

## ASTM Layers & Cutout/Dart Specs
- ASTM L1, L4, L7, L8 (apex notch + upper shoulder control notch), L14.

## Marking Guide Engine Strategy
- Mark `P_sh` shoulder midpoint dot clearly, then plot upper shoulder-to-apex arc and lower apex-to-waist arc as two separate `curve_plotter` segments.

## Compatibility & Option Guards
- FO/BO: Yes. WP/WOP: Usually WOP (or WP). Padded: **Ideal**. Sleeves: All 42. Necks: All 48. Collars: **Best pairing**. Back Drops: All 34. Patches: Vertical spine/yoke.

## Phase 2 Visual Thumbnail Cue
- Clean vertical-curved seam starting directly in the middle of the shoulder strap and flowing straight over the bust apex to the waist.

## Phase 4 3D Representation Notes
- High-tailored structured silhouette highlighting crisp shoulder-to-waist paneling without horizontal seams.

## Reference Visuals
- [`references/market_research/blouses/_screenshots/sewguide_princess_cut_back_draft.png`](../_screenshots/sewguide_princess_cut_back_draft.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_princess_cut_finished.png`](../_screenshots/sewguide_princess_cut_finished.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_princess_cut_front_draft.png`](../_screenshots/sewguide_princess_cut_front_draft.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_sari_blouse_back_draft.png`](../_screenshots/sewguide_sari_blouse_back_draft.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_sari_blouse_fold_layout.png`](../_screenshots/sewguide_sari_blouse_fold_layout.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_sari_blouse_front_darts.png`](../_screenshots/sewguide_sari_blouse_front_darts.png) *(internal research only — do NOT bundle in APK)*
