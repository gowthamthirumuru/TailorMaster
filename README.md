# TailorMaster — Precision Pattern Studio

A mobile-first digital tailoring & automated pattern-drafting app (Flutter / Dart) that converts customer body measurements into true-scale garment cutting markings — starting with **blouse variants** (`3-Dart`, `4-Dart`, `Princess Cut`, `Katori`, `Sabyasachi`), then expanding to churidar, kurtis, kids' wear, and optional boutique tools.

## Master Blueprint Docs
- [`PROJECT_UNDERSTANDING.md`](PROJECT_UNDERSTANDING.md) — Reference video & screenshot audit (`references/`)
- [`DESIGN_PLAN.md`](DESIGN_PLAN.md) — Visual design system, CAD line semantics, wireframes & responsive specs
- [`IMPLEMENTATION_PLAN.md`](IMPLEMENTATION_PLAN.md) — Self-contained math formulas, architecture, DB schema, serializers & Phase 0–12 release plan
- [`TAILORING_RESEARCH_KNOWLEDGE_BASE.md`](TAILORING_RESEARCH_KNOWLEDGE_BASE.md) — Tailoring domain research, cloth marking/stitching guides & ASTM D6673 CAD standards

## Workspace Structure
```text
TailorMaster/
├── packages/pattern_core/   # Pure Dart parametric CAD & drafting engine (zero Flutter deps)
├── apps/tailormaster/       # Flutter mobile app (Android & iOS, phone-first + tablet-ready)
└── references/              # Reference media & 25 extracted 4K screenshots
```

## Quick Commands (Phase 0)
```bash
dart pub get
dart format --set-exit-if-changed packages/pattern_core apps/tailormaster/lib apps/tailormaster/test
dart analyze packages/pattern_core
dart test packages/pattern_core
flutter analyze apps/tailormaster
flutter test apps/tailormaster
```

## Current Phase
- **Phase 0 — Complete:** Git repo, Dart 3.9 pub workspace, `pattern_core` & `tailormaster` scaffolds, strict lints, core deps, offline fonts, starter branded shell, and GitHub Actions CI.
- **Phase 1 — Complete:** Pure Dart geometry kernel (`vec2`, `cubic_bezier`, `polygon_ops`, `offset_curve`, `solvers`, `homography`, `units`), canonical ASTM D6673-aligned Pattern IR, and measurement/geometry validators (`27/27` tests green).
- **Phase 2 — Complete:** Design tokens, 7 studio themes + 3 projector palettes, `gen-l10n`, responsive phone/tablet shell (`NavigationBar` ↔ `NavigationRail`), GoRouter, `AppSettings`, reusable `Tm*` widget library, Onboarding, Home Dashboard & Settings (`5/5` widget tests green, including `360×640` at `1.3×` text scale).
- **Phase 3 — Complete:** `3-Dart Basic Blouse` parametric drafting engine (`FO/BO` × `WP/WOP`), `Size 28–46` chart + odd interpolation, fit presets, `MeasureSource` (`body` vs `stitchedGarment`), `paddedCups`, `45° crossBias`, 6 base sleeves (with cap-ease solver), 8 neck shapes, and **76-draft sweep verified** (`36/36` `pattern_core` tests green!).
- **Phase 4 — Complete:** Offline Drift SQLite database (5 tables + immutable measurement snapshots), `TailorRepository`, `StudioSessionNotifier` (Undo/Redo + live `computedPatternProvider`), Smart Measurement Entry (`Size 28–46`, `Body` vs `Old Blouse`, `BodyDiagramGuide`, docked `TmTailorKeypad`), Customers Directory/Detail, Drafts Library, and live Home recent drafts (`9/9` Flutter tests green!).
- **Phase 5 — Complete:** Modular Blouse Style Builder (Step 1, live tablet split-pane sketch), parametric 2D `TechnicalSketchPainter` (`Front`/`Back`/`Both`, all sleeves/necks/FO/BO/WP/WOP), solid HSL color picker, 6 procedural Indian textile swatches, custom fabric photo upload & tile scale preview (Step 2) (`12/12` Flutter tests green!).
- **Phase 6 — Complete:** Hero interactive zoomable **Pattern Canvas** (`PatternPainter` rendering ASTM D6673 layers, dynamic zoom-aware inch/cm `RulerBar`s, tap-piece focus card, Layers popover, live `TmFitBadge`, draggable 4-tab `CustomizationPanel` for all 16+ parameters + Undo/Redo, tablet split-pane) (`14/14` Flutter tests green!).
- **Phase 7 — Complete:** **Output #1: Interactive Step-by-Step Marking Guide** (`generateMarkingSteps` & 9-step `kEasyStitchingChecklist` in `pattern_core`, `OutputHubScreen` listing all 5 sequential outputs, `MarkingGuideScreen` with focused `PatternPainter` highlights, piece tabs, `in`/`cm` toggle, `wakelock_plus` guard, persisted step progress in Drift `markingProgressJson`, and canvas CTAs) (`41/41` `pattern_core` + `18/18` Flutter tests green!).
- **Phase 8 — Complete *(MVP / Internal V1.0 Alpha!)*:** **Output #2: True-Scale Tiled A4 / A3 / Letter PDF** (`pdf_tile_planner` with auto Portrait/Landscape min-sheet optimizer & blank-tile suppression, `tiled_pdf_renderer` at exact `72/25.4 pt/mm` with Page 1 `2"×2"` + `5×5 cm` calibration squares & assembly map, corner registration crosses, `TiledPdfScreen` with interactive tile map, Print & Share via `printing` + `share_plus`, `ExportHistory` logging, and standalone **Print Calibration Ruler Only** in Settings) (`45/45` `pattern_core` + `23/23` Flutter tests green!).
- **Phase 9 — Complete:** **Full Blouse Catalog & Component Expansion** (all 5 blouse families live: `3-Dart Basic`, `4-Dart Fitted`, `Princess Cut` with `< 0.1 mm` matched curved seam length via binary-search lift, `Katori` with true `45°` cross-bias cup + cradle + belt, `Sabyasachi` with wide bridal belt yoke; `14` neck shapes; `10` sleeve styles incl. `Puff`, `Bell`, `Bishop`, `Angel`; auto `45°` `Bias Neck Strip`; shared `blouse_parts.dart`; full Marking Guide, Style Builder & `TechnicalSketchPainter` coverage; **70-draft sweep verified**) (`52/52` `pattern_core` + `24/24` Flutter tests green!).
- **Phase 10 — Complete *(All 5 Cutting Outputs Live!)*:**
  - **10A Fabric Nesting & Yardage Estimator** (`fabric_nester.dart`: `24"`, `A0`, `36"`, `44"`, `60"` rolls, straight-grain rotate guard, main/lining meterage & fill %).
  - **10B Output #3 — Roll PDF** (`roll_pdf_renderer.dart` + `RollPdfScreen` single-sheet continuous true-scale PDF with header calibration squares).
  - **10C Output #4 — Projector Cutting Mode** (`ProjectorScreen`: 4-corner `Homography3x3` keystone calibration, draggable handles + `±1 px` D-pad, Dark/Light/Neon palettes, mirror/rotate/scale-lock, wake-lock & wired HDMI help sheet).
  - **10D Output #5 — Plotter & Laser Vector Exports** (`svg_exporter.dart`, ASTM D6673 `dxf_exporter.dart` w/ layers `1/4/7/8/11/13/14`, HPGL `hpgl_exporter.dart` at `40 units/mm`, `VectorExportScreen`).
  - All 5 outputs marked **`READY`** in `OutputHubScreen` (`57/57` `pattern_core` + `28/28` Flutter tests green!).
- **Phase 11 — Complete *(Code Hardening Complete; Physical Muslin QA Checklist In-App)*:**
  - **Local `.zip` Backup & Atomic Restore** (`BackupService`: exports all 5 Drift tables with `manifest.json` + CRC32 checksum, validates strictly before mutating DB, rolls back atomically on error).
  - **In-App Guides & Muslin Fit-Validation Checklist** (`GuidesScreen` `/guides`: *How to Measure*, *How to Tape PDFs*, *Quick Fit Doctor*, and persisted sizes `30–46` + 7-point fit audit checklist).
  - **Settings & Privacy** (`SettingsScreen`: `.zip` export/restore, calibration ruler, Guides link, all 7 themes, offline-first privacy card).
  - **Golden & Accessibility QA** (byte-deterministic SVG/DXF/HPGL regressions across all 5 blouse families, `360×640 @ 1.3×` text-scale overflow fixes on `RollPdfScreen` & `GuidesScreen`, all 7 themes verified) (`62/62` `pattern_core` + `33/33` Flutter tests green!).
- **Sprint A — Complete *(P0 Audit Fixes `P0-01`–`P0-15`)*:** Expanded `fabric_nester` cut quantities, mirrored pairs, fold widths & overflow warnings; added `safeClamp` & deduped `three_dart_blouse` back/patti builders; rebuilt `Katori` shared-cradle seam match, `Sabyasachi` belt-subtracted upper bodice & `4-Dart` slanted side dart; fixed exact `pw.Positioned` calibration ruler PDF labels; added Projector `2"×2"`/`5×5 cm` calibration square, aligned homography handles & safe `Transform.rotate`; enforced `OutputDraftGate` across all 6 `/outputs/:draftId*` routes; invalidated stale post-restore providers; fixed `TmButton` loading contrast; made `restoreDraft` FK-safe with `ExportHistory` restore; added iOS camera/photo `Info.plist` descriptions + `TailorMaster` display name (`68/68` `pattern_core` + `39/39` Flutter tests green!).
- **Sprint B — Complete *(Core Geometry & Exporters `P1-01`–`P1-13`)*:** Fixed neckline `cut`/`stitch` clearance across all 14 neck styles, relative-to-`centerX` neck scaling (`keyhole`/`sweetheart`/`pan`/`matka`), armhole seam allowance & net-stitch sleeve cap solve, closed `stitchContour` across ALL pieces in all 5 blouse families, true Princess/Sabyasachi `waist/4` math (no `+2.60"` bloat), Back-vs-Front side-seam matching, full-circumference `45°` `bias_strip`, R12/AAMA DXF (`$MEASUREMENT`, `LTYPE`, `SEQEND` layer, independent `includeDrill`, Layer `1` text, T-ticks), non-clamped HPGL `.plt` with `LB` labels, XML-safe layered SVG with cutouts/drill/arrowheads/stitch stops/cut instructions, `ContourPath` gap detection + collinear self-intersection validator, single-sheet `pdf_tile_planner`, and Hartley-normalized `Homography3x3` with safe `c22=0` inverse (`79/79` `pattern_core` + `39/39` Flutter tests green!).
- **Next:** Audit **Sprint C** (`P1-14`–`P1-31` + `P1-A`–`P1-F` app leaks, backup hardening, `RulerBar`, painters, `PopScope`, `sharePositionOrigin`) → **Sprint D**, then **Phase 12 — Production Release & Store Readiness** (`P0-16` upload keystore & final `applicationId`, Play/App Store rollout). *(Before public launch: complete the hands-on muslin test garments & steel-ruler print check in `Guides → Muslin QA`.)*
