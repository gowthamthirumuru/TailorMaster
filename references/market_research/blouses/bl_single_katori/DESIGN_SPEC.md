# Single Katori Blouse (45° Bias Cup)

- **Model ID:** `bl_single_katori`
- **Category:** Blouse Construction Families
- **Group:** Paneled / Cup
- **Origin:** Market
- **Architecture Tier:** `T1`
- **Current Engine Status:** Existing (BlouseFamily.katori)
- **Difficulty:** Advanced
- **Tags:** `Maharashtrian`, `Heavy Bust`, `Lift`, `Bias Cup`, `FO/BO`, `WP`

## Overview & Silhouette Cue
Distinct rounded teardrop central bust cup surrounded by curved outer side cradle seam and lower underbust belt.

## Pattern Pieces Emitted
- Katori Cup (Cut 2 on 45° bias)
- Side Cradle / Katori Side Part (Cut 2 straight grain)
- Cross Patti / Belt (Cut 2/4 or 1 on fold for BO)
- Back Part
- Sleeve (Cut 2)

## Required Body Measurements
- All 13 core `BlouseMeasurements` (`katoriWidth = centerChestMm / 6`)

## Parametric Drafting Formulas
- Base katori diameter: `K = centerChestMm / 6` (typical 5.5"–6.5" for 34–38" bust)
- Horizontal cup expansion: widen drafted cup base by `±1.5"` (`±38.1 mm`) symmetrically on CF and side cradle edges
- Lower center dip: drop center underbust vertex down `0.5"–0.75"` (`12.7–19 mm`) for spherical rounding
- Central cup dart: width `1.25"–1.5"` × height `1.5"–2.0"` (scaled smoothly by `bustDiff = centerChest - waist`)
- Side cradle `armholeSeam` stays zero-SA verified against Back armhole; sliced by `_sliceCurveByY`

## Seam Allowances, Grainline & Fabric Rules
- Katori cup seam `0.5"` (12.7 mm), side seam `1.5"`. Grain: **Cup `45°` Bias**, Cradle & Belt **`0°` Straight**.

## ASTM Layers & Cutout/Dart Specs
- ASTM L1, L4, L7 (`45° BIAS` on cup), L8 (cup-to-cradle join notches & center dart apex), L14.

## Marking Guide Engine Strategy
- Draft Side Cradle first, trace reference cup arc, then expand cup piece by `1.5"` each side with bottom V-dip check table.

## Compatibility & Option Guards
- FO/BO: Yes (FO classic). WP/WOP: Always WP (belt required). Padded: Optional thin cotton cup. Sleeves: Classic/Elbow/Puff. Necks: Round/Deep U/Paan/Pot. Collars: Not recommended. Back Drops: All 34. Patches: Contrast cup or border.

## Phase 2 Visual Thumbnail Cue
- Distinct rounded teardrop central bust cup surrounded by curved outer side cradle seam and lower underbust belt.

## Phase 4 3D Representation Notes
- Full hemispherical bust molding with visible curved cradle stitching wrapping smoothly from neckline down to belt.

## Reference Visuals
- [`references/market_research/blouses/_screenshots/sewguide_princess_cut_back_draft.png`](../_screenshots/sewguide_princess_cut_back_draft.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_princess_cut_finished.png`](../_screenshots/sewguide_princess_cut_finished.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_princess_cut_front_draft.png`](../_screenshots/sewguide_princess_cut_front_draft.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_sari_blouse_back_draft.png`](../_screenshots/sewguide_sari_blouse_back_draft.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_sari_blouse_fold_layout.png`](../_screenshots/sewguide_sari_blouse_fold_layout.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/blouses/_screenshots/sewguide_sari_blouse_front_darts.png`](../_screenshots/sewguide_sari_blouse_front_darts.png) *(internal research only — do NOT bundle in APK)*
