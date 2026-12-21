# Cross-Cut 3-Dart Blouse (45° Bias)

- **Model ID:** `bl_cross_cut_three_dart`
- **Category:** Blouse Construction Families
- **Group:** Classic Darted
- **Origin:** Market
- **Architecture Tier:** `T2`
- **Current Engine Status:** New (Modifier on threeDart)
- **Difficulty:** Intermediate
- **Tags:** `South Indian`, `Bias`, `Ureb`, `Body-Hugging`, `Cotton/Silk`, `FO/BO`, `WP/WOP`

## Overview & Silhouette Cue
3-dart front bodice overlaid with crisp translucent 45° diagonal grain weave hatching and `45° BIAS` badge.

## Pattern Pieces Emitted
- Front Part rotated 45° onto true bias grain (`ureb`)
- Back Part on 0° straight grain
- Cross Patti (straight grain for waist stabilization)
- Sleeve (0° straight grain)

## Required Body Measurements
- All 13 core `BlouseMeasurements` + fabric stretch factor (bias relaxation 3%–5%)

## Parametric Drafting Formulas
- Identical cutting contour to `3-Dart Basic`, with front grainline arrow rotated **`45°`** (`GrainType.bias`)
- Bias ease compensation: reduce main bust ease by `0.25"` (`-6.35 mm`) because true bias stretches smoothly over bust curve
- Lower hem rise stabilization: cross patti stays `0°` straight grain so waist does not sag
- Fabric nesting calculator reserves diagonal bounding box (`(W + H) / sqrt(2)`) — adds ~`10–15 cm` cloth requirement

## Seam Allowances, Grainline & Fabric Rules
- Side seam `1.5"` (38.1 mm), extra `0.25"` stabilization margin on neckline to prevent stretching during bias binding. Grain: Front **`45°` Bias**, Back/Patti/Sleeve **`0°` Straight**.

## ASTM Layers & Cutout/Dart Specs
- ASTM L1, L4, L7 (45° diagonal grainline arrow labeled `BIAS / UREB 45°`), L8 Notches, L14.

## Marking Guide Engine Strategy
- Explicitly instruct user to fold/align front template diagonally using a `45°` square diagonal check before chalking contour.

## Compatibility & Option Guards
- FO/BO: Yes. WP/WOP: Yes (WP recommended to anchor bias). Sleeves: All 42. Necks: Avoid overly wide boat without stay-tape. Collars: Avoid heavy stand collars without interfacing. Back Drops: All 34. Patches: Lightweight trims.

## Phase 2 Visual Thumbnail Cue
- 3-dart front bodice overlaid with crisp translucent 45° diagonal grain weave hatching and `45° BIAS` badge.

## Phase 4 3D Representation Notes
- Subtle anisotropic silk diagonal weave shading reflecting true bias drape across the bust.

## Reference Visuals
- [`references/market_research/blouses/_screenshots/sewguide_princess_cut_back_draft.png`](../_screenshots/sewguide_princess_cut_back_draft.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_princess_cut_finished.png`](../_screenshots/sewguide_princess_cut_finished.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_princess_cut_front_draft.png`](../_screenshots/sewguide_princess_cut_front_draft.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_sari_blouse_back_draft.png`](../_screenshots/sewguide_sari_blouse_back_draft.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_sari_blouse_fold_layout.png`](../_screenshots/sewguide_sari_blouse_fold_layout.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_sari_blouse_front_darts.png`](../_screenshots/sewguide_sari_blouse_front_darts.png) *(internal research only — do NOT bundle in APK)*
