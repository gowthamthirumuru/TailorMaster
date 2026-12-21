# 4-Dart Fitted Blouse

- **Model ID:** `bl_four_dart_fitted`
- **Category:** Blouse Construction Families
- **Group:** Classic Darted
- **Origin:** Market
- **Architecture Tier:** `T1`
- **Current Engine Status:** Existing (BlouseFamily.fourDart)
- **Difficulty:** Intermediate
- **Tags:** `Daily`, `Fitted`, `Tailored`, `Heavy Bust`, `FO/BO`, `WP/WOP`

## Overview & Silhouette Cue
Front bodice with clearly visible 4th diagonal/horizontal side-seam dart radiating from right side edge toward bust apex alongside the 3 classic darts.

## Pattern Pieces Emitted
- Front Part (4-dart contoured)
- Back Part (1 waist dart per side)
- Cross Patti (optional when WP)
- Sleeve (Cut 2 mirror pair)

## Required Body Measurements
- All 13 core `BlouseMeasurements` (`upperChestMm` vs `centerChestMm` spread drives 4th dart intake)

## Parametric Drafting Formulas
- Same base grid as `3-Dart Basic`, plus a 4th **side-seam bust dart** placed `1.5"–2.0"` below the underarm seam point
- Side dart intake: `D4 = clamp((centerChestMm - waistMm) * 0.08, 0.5", 1.25")` — transfers fullness from lower waist to cup contour without bloating the main waist dart
- Side seam length automatically extended vertically by `D4` so front & back side seams match accurately after sewing
- All 4 dart tips terminate on a radial ring `1.0"–1.25"` around the bust apex `(frontDartDistance, frontDartPointMm)`

## Seam Allowances, Grainline & Fabric Rules
- Side seam `1.5"` (38.1 mm), neck/armhole `0.5"`, hem `0.5"–1.0"`. Grain: `0°` straight or `45°` bias (`GrainType.bias`) for silk.

## ASTM Layers & Cutout/Dart Specs
- ASTM L1 Cut, L4 Seam, L7 Grainline & 4 Dart Axes, L8 Apex Punch & Side-Dart Alignment Notches, L14 Labels.

## Marking Guide Engine Strategy
- Mark 3 standard darts, then add horizontal side-seam dart guide with twin side notches verifying post-fold side length matches Back Part.

## Compatibility & Option Guards
- FO/BO: Yes. WP/WOP: Yes. Padded: Recommended without thick foam. Sleeves: All 42. Necks: All 48. Collars: All 18. Back Drops: All 34. Patches: All 26.

## Phase 2 Visual Thumbnail Cue
- Front bodice with clearly visible 4th diagonal/horizontal side-seam dart radiating from right side edge toward bust apex alongside the 3 classic darts.

## Phase 4 3D Representation Notes
- Tighter under-arm and ribcage vertex pinch capturing the flatter side-seam transition of a 4-dart bodice.

## Reference Visuals
- [`references/demo_screenshots/01_blouse_catalog_main.png`](../../../../references/demo_screenshots/01_blouse_catalog_main.png)
- [`references/market_research/blouses/_screenshots/sewguide_princess_cut_back_draft.png`](../_screenshots/sewguide_princess_cut_back_draft.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_princess_cut_finished.png`](../_screenshots/sewguide_princess_cut_finished.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_princess_cut_front_draft.png`](../_screenshots/sewguide_princess_cut_front_draft.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_sari_blouse_back_draft.png`](../_screenshots/sewguide_sari_blouse_back_draft.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_sari_blouse_fold_layout.png`](../_screenshots/sewguide_sari_blouse_fold_layout.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_sari_blouse_front_darts.png`](../_screenshots/sewguide_sari_blouse_front_darts.png) *(internal research only — do NOT bundle in APK)*
