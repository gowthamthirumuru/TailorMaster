# 3-Dart Basic Blouse

- **Model ID:** `bl_three_dart_basic`
- **Category:** Blouse Construction Families
- **Group:** Classic Darted
- **Origin:** Market
- **Architecture Tier:** `T1`
- **Current Engine Status:** Existing (BlouseFamily.threeDart)
- **Difficulty:** Beginner
- **Tags:** `Daily`, `Classic`, `South Indian`, `Padded-Friendly`, `FO/BO`, `WP/WOP`

## Overview & Silhouette Cue
Clean technical silhouette showing 3 crisp front dart lines (waist, hook-placket horizontal, armhole diagonal) plus horizontal underbust patti seam.

## Pattern Pieces Emitted
- Front Part (Cut 2 for FO / Cut 1 on fold for BO)
- Back Part (Cut 1 on fold for FO / Cut 2 for BO)
- Cross Patti / Belt Yoke (Cut 2 pairs or 1 on fold when WP)
- Sleeve (Cut 2 mirror pair)

## Required Body Measurements
- lengthMm, upperChestMm, centerChestMm, waistMm, fullShoulderMm, strapWidthMm, frontNeckDepthMm, backNeckDepthMm, frontDartPointMm, armholeRoundMm, sleeveLengthMm, sleeveRoundMm, middleHandRoundMm

## Parametric Drafting Formulas
- Quarter bust width: `QW = centerChestMm / 4 + ease` (standard 0.5" total ease for woven blouse)
- Armhole drop: `AH = armholeRoundMm / 2 - 0.5"` (auto-balanced against measured armhole curve)
- Main waist dart: centered at `frontDartDistance = centerChestMm / 10 + 0.5"`, apex at `(frontDartDistance, frontDartPointMm)`, total intake `2 * middleDartHalfWidth` (typically 2.0"–2.5" for 34–38" bust)
- Hook/CF dart: horizontal from CF edge at `frontDartPointMm`, length `frontDartDistance - 1.25"`, intake `0.5"–0.75"`
- Armhole dart: from front armhole curve midpoint toward apex, stopping `1.25"` short of apex, intake `0.5"`
- Cross Patti (`WP`): height = `lengthMm - frontDartPointMm + 0.5"`, bottom tapered by `0.5"` at side seam

## Seam Allowances, Grainline & Fabric Rules
- Side seam `1.5"` (38.1 mm) fitting allowance; neck/armhole/shoulder `0.375"–0.5"` (9.5–12.7 mm); bottom hem `0.5"` WP or `1.0"` WOP; hook placket `0.5"` (FO/BO). Grain: `0°` straight grain (`GrainType.straight`) on Back & Front.

## ASTM Layers & Cutout/Dart Specs
- ASTM L1 Cut Boundary, L4 Internal Seam Line, L7 Grainline & Dart Axes, L8 Apex Punch Hole & Notches, L14 Piece Text & Cut Qty.

## Marking Guide Engine Strategy
- Straight reference box first, then `curve_plotter` dots at `[0, 0.25, 0.5, 0.75, 1.0]` for armhole & neckline, `45°` corner diagonal check on armhole bend, then triangle dart legs meeting `1.0"–1.25"` shy of apex.

## Compatibility & Option Guards
- FO/BO: Yes. WP/WOP: Yes. Padded: Yes (use WP/WOP inner lining). Sleeves: All 42 compatible. Necks: All 48. Collars: All 18. Back Drops: All 34. Patches: All 26.

## Phase 2 Visual Thumbnail Cue
- Clean technical silhouette showing 3 crisp front dart lines (waist, hook-placket horizontal, armhole diagonal) plus horizontal underbust patti seam.

## Phase 4 3D Representation Notes
- Base sculpted torso mesh with sharp bust dart pleats, crisp flat waist band, and standard shoulder slope shader normals.

## Reference Visuals
- [`references/demo_screenshots/01_blouse_catalog_main.png`](../../../../references/demo_screenshots/01_blouse_catalog_main.png)
- [`references/market_research/blouses/_screenshots/sewguide_princess_cut_back_draft.png`](../_screenshots/sewguide_princess_cut_back_draft.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_princess_cut_finished.png`](../_screenshots/sewguide_princess_cut_finished.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_princess_cut_front_draft.png`](../_screenshots/sewguide_princess_cut_front_draft.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_sari_blouse_back_draft.png`](../_screenshots/sewguide_sari_blouse_back_draft.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_sari_blouse_fold_layout.png`](../_screenshots/sewguide_sari_blouse_fold_layout.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_sari_blouse_front_darts.png`](../_screenshots/sewguide_sari_blouse_front_darts.png) *(internal research only — do NOT bundle in APK)*
