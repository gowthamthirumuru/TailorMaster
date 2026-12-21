# Pliegues (Accordion Pleated)

- **Model ID:** `slv_pliegues_accordion`
- **Category:** Sleeve Styles
- **Group:** Pleated, Cuffed & Tailored
- **Origin:** Market
- **Architecture Tier:** `T1`
- **Current Engine Status:** New (from TailorTrix ref)
- **Difficulty:** Advanced
- **Tags:** `Designer`, `Bridal`, `Reception`

## Overview & Construction Mechanics
Dramatic **accordion/sunburst pleated full sleeve** (exact match to TailorTrix `Pliegues Sleeve` reference!): narrow smooth upper shoulder expanding into deep radial/vertical knife pleats (`2.2×–2.5×` fullness) gathered into tall crisp fitted cuff.

## Pattern Pieces Emitted / Modified
- Primary Sleeve piece (Cut 2 mirror pair; exceptions: `Sleeveless` emits armhole bias strip only, `One-Shoulder Drape` emits Cut 1 single side)
- Secondary Cuff / Band / Flounce / Pleat strip when required by formulas below

## Required Body Measurements
- `armholeRoundMm`, `sleeveLengthMm`, `sleeveRoundMm`, `middleHandRoundMm` (plus derived wrist/bicep control ratios & cap ease)

## Parametric Drafting Formulas
- `defaultLen = 20.5"; upperLen = 6.5"; pleatedPanelSpread = 2.4x; tallCuffH = 2.5"–3.0"`
- Cap ease target: `+0.5"–0.75"` for smooth set-in sleeves; `+1.5"–4.0"`+ when gathered/puffed
- Mirror armhole balance check: `|sleeveCapArc - (frontArmholeArc + backArmholeArc)| <= 0.75"` (relaxed for gathered puffs)

## Seam Allowances & Grainline
- Armhole cap join: `0.5"` (12.7 mm); Underarm side seam: `1.5"` (38.1 mm fitting allowance); Hem/Cuff: `0.5"`–`1.25"` (or rolled `0.25"` baby hem for flounces)
- Recommended Grain: **`0°`**

## ASTM Layers & Curve Specs
- ASTM L1 Cut Boundary, L4 Seam Line, L7 Grainline Arrow, L8 Crown Peak Notch (`single`), Front Armhole Pitch Notch (`double` / `single`), Gather/Pleat/Slit/Cutout markers, L14 Labels.

## Marking Guide Engine Strategy
- Draft cap box height first, plot S-curve cap dots via `curve_plotter` (`[0, 0.25, 0.5, 0.75, 1.0]`), add `45°` diagonal check for rounded bells/circles, and mark slash-and-spread / cuff fold lines explicitly.

## Compatibility Guards
- Compatible with all standard armhole blouses (`3-Dart`, `4-Dart`, `Princess`, `Shoulder Princess`, `Katori`, `Double Katori`, `Sabyasachi`, `Madrasi`, `Peplum`, `Jacket`).
- **Auto-disabled / adapted** on `Halter Choli` & `Tube / Strapless` (no set-in armhole) and `Single-Side only` on `One-Shoulder Asymmetric`.

## Phase 2 Visual Thumbnail Cue
- Sculptural vertical fan-pleated mid-sleeve billowing dramatically into a tall sharp structured wrist cuff.

## Phase 4 3D Representation Notes
- Render distinct shoulder cap curvature, gather crease normals (for puff/double puff/victorian/bishop), radial accordion fold ridges (for pliegues), or layered gravity-draped flounce mesh (for bell/umbrella/ruffle/cape).

## Reference Visuals
- [`references/demo_screenshots/02_sleeve_default_tab.png`](../../../../references/demo_screenshots/02_sleeve_default_tab.png)
- [`references/demo_screenshots/05_model_sleeve_victorius.png`](../../../../references/demo_screenshots/05_model_sleeve_victorius.png)
- [`references/demo_screenshots/06_model_sleeve_pliegues.png`](../../../../references/demo_screenshots/06_model_sleeve_pliegues.png)
- [`references/demo_screenshots/07_model_sleeve_double_puff.png`](../../../../references/demo_screenshots/07_model_sleeve_double_puff.png)
- [`references/market_research/sleeves/_screenshots/sewguide_bishop_sleeve.png`](../_screenshots/sewguide_bishop_sleeve.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/sleeves/_screenshots/sewguide_raglan_sleeve.png`](../_screenshots/sewguide_raglan_sleeve.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/sleeves/_screenshots/sewguide_set_in_short_sleeve.png`](../_screenshots/sewguide_set_in_short_sleeve.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/sleeves/_screenshots/sewguide_sleeve_overview_collage.png`](../_screenshots/sewguide_sleeve_overview_collage.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/sleeves/_screenshots/treasurie_flutter_sleeves.png`](../_screenshots/treasurie_flutter_sleeves.png) *(internal research only — do NOT bundle in APK)*
- [`references/market_research/sleeves/_screenshots/treasurie_types_of_sleeves_chart.png`](../_screenshots/treasurie_types_of_sleeves_chart.png) *(internal research only — do NOT bundle in APK)*
