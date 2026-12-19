# TailorMaster — Master Implementation Plan (Phase 0 → Production Release)

> **Role of This Document:** Complete, step-by-step engineering blueprint to build, test, physically fit-validate, and ship **TailorMaster** V1 (**Pattern-Drafting & Cutting Markings — Blouse Variants First**) to **Google Play Store** and **Apple App Store** — with exact math formulas, Dart/Flutter architecture, database schemas, serializers, test gates, CI/CD, and Phase 0–12 execution checklists.
>
> **Companion Documents:**
> - [`PROJECT_UNDERSTANDING.md`](file:///a:/TailorMaster/PROJECT_UNDERSTANDING.md) — Reference audit & 25 extracted 4K screenshots
> - [`DESIGN_PLAN.md`](file:///a:/TailorMaster/DESIGN_PLAN.md) — Design tokens, CAD line semantics, wireframes, responsive layouts & component spec
> - [`TAILORING_RESEARCH_KNOWLEDGE_BASE.md`](file:///a:/TailorMaster/TAILORING_RESEARCH_KNOWLEDGE_BASE.md) — Tailoring domain research, cloth marking/stitching rules, Fit Doctor & ASTM D6673 CAD specs
>
> **Verified Local Environment (checked 2026-12-19):**
> - Flutter **`3.35.3`** (stable, `C:\flutter\bin\flutter.bat`)
> - Dart **`3.9.2`** (stable)
> - Git, Java, Android SDK (`%LOCALAPPDATA%\Android\Sdk`), `adb`, VS Code all present.
> - *Note:* iOS builds require macOS + Xcode (local Windows machine builds Android/Windows/Web; use Codemagic or GitHub Actions macOS runners for iOS TestFlight / App Store releases!).

---

## 1. Tech Stack & Dependency Selection

### 1.1 Why Flutter (Dart)?
| Requirement | Why Flutter Wins |
| --- | --- |
| Exact CAD vector canvas (`0.25"` zoomable grid, Bézier curves, rulers) | Impeller 60fps `CustomPainter` with zero bridge overhead |
| Single codebase for Phone + Tablet + Desktop (Plotter/Laser later!) | Android, iOS, Windows, Web from one Dart codebase |
| Pure testable drafting math core | `packages/pattern_core` runs headless via `dart test` in milliseconds |
| True-scale PDF export (`72 pt/in`) | Native Dart `pdf` package constructs vector PDF streams directly |
| Full-screen Projector Mode w/ perspective warp | `Matrix4` homography transform on `CustomPainter` + `wakelock_plus` |
| Offline-first reliability | `Drift` (typed SQLite) works with zero internet connection |

### 1.2 Pinned Package Stack
*(Verify latest compatible minor versions with `flutter pub add` during Phase 0; lock via `pubspec.lock`.)*

| Layer | Package | Purpose |
| --- | --- | --- |
| **State Management** | `flutter_riverpod` + `riverpod_annotation` | Compile-safe, testable reactive state; clean separation from UI |
| **Navigation** | `go_router` | Declarative deep-linkable routes for wizard, drafts, customers, projector |
| **Immutable Models** | `freezed_annotation` + `freezed` + `json_serializable` | Value equality, `copyWith`, undo/redo snapshots, JSON backup serialization |
| **Offline Database** | `drift` + `sqlite3_flutter_libs` + `path_provider` | Type-safe SQLite, migrations, FTS/filtering, reactive streams |
| **PDF & Printing** | `pdf` + `printing` | Exact physical-point vector PDF (tiled A4/A3, A0/roll, print dialog) |
| **Vector Preview** | `flutter_svg` | Monochrome thumbnails & technical sketch assets |
| **Share & Export** | `share_plus` + `file_picker` | WhatsApp / Drive / email sharing, `.plt`/`.dxf`/`.svg`/`.zip` save & backup restore |
| **Images (Fabric)** | `image_picker` + `image_cropper` | Capture customer fabric/saree photo & crop square tile |
| **Voice Search/Input** | `speech_to_text` | Optional voice search & hands-free measurement dictation |
| **Projector UX** | `wakelock_plus` + `screen_brightness` | Prevent sleep during Marking Guide & Projector cutting; boost brightness |
| **Preferences** | `shared_preferences` | Lightweight settings (unit, theme, onboarding flag, fit preset) |
| **Localization** | `flutter_localizations` + `intl` | `gen-l10n` ARB setup ready for regional Indian languages |
| **Backup Zip** | `archive` | Bundle DB export JSON + fabric swatches into portable `.zip` |
| **Diagnostics (Phase 11)** | `firebase_core` + `firebase_crashlytics` *(optional, opt-in)* | Release crash diagnostics without collecting personal measurements |
| **Linting & Tests** | `flutter_lints`, `mocktail`, `golden_toolkit` (or Flutter golden APIs) | Strict static analysis + visual regression tests |

*Rejected Alternatives:* React Native (JS bridge overhead on heavy interactive CAD paths + weaker Windows desktop parity for future plotter stations), Web-only PWA (poor external file/plotter handling, unreliable full-screen wake/brightness & offline print workflows on budget Android phones).

---

## 2. Repository & Clean Architecture Structure

Use a **Dart workspace / multi-package monorepo** so the **drafting math engine is 100% UI-independent** and reusable across mobile, tablet, desktop, or even a future CLI/server batch exporter.

```text
a:\TailorMaster\
├── references\                          # Original demo video, webps & 25 4K screenshots
├── PROJECT_UNDERSTANDING.md             # Discovery baseline
├── DESIGN_PLAN.md                       # Visual, UX & CAD annotation blueprint
├── IMPLEMENTATION_PLAN.md               # This file (master build plan)
├── pubspec.yaml                         # Workspace root (Dart 3.9 pub workspaces)
│
├── packages\
│   └── pattern_core\                    # PURE DART PACKAGE (zero Flutter imports!)
│       ├── pubspec.yaml
│       ├── lib\
│       │   ├── pattern_core.dart        # Public barrel export
│       │   ├── math\
│       │   │   ├── units.dart           # Exact mm <-> in <-> cm <-> pt <-> hpgl conversions
│       │   │   ├── vec2.dart            # 2D vector ops (dot, cross, norm, lerp, rotate)
│       │   │   ├── cubic_bezier.dart    # Eval, tangent, normal, De Casteljau split, arc-length (Gauss-Legendre)
│       │   │   ├── offset_curve.dart    # Parallel seam-allowance offset + miter/round join + self-intersect guard
│       │   │   ├── polygon_ops.dart     # Signed area, winding order, centroid, bbox, point-in-polygon
│       │   │   ├── homography.dart      # 4-point DLT 3x3 matrix solver for projector calibration
│       │   │   └── solvers.dart         # Bisection/binary search (armhole depth & sleeve cap ease solvers)
│       │   ├── ir\
│       │   │   ├── pattern_document.dart    # Canonical PatternDocument + metadata + fit diagnostics
│       │   │   ├── pattern_piece.dart       # PatternPiece (cut/stitch/fold/darts/notches/grain/anchors/text)
│       │   │   ├── contour_path.dart        # Closed/open path made of line & cubic segments
│       │   │   ├── annotations.dart         # DartAnnotation, NotchMark, Grainline, DimensionCallout
│       │   │   └── marking_step.dart        # Structured tailor chalk step IR
│       │   ├── data\
│       │   │   ├── standard_blouse_sizes.dart  # Size 28–46 table + linear odd-size interpolation
│       │   │   ├── fit_presets.dart            # Standard Balanced / South Snug / Mumbai Comfort
│       │   │   └── blouse_catalog_data.dart    # Declarative style metadata (58+ extensible definitions)
│       │   ├── drafting\
│       │   │   ├── drafting_engine.dart        # Registry dispatching template -> pieces + validator
│       │   │   ├── garment_template.dart       # Abstract interface for Blouse / future Churidar / Kids
│       │   │   ├── anchor_composer.dart        # Splices neck / collar / backdrop / sleeve onto body anchors
│       │   │   ├── blouse\
│       │   │   │   ├── blouse_inputs.dart          # 13+ body measurements + 16+ customization params
│       │   │   │   ├── blouse_helpers.dart         # Shoulder reduction, armhole solver, cross patti math
│       │   │   │   ├── three_dart_blouse.dart      # 3-Dart (FO/BO, WP/WOP)
│       │   │   │   ├── four_dart_blouse.dart       # 4-Dart Bombay/Madras cut
│       │   │   │   ├── princess_blouse.dart        # Princess Cut (FO/BO, WP/WOP) + seam-len matching
│       │   │   │   ├── katori_blouse.dart          # Single & Double Katori
│       │   │   │   └── sabyasachi_blouse.dart      # Designer sweetheart/V princess-yoke hybrid
│       │   │   ├── sleeves\
│       │   │   │   ├── sleeve_base.dart            # Basic, Short, Cap, Elbow, 3/4th, Full
│       │   │   │   └── sleeve_models.dart          # Slash-and-spread: Puff, Victorius, Pliegues, Umbrella, Angel, Phrill, Waterfall, Origami
│       │   │   ├── necks\
│       │   │   │   ├── neck_shapes.dart            # Round, V, Curved V, Square, Round Sq, Glass, Matka, Pan, Pentagon, 3-Point, Boat, Close
│       │   │   │   ├── model_back_necks.dart       # Pot Neck 1–6, keyhole, deep teardrop
│       │   │   │   ├── backdrops.dart              # Diamond, A-Cut, Wing (Model 15), Half-moon (Model 5)
│       │   │   │   ├── collars.dart                # Mandarin, shirt collar band
│       │   │   │   └── patches.dart                # Decorative overlay patch outlines
│       │   │   └── marking_guide_generator.dart    # Converts PatternPiece -> Step-by-step chalk steps
│       │   ├── nesting\
│       │   │   └── fabric_nester.dart          # Shelf/skyline packer (36"/44"/60"/roll) + meterage estimator
│       │   ├── validation\
│       │   │   ├── measurement_validator.dart  # Range/ratio warnings & blocking errors
│       │   │   └── geometry_validator.dart     # Closed loops, NaN check, armhole/cap ease, negative dims
│       │   └── export\
│       │       ├── svg_exporter.dart           # True-scale SVG w/ layer groups
│       │       ├── hpgl_exporter.dart          # .plt (40 units/mm, pen-per-layer, curve flattening)
│       │       ├── dxf_exporter.dart           # DXF R12 / AAMA layered vector file
│       │       └── pdf_tile_planner.dart       # Computes A4/A3/Roll tile grids + suppresses blank tiles
│       └── test\
│           ├── math\ ...
│           ├── blouse\ ...                     # Sweep tests across ALL sizes 28–46 & FO/BO/WP/WOP!
│           ├── export\ ...                     # SVG/HPGL/DXF round-trip parsers!
│           └── golden\ ...                     # Golden SVG snapshots for regression protection
│
└── apps\
    └── tailormaster\                    # FLUTTER APP
        ├── pubspec.yaml
        ├── l10n.yaml
        ├── assets\
        │   ├── fonts\                   # Plus Jakarta Sans + JetBrains Mono
        │   └── swatches\                # Built-in seamless fabric preview tiles
        ├── lib\
        │   ├── main.dart                # Entry + ProviderScope + error boundary
        │   ├── app.dart                 # MaterialApp.router + theme + l10n
        │   ├── core\
        │   │   ├── router\app_router.dart
        │   │   ├── theme\               # tokens.dart, studio_themes.dart, projector_palettes.dart
        │   │   ├── responsive\breakpoints.dart
        │   │   ├── utils\               # formatters.dart (in/cm tnum), haptics.dart, validators.dart
        │   │   └── widgets\             # TmButton, TmMeasurementField, TmTailorKeypad, TmBanner...
        │   ├── data\
        │   │   ├── db\                  # app_database.dart (Drift), tables.dart, migrations\
        │   │   ├── repositories\        # customer_repo, draft_repo, settings_repo, calibration_repo
        │   │   └── backup\backup_service.dart
        │   ├── features\
        │   │   ├── onboarding\
        │   │   ├── home\
        │   │   ├── studio\
        │   │   │   ├── state\studio_session_provider.dart   # Wizard state + Undo/Redo stack
        │   │   │   ├── step1_style_builder\
        │   │   │   ├── step2_sketch_preview\                # TechnicalSketchPainter + fabric clip shader
        │   │   │   ├── step3_customer_link\
        │   │   │   ├── step4_measurements\                  # BodyDiagramPainter + TmTailorKeypad
        │   │   │   └── step5_pattern_canvas\                # PatternPainter + Rulers + CustomizeSheet
        │   │   ├── outputs\
        │   │   │   ├── output_hub_screen.dart
        │   │   │   ├── marking_guide\                       # Step-by-step interactive piece view
        │   │   │   ├── tiled_pdf\                           # pdf_renderer.dart (package:pdf) + preview
        │   │   │   ├── roll_pdf\                            # A0 / 24" / 36" nested sheet
        │   │   │   ├── projector\                           # Homography calibration + projection mode
        │   │   │   └── vector_export\                       # PLT / DXF / SVG UI + save/share
        │   │   ├── drafts\
        │   │   ├── customers\
        │   │   └── settings\
        │   └── l10n\app_en.arb
        ├── test\                        # Unit + Widget tests
        └── integration_test\            # Full 5-step E2E flow tests
```

---

## 3. Complete Mathematical Drafting Specification (Self-Contained)

> **Why This Section Exists:** Because we do not have an external master tailor or printed chart yet, these equations are the complete, mathematically sound starting baseline combining **standard Indian tailoring drafting systems** with exact **reverse-engineered verification against [`24_pattern_pieces_and_customization.png`](file:///a:/TailorMaster/references/demo_screenshots/24_pattern_pieces_and_customization.png)** (`Size - 40`, `3-Dart BO`). Every constant lives inside `fit_presets.dart` so physical muslin fit-tests in Phase 11 can tune values cleanly in minutes.

### 3.1 Exact Unit Constants
```dart
const double kMmPerInch = 25.4;
const double kPtPerInch = 72.0;        // PDF standard
const double kHpglPerMm = 40.0;        // Standard HPGL (1016 units / inch)
const double kMmPerCm   = 10.0;
```
**Golden Rule:** ALL internal geometry in `pattern_core` is computed and stored in **millimeters (`double`)**. Inches (`val / 25.4`) and cm (`val / 10.0`) are conversion helpers at input/display boundaries only! *(Formulas below are written in inches for human tailoring readability — wrap constants with `inch(x) => x * 25.4` in code.)*

### 3.2 Standard Blouse Measurement Chart (`Size 28–46`, inches)
Even sizes listed below; **odd sizes (`29, 31, ..., 45`) are computed by exact linear midpoint interpolation** between adjacent even sizes.

| Size | Length | Upper Chest | Center Chest | Waist Round | Full Shoulder | Strap Width | Front Neck | Back Neck | Apex (`Dart Pt`) | Armhole Round | Sleeve Len | Sleeve Round | Bicep (`Mid Hand`) |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **28** | 12.5 | 28 | 28 | 23 | 13.00 | 2.25 | 6.00 | 8.50 | 8.50 | 14.50 | 6.0 | 10.0 | 10.5 |
| **30** | 13.0 | 30 | 30 | 25 | 13.50 | 2.25 | 6.25 | 9.00 | 8.75 | 15.00 | 6.0 | 10.5 | 11.0 |
| **32** | 13.5 | 32 | 32 | 26 | 14.00 | 2.25 | 6.50 | 9.00 | 9.00 | 15.50 | 6.5 | 11.0 | 11.5 |
| **34** | 13.5 | 34 | 34 | 28 | 14.25 | 2.50 | 6.75 | 9.50 | 9.25 | 16.00 | 6.5 | 11.5 | 12.0 |
| **36** | 14.0 | 36 | 36 | 30 | 14.50 | 2.50 | 7.00 | 9.50 | 9.50 | 16.50 | 7.0 | 12.0 | 12.5 |
| **38*** | 14.0 | 38 | 38 | 32 | 15.00 | 2.50 | 7.00 | 10.00 | 9.50 | 17.00 | 7.0 | 12.5 | 13.0 |
| **40*** | 15.0 | 40 | 40 | 34 | 15.50 | 2.50 | 7.00 | 10.00 | 10.00 | 18.00 | 7.0 | 12.5 | 13.5 |
| **42** | 15.5 | 42 | 42 | 36 | 16.00 | 2.75 | 7.25 | 10.50 | 10.50 | 18.50 | 7.5 | 13.0 | 14.0 |
| **44** | 16.0 | 44 | 44 | 38 | 16.50 | 2.75 | 7.50 | 10.50 | 10.75 | 19.25 | 7.5 | 13.5 | 14.5 |
| **46** | 16.5 | 46 | 46 | 40 | 17.00 | 3.00 | 7.75 | 11.00 | 11.00 | 20.00 | 8.0 | 14.0 | 15.0 |

*\*`Size 38` and `Size 40` rows match our extracted reference frames [`20_measurement_form_filled.png`](file:///a:/TailorMaster/references/demo_screenshots/20_measurement_form_filled.png) and [`22_measurement_size_40_filled.png`](file:///a:/TailorMaster/references/demo_screenshots/22_measurement_size_40_filled.png) directly!*

### 3.3 Shared Blouse Derived Formulas (`blouse_helpers.dart`)

1. **Cup Difference (Bust Fullness Adjustment):**
   - `cupDiff = max(0, centerChest - upperChest)` *(e.g. `0"` on standard chart; `2"` for heavy bust where `upper=38, center=40`)*
   - `extraFrontLen = clamp(cupDiff * 0.25, 0.0, 1.0)`
   - `extraDartIntake = clamp(cupDiff * 0.25, 0.0, 1.0)`

2. **Deep-Neck Shoulder Reduction (Prevents Shoulder Slipping!):**
   Piecewise-linear table based on `backNeckDepth` (overridden when Boat/Close/Collar neck selected):
   ```text
   backNeckDepth <= 3.0"  (High/Collar):  reduction = 0.00"
   backNeckDepth == 4.0"  (Boat Neck):    reduction = 0.25"   // Wide shoulder silhouette!
   backNeckDepth == 6.0":                 reduction = 0.75"
   backNeckDepth == 8.0":                 reduction = 1.25"
   backNeckDepth == 9.0":                 reduction = 1.60"
   backNeckDepth == 10.0":                reduction = 2.00"   // Size 40: 7.75 - 2.0 = 5.75" (ref match!)
   backNeckDepth >= 11.0":                reduction = 2.25"
   ```
   `effectiveHalfShoulder = clamp(fullShoulder / 2 - reduction, neckTopCutX + strapWidth + 0.5, fullShoulder / 2)`

3. **Shoulder Strap & Neck Width Split:**
   - `shoulderStrapCut = strapWidth + 0.5` *(accounts for `0.25"` neck-edge seam + `0.25"` sleeve-join seam)*
   - `neckTopX = max(2.0, effectiveHalfShoulder - shoulderStrapCut)` *(For `Size 40`: `5.75 - 3.0 = 2.75"` — ref match!)*
   - `backNeckBottomBroad = default 3.5"` (editable; `clamp(neckTopX + 0.5..1.0, 2.25, effectiveHalfShoulder - 1.5)` for classic Matka/Round deep U!)
   - `frontNeckBottomBroad = default 3.5"` (editable; slightly narrower `2.75"–3.25"` when front neck < 6.5")

4. **Armhole Height Iterative Solver (`solvers.dart`):**
   - Given `effectiveHalfShoulder`, `chestQuarter = upperChest / 4`, `targetArmholeRound`:
   - For candidate `h ∈ [4.25", 9.0"]`:
     - Construct Back Armhole cubic Bézier: `P0 = (halfSh, topStitchY - slope)`, `P1 = (halfSh, topStitchY - slope - 0.60*h)`, `P2 = (halfSh + 0.25*(chestQ - halfSh), topStitchY - h)`, `P3 = (chestQ, topStitchY - h)`.
     - Construct Front Armhole cubic Bézier (scooped **0.45"–0.55" inward** at lower half to prevent front-arm creasing!): `P0 = (halfSh, topStitchY - slope)`, `P1 = (halfSh - 0.50, topStitchY - slope - 0.62*h)`, `P2 = (halfSh + 0.15*(chestQ - halfSh), topStitchY - h)`, `P3 = (chestQ, topStitchY - h)`.
     - Compute exact `totalLen = arcLen(backArmhole) + arcLen(frontArmhole)` via 5-point Gauss-Legendre quadrature (together `back + front` forms the **entire loop** around one armscye!).
     - Binary search 24 steps until `|totalLen - targetArmholeRound| < 0.02"`.
   - **Verified Numeric Sanity Check (executed during planning):** With the baseline controls above, `Size 40` (`halfSh=5.75"`, `chestQ=10.0"`, `target=18.0"`) converges cleanly (`err < 0.0001"`) to **`armholeH = 6.52"`** (`back = 8.84"`, `front = 9.16"`), slightly deeper than the Gen 1 reference readout (`6.12"`). And petite `Size 28` (`halfSh=5.06"`, `chestQ=7.0"`, `target=14.5"`) solves deeper (`6.37"`) unless armhole-belly curvature (`P1`/`P2` weights) is rounder or `h` is bounded against standard chart height (`chest/6 + 0.5"`–`0.75"`). Therefore, store **`armholeBellyBack`/`armholeBellyFront` and `min/max armholeH` inside `fit_presets.dart`**, and enforce a soft `FitWarning` whenever solved `h` drifts `> 0.6"` from `chest / 6 + 0.75"`! Phase 11 muslin testing locks the final curve fullness.

5. **Bust Apex Coordinates:**
   - `apexY_fromTopStitch = frontDartPoint` *(e.g. `10.0"` on Size 40)*
   - `apexX_fromCenterFront = clamp(centerChest / 10.0, 2.75, 4.75)` *(Size 40 → `4.0"`, editable via `Front Dart Distance`)*

### 3.4 Variant 1 — `3-Dart Basic Blouse` (`three_dart_blouse.dart`)
Coordinate convention per piece: local origin `(0, 0)` at bottom-left, `+X` right (from center fold/hook toward side seam), `+Y` upward (from hem toward shoulder).

#### Piece 1: `BACK` (`CUT 1 ON FOLD` if `FO`; `CUT 2` if `BO` with `hookSeam = 0.5"`)
- `topMargin = 0.5"`, `botMargin = 0.5"`, `sideSeam = 2.0"` (editable), `placket = isBackOpen ? hookSeam : 0.0`
- `totalH = length + topMargin + botMargin` *(Size 40: `16.0"`)*
- `topStitchY = totalH - topMargin` (`15.5"`), `botStitchY = botMargin` (`0.5"`)
- `armholeY = topStitchY - armholeH` *(Size 40: `15.5 - 6.12 + 0.5` offset; align exact `totalH - armholeH = 9.88"` for cut/seam reference)*
- `chestStitchX = upperChest / 4 + placket` (`10.0"` for `FO` fold, `10.5"` if `BO` w/ `0.5"` placket)
- `backDartWidth = 1.0"` (total, `0.5"` each side), `backDartHeight = clamp(armholeY - botStitchY - 1.5, 3.0, 4.5)`
- `waistStitchX = waist / 4 + backDartWidth + placket` *(Size 40: `8.5 + 1.0 = 9.5"`)*
- `backDartCenterX = waistStitchX / 2` (or `apexX_fromCenterFront`, centered under shoulder blade)
- `chestCutX = chestStitchX + sideSeam`, `waistCutX = waistStitchX + sideSeam` (with small `0.5"` hem notch flare matching fold-up!)
- `shoulderSlope = straight ? 0.0 : (slope05 ? 0.5 : 0.75)`
- **Closed Cut Contour:** `(0, 0) → (0, neckBottomY) → [Neck Curve] → (neckTopX, topH) → (halfSh, topH - slope) → [Back Armhole Curve] → (chestCutX, armholeY) → (waistCutX, botStitchY) → (hemFlareX, 0) → (0, 0)`. *(Note: ALWAYS a closed loop!)*
- **Fold Edge (if `FO`):** `X = 0` vertical edge labeled `FOLD — DO NOT CUT`.
- **Inner Stitch Contour:** Parallel inner offset (exact `sideSeam`, `topMargin`, `botMargin`).
- **Notches:** Back waist dart center & side-seam chest notch (`armholeY`).

#### Piece 2: `FRONT` (`WP`: With Cross Patti, `CUT 2`; `WOP`: continuous to hem)
- `placket = isFrontOpen ? hookSeam : 0.0` *(default `0.5"` on `FO`, `0.0"` on `BO`)*
- `totalH = isWithPatti ? max(length - pattiAvgNet + dartCurveExtra, frontDartPoint + middleDartH + 1.5) : (length + 1.5)`
  - *Size 40 `WP` check:* `frontTopCutY = 14.0"` above front bottom (`Y=17..31` in ref!), `apexY = topCutY - frontDartPoint` (`31 - 10 = 21` in ref!).
- `frontNeckBottomY = totalH - frontNeckDepth`
- `mainDartH = middleDartHeight` *(default `2.5"`)*, `mainDartHalfW = middleDartWidth` *(default `clamp(centerChest / 28, 1.0, 1.65)` — Size 40 → `1.4"`!)*
- `hookSideRise = frontHookSideHeight` *(default `2.0"`)* → center-front waist curves gracefully UP from apex vertical line `(apexX, 0)` toward `(0, hookSideRise)`!
- `sideWaistRise = 1.0"` (curve sweeps up slightly toward side seam so patti interlocks snugly!).
- **The 3 Darts (all pointing toward `apex`, stopping `0.75"–1.25"` back from apex dot for smooth rounded bust cup!):**
  1. **Main Center Lower Dart:** Vertical from `(apexX, 0)` up to `(apexX, mainDartH)`, legs `(apexX - mainDartHalfW, 0)` and `(apexX + mainDartHalfW, 0)`.
  2. **Armhole Dart:** Originates on lower-front armhole curve (`t = 0.62` along Bézier), width `0.5"` (`+ extraDartIntake * 0.4`), stops `1.25"` short of apex.
  3. **Hook-Side / Center-Front Dart:** Horizontal from `(0, apexY)` inward length `2.25"–2.75"`, width `0.5"` (`+ extraDartIntake * 0.3`), stops `1.25"` short of apex! *(Add `0.5"` to front waist curve length or placket edge to true dart closure!)*
- `frontChestStitchX = centerChest / 4 + 0.25 + placket`, `frontWaistStitchX = waist / 4 + 2*mainDartHalfW + placket` (ensures after closing the main dart, finished front waist == `waist / 4`!).
- **Closed Cut Contour:** Strictly closes the center-front vertical segment `(0, hookSideRise) → (0, frontNeckBottomY)` *(fixing Gen 1's open-path bug!)*.

#### Piece 3: `CROSS PATTI / WAIST BELT` *(only when `hasPatti == true`; `CUT 2` main + `CUT 2` lining)*
- `pattiLength = waist / 4 + sideSeam + hookSeam + 0.5` *(Size 40: `8.5 + 2.0 + 0 + 0.5 = 11.0"` — exact ref match!)*
- `hookSideH = pattiHookSideHeight` *(default `4.0"` — exact ref match!)*
- `sideSeamEndH = pattiHookSideHeight - pattiStitchSideHeight` *(e.g. `4.0 - 1.5 = 2.5"`, minimum `2.25"`)* — wait: in Gen 1's straight-edged block, `pattiStitchSideHeight = 1.5"` specifies the **dip/shaping** of the concave top seam curve matching the convex front-lower curve! Our engine **automatically guarantees exact curve length equality**: `arcLen(pattiTopEdge) == arcLen(frontBottomEdge_afterDartClosure) ± 0.05"`!
- Can be rotated `90°` by the nesting engine (as seen in `Size 40` ref grid) to save cloth!

#### Piece 4: `SLEEVE` (`CUT 2`, mirrored left/right pair)
- `totalH = sleeveLength + 1.0` *(Size 40: `7.0 + 1.0 = 8.0"`!)* *(Use `1.5"` bottom fold hem if unlined)*
- `capHeight = sleeveCapHeight` *(default `armStitchHeight`: `2.5"` cap sleeve, `3.0"` sizes 28–34, `3.5"` sizes 36–42, `3.75"–4.0"` sizes 44–46; user editable!)*
- `hemY = 0`, `bicepY = totalH - capHeight` *(Size 40: `8.0 - 3.5 = 4.5"` above hem!)*, `crownPeakY = totalH` (`8.0"`)
- **Solve `bicepHalfWidth`** via binary search so `arcLen(capCurveHalf) == (armholeRound / 2) + (sleeveEase / 2)`! *(Default ease = `0.5"` total = `0.25"` per side for woven silk/cotton!)*
- `bicepCutHalfW = bicepHalfW + sideSeam` *(Size 40: `~8.25 + 2.0 = 10.25"`, total width `20.5"` — exact ref match!)*
- `hemStitchHalfW = sleeveRound / 2` *(Size 40: `6.25"`)*, `hemCutHalfW = hemStitchHalfW + sideSeam` *(Size 40: `8.25"`, total width `16.5"` — exact ref match!)*
- **Asymmetric Front/Back Cap Scoop:** Back cap curves gently convex (`+0.35"` loft); Front cap scoops gently concave (`-0.45"` dip near lower third!) — clearly marked with **1 notch = FRONT**, **2 notches = BACK**, **1 notch = CROWN CENTER**!

### 3.5 Variant 2 — `4-Dart Blouse` (Bombay / Madras Cut)
- Identical Back, Cross Patti, and Sleeve to `3-Dart`.
- Adds **Dart #4 (Side-Seam / Underarm Dart):**
  - Starts on side stitch line `~1.75"–2.25"` below `armholeY`, aims toward `apex` (stops `1.25"` short), intake = `0.5"` (`+0.25"` on cupDiff ≥ 2").
  - Automatically adds the `0.5"` intake to the Front side-seam vertical length so **side stitch line after closing Dart #4 == Back side stitch line ± 0.03"**!

### 3.6 Variant 3 — `Princess Cut Blouse` (`FO/BO`, `WP/WOP`)
Splits Front into **2 sculpted panels** (`CENTER FRONT PANEL`, `SIDE FRONT PANEL`) with zero bulky dart triangles!
- **Center Front Panel:** `(0, 0) → Neck → Shoulder → Armhole?` No — split line starts at **`armholeMid` (`t = 0.55` on front armhole curve)** sweeping smoothly through **`apex` (`apexX, apexY`)** straight down to waist `(apexX - princessDartHalfW, 0)`.
- **Dart Suppression on Waist:** Total waist dart = `clamp(2.0" + cupDiff * 0.35, 1.5", 3.0")`: split `45%` toward Center Front (`apexX - 0.45*W`), `55%` toward Side Front (`apexX + 0.55*W`) for natural bust lifting!
- **Side Front Panel:** Picks up from `armholeMid` with compensating `+0.75"` armhole curve ease (if dartless princess) → sweeps smoothly around apex contour (outward bulge = `+0.4"–0.6"`!) → waist line `(waist/4 + W_side)` → side seam up to `armholeY`.
- **Mandatory Automated Invariant:** `arcLen(centerPanel_princessSeam) == arcLen(sidePanel_princessSeam) ± 0.05"` (with apex **double-check notch** on BOTH panels at the exact apex height!). Add `0.375"` (`3/8"`) princess join seam allowance on BOTH inner joining edges!
- **Optional `WP` Mode:** Trims bottom `pattiHeight` cleanly into separate curved `Cross Patti` piece.

### 3.7 Variant 4 — `Katori Blouse` (Single & Double Katori)
Generates **5 pieces** (`Back`, `Side Front Frame`, `Katori Cup`, `Cross Patti`, `Sleeve`):
- **Step 1 (Draft Base Front Frame):** Same armhole/neck/shoulder as 3-Dart.
- **Step 2 (Carve Katori Zone):**
  - `katoriWidth = clamp(centerChest / 6 + 0.5, 4.75, 7.5)` *(Size 36 → `6.5"`, Size 40 → `7.17"`)*
  - Front neck intersection drop `katoriNeckDrop = 1.0"` below neck curve or `5.0"` above bottom edge; armhole anchor `2.25"–2.75"` above chest line.
  - Smooth circular arc connects `neckAnchor → katoriSideAnchor → bottomKatoriStart` → separates **`Side Front Frame`** (add `+0.375"` joining seam allowance!).
- **Step 3 (Expand True Katori Cup Piece):**
  - Trace carved shape, then **expand symmetrically outward `+1.25"`** on hook edge and side-join edge (keeps cup rounded without flattening bust!), add `1.5"` downward dart-cone drop at center below apex → fold dart (`width = 1.25"–1.5"` each side, height `2.5"–3.0"`).
  - **Double Katori Split:** Slices Katori horizontally across `apexY` into **`Upper Katori`** + **`Lower Katori`** with `0.375"` joining seam allowances on both!

### 3.8 Variant 5 — `Sabyasachi Designer Blouse`
Hybrid **Deep Sweetheart/Plunging V + Sculpted Princess + Broad Curved Yoke Patti**:
- Base follows `Princess Cut` panels with:
  - Default `frontNeckDepth = clamp(frontNeckDepth + 1.0, 7.5, 9.5)` (sweetheart/deep V curve option)
  - High waist **Curved Designer Yoke** (`centerHeight = 3.75"–4.25"`, sweeping down to `sideHeight = 2.5"`!)
  - Extra `+0.25"` apex dome easing when **"Padded / Cups"** toggle is enabled!

### 3.9 Modular Sleeves (`sleeve_base.dart` + `sleeve_models.dart`)
| Sleeve Style | Geometric Algorithm |
| --- | --- |
| `Basic / Short / Cap / Elbow / 3/4th / Full` | Same parametric crown solver; length overridden (`Cap: 3.5"`, `Short: 5"`, `Basic: input`, `Elbow: 10–11"`, `3/4th: 16–17"`, `Full: 21–23"`), tapered `elbowRound` / `wristRound` at intermediate station lines! |
| `Double Puff` | **Slash-and-spread** center panel outward `+2.5"–4.0"` + crown height lift `+1.5"–2.5"` + separate straight **Cuff Band** (`width = sleeveRound + 1"`, `height = 1.5"` finished)! |
| `Victorius / Bishop` | Full-length sleeve flared radially at hem (`+4"–7"` spread) gathered into **fitted wrist cuff** (`width = wristRound + 1"`, `height = 2.5"`). |
| `Pliegues (Pleated)` | Vertical slash-lines every `1.5"`, spread `+1.0"` per pleat across bicep zone, pleated fold-ticks printed on cut pattern! |
| `Umbrella / Flared` | Circular sector arc (`innerR = armholeRound / (2π)`, outer radius `innerR + sleeveLength`) — exact radial geometry! |
| `Angel / Waterfall` | Asymmetric high-low circular flounce (`frontLen = 5"`, `sideDrop = 10"`). |
| `Middle Phrill` | Two-piece sleeve: fitted cap + lower gathered frill strip (`length = 1.8 × hemCircumference`, height `3.5"`). |
| `Origami Short` | Geometric folded cuff extension + fold crease dashed lines! |

### 3.10 Necks, Collars, Backdrops & Patches (`anchor_composer.dart`)
- Every body template publishes **exact anchor points**: `backNeckTop`, `backNeckBottom`, `frontNeckTop`, `frontNeckBottom`, `shoulderTip`, `backCenterLine`.
- **Neck Curve Library** splices cleanly between `neckTop` and `(0, neckBottomY)` using normalized `[0..1] × [0..1]` parametric Bézier templates scaled to `(neckBroad, neckDepth)`:
  - `Round`, `U-Deep`, `Curved V`, `V-Neck`, `Square`, `Round Square`, `Glass Neck`, `Matka Shape`, `Pan Shape`, `Pentagon`, `3-Point Curve`, `Boat Neck` *(overrides shoulder reduction to `0.25"`!)*, `Close Neck` *(reduction `0"`!)*, `Pot Neck 1–6` *(upper neck ring + inner closed cutout polygon!)*, `Keyhole`.
- **Backdrops:** Inner closed cutout polygons clipped safely ≥ `1.0"` from outer cut/seam edges (`Diamond`, `A-Cut`, `Wing Cutout / Model 15`, `Half-Moon / Model 5`), automatically including `0.25"` facing seam allowance inside the cutout!
- **Collars:** Standalone `Mandarin Band` (`length = neckRound + 0.75"`, `height = 1.25"` curved slightly `0.4"` rise at center back) + `Shirt Collar`.
- **Neck Bias Facing Strip (Bonus Auto-Piece!):** Automatically computes exact neckline circumference so the tailor knows how much **bias tape / piping (`cross-piece`)** to cut!

### 3.11 Core Geometry Algorithms (`packages/pattern_core/lib/math/`)
1. **Cubic Bézier Arc Length:** 5-point Gauss-Legendre quadrature over `[0, 1]` (subdivide into 4 segments for sharp bends → error `< 0.001 mm`!).
2. **De Casteljau Subdivision:** Exact curve splitting at `t ∈ (0, 1)` for splicing neck/armhole curves and princess seams.
3. **Parallel Curve Offset (Seam Allowance):** Tiller-Hanson adaptive normal offset with corner miter clamping (`limit = 3 × allowance`, else round cap) + winding check + degenerate micro-segment pruning (`< 0.05 mm`).
4. **4-Point DLT Homography Solver (`homography.dart`):**
   - Given 4 logical calibration corners `(x_i, y_i)` (e.g., `0,0`, `200,0`, `200,150`, `0,150` mm) and 4 user-dragged screen coordinates `(u_i, v_i)`:
   - Solves the `8×8` linear system `Ah = b` via Gaussian elimination with partial pivoting to obtain `3×3` matrix `H` (`h33 = 1`).
   - Converts cleanly to Flutter's `Matrix4` (column-major 4×4 projective matrix!) so **every vector line** projects at exact 1:1 physical scale even if the projector is tilted!
5. **Fabric Nesting Engine (`fabric_nester.dart`):**
   - Inputs: list of `PatternPiece`s, `fabricWidthMm` (`36"` = 914mm folded half = 457mm, `44"` = 1118mm, `60"` = 1524mm), `isFolded` boolean, `gapMm` (`10mm`).
   - Respects piece constraints: `mustTouchFoldEdge` (anchors piece to `X = 0` fold line!), `rotationAllowed` (`0°` / `180°` for grainline, `0°/90°/180°/270°` for Cross Patti if bias/cross ok, locked `45°` for future Churidar!).
   - Shelf/skyline bounding-box packing → computes tight total fabric length, rounds up to nearest `0.05 m`, outputs **Main Fabric Meterage** and **Lining (`Asthar`) Meterage**!

---

## 4. Exact Export & Serialization Specifications

### 4.1 Output #1 — On-Screen Marking Guide (`marking_guide_generator.dart`)
Generates an ordered `List<MarkingStep>` per `PatternPiece`:
- Each step contains: `stepNumber`, `title`, `instructionText`, `highlightSegmentIds`, `dimensionCallout`, `referenceAnchor` (`A`, `B`, `C`...), `tipText`, `isDone`.
- Example generated steps for `Back Part` (`Size 40`):
  1. Place fabric folded flat; vertical left edge is `FOLD (A)`.
  2. Mark length `16.00"` UP from `(A)` to top fold `(B)`.
  3. Mark effective half-shoulder `5.75"` RIGHT from `(B)` to `(C)` *(tip: reduced 2.0" for 10" deep neck)*.
  4. Drop armhole depth `6.12"` DOWN from `(C)` to `(D)`.
  5. Mark chest stitch `10.00"` RIGHT along chest line, then `+2.00"` side seam to `(E)` (`12.00"` total).
  6. Mark waist stitch `9.50"` RIGHT (`34/4 + 1" dart`), then `+2.00"` side seam to `(F)` (`11.50"` total).
  7. Draw back neck drop `10.00"` DOWN from `(B)` to `(G)`, neck top `2.75"` RIGHT from `(B)`, sweep curve (midpoint offset `3.50"`).
  8. Sweep armhole French curve `(C) → (E)` (diagonal corner offset `1.00"` inward). Mark back dart centered `4.0"` high × `1.0"` wide.

### 4.2 Output #2 — True-Scale Tiled PDF (`A4` / `A3`)
- **Paper Constants:** `A4 = 210 × 297 mm (595.28 × 841.89 pt)`, `A3 = 297 × 420 mm`.
- **Safe Print Area:** `paperWidth - 2*margin` (default `10mm` printable margin + `10mm` tape overlap!).
- **Auto-Orientation:** Runs tile planner for **Portrait** and **Landscape**, picks whichever yields **fewer non-empty printed pages**!
- **Page 1 Mandatory Calibration Header:**
  - `2.0" × 2.0"` **AND** `5.0 cm × 5.0 cm` nested ruler square with bold text: `"STOP! MEASURE WITH STEEL RULER BEFORE CUTTING. PRINT AT 100% / ACTUAL SIZE."`
  - Mini `1:10` assembly tile map (`R1C1..RnCm`) showing which pieces appear on which page.
  - Draft metadata (Style, Customer, Size, Date, Units, Version).
- **Every Tile:** Dashed trim rectangle, 4 corner diamond registration crosshairs, edge glue label (`Tape Right edge to R1C2`), crisp vector clip-rect translated precisely to `-tileOriginX, -tileOriginY` (`1 mm = 72 / 25.4 pt`).

### 4.3 Output #3 — Full-Scale Roll PDF (`A0` / `24"` / `36"`)
- Custom `PdfPageFormat(rollWidthMm * ptPerMm, packedHeightMm * ptPerMm + 40pt)`.
- Includes nested pieces, calibration square at bottom-left, piece legends, grainlines, and fabric width note.

### 4.4 Output #4 — HPGL Plotter (`.plt`)
```text
IN;                        // Initialize plotter
VS30;                      // Default velocity
SP1;                       // Pen 1 = CUT layer
PU{x0},{y0};               // Pen Up move (integer units = round(mm * 40))
PD{x1},{y1},{x2},{y2}...;  // Pen Down flattened polyline (chord err <= 0.1 mm)
SP2;                       // Pen 2 = STITCH layer
...
SP3;                       // Pen 3 = DART / APEX
...
LB{pieceName}\x03;         // HPGL label terminated with ETX (0x03)
PU0,0;SP0;                 // Return home & park pen
```
- **Coordinate bounds check:** Ensure all `x, y >= 0` (`translate(-minX + 5mm, -minY + 5mm)`).

### 4.5 Output #5 — DXF R12 / AAMA-Friendly (`.dxf`) — Official ASTM D6673 Layers
- Header sets `$INSUNITS = 4` (mm) or `1` (inches).
- `TABLES` declares **official ASTM D6673 numeric layer names** for plug-and-play compatibility across AutoCAD, CorelDRAW, Gerber, Lectra, Optitex, CLO3D, LightBurn, and RDWorks:
  - Layer `1` = Piece Boundary (`CUT` closed perimeter + piece text)
  - Layer `4` = `NOTCH` alignment ticks (`≤4mm`)
  - Layer `7` = `GRAIN` / `45° BIAS` line
  - Layer `8` = Internal Lines (fold lines, dart legs, pleat guides)
  - Layer `11` = Internal Cutouts (backdrops, pot-neck inner holes)
  - Layer `13` = Drill Holes (bust apex punch dot)
  - Layer `14` = Sew Lines (`STITCH` inner seam contour)
- `ENTITIES` writes closed `POLYLINE`/`VERTEX`/`SEQEND` (R12 universal compatibility) + `TEXT` entities + `POINT` for bust apex drill hole!

### 4.6 Output #6 — True-Scale SVG (`.svg`)
- `<svg xmlns="http://www.w3.org/2000/svg" width="540.0mm" height="1060.0mm" viewBox="0 0 540.0 1060.0">`
- Semantic `<g id="layer-cut">`, `<g id="layer-stitch">`, `<g id="layer-darts">`, `<g id="layer-fold">`, `<g id="layer-notches">`, `<g id="layer-grain">`, `<g id="layer-labels">`.
- Native `<path d="M ... C ... Z"/>` preserving true cubic Béziers!

---

## 5. Offline-First Database Schema (Drift / SQLite)

```sql
CREATE TABLE customers (
  id            TEXT PRIMARY KEY,          -- UUID v4
  customer_code TEXT NOT NULL UNIQUE,      -- e.g. TM-0001
  name          TEXT NOT NULL,
  phone         TEXT,
  notes         TEXT,
  created_at    INTEGER NOT NULL,
  updated_at    INTEGER NOT NULL
);

CREATE TABLE measurement_profiles (
  id                TEXT PRIMARY KEY,
  customer_id       TEXT REFERENCES customers(id) ON DELETE SET NULL,
  garment_category  TEXT NOT NULL DEFAULT 'blouse',
  label             TEXT NOT NULL,         -- 'Regular', 'Trial 1', 'Bridal'
  preset_size       TEXT,                  -- '40' or NULL for pure custom
  measurements_json TEXT NOT NULL,         -- All values strictly in mm!
  notes             TEXT,
  created_at        INTEGER NOT NULL,
  updated_at        INTEGER NOT NULL
);

CREATE TABLE pattern_drafts (
  id                      TEXT PRIMARY KEY,
  title                   TEXT NOT NULL,
  customer_id             TEXT REFERENCES customers(id) ON DELETE SET NULL,
  measurement_profile_id  TEXT REFERENCES measurement_profiles(id) ON DELETE SET NULL,
  garment_category        TEXT NOT NULL DEFAULT 'blouse',
  template_id             TEXT NOT NULL,   -- e.g. 'blouse.3dart.bo.wp'
  formula_version         TEXT NOT NULL,   -- e.g. '1.0.0'
  selected_components_json TEXT NOT NULL,  -- sleeve, frontNeck, backNeck, backdrop, collar, patch
  measurements_snapshot_json TEXT NOT NULL,-- immutable copy so editing profile never breaks old draft!
  overrides_json          TEXT NOT NULL,   -- customization overrides in mm
  preview_config_json     TEXT NOT NULL,   -- colorHex, fabricPhotoPath, tileScale
  marking_progress_json   TEXT NOT NULL,   -- completed step indices
  thumbnail_svg           TEXT,            -- cached tiny preview for fast library scrolling
  created_at              INTEGER NOT NULL,
  updated_at              INTEGER NOT NULL
);

CREATE TABLE projector_calibrations (
  id              TEXT PRIMARY KEY,
  name            TEXT NOT NULL,           -- 'Cutting Table 145cm'
  ref_width_mm    REAL NOT NULL,
  ref_height_mm   REAL NOT NULL,
  corners_json    TEXT NOT NULL,           -- 4 screen (u, v) normalized points
  palette         TEXT NOT NULL DEFAULT 'dark',
  updated_at      INTEGER NOT NULL
);

CREATE TABLE export_history (
  id         TEXT PRIMARY KEY,
  draft_id   TEXT NOT NULL REFERENCES pattern_drafts(id) ON DELETE CASCADE,
  format     TEXT NOT NULL,                -- 'pdf_tiled'|'pdf_roll'|'plt'|'dxf'|'svg'
  settings_json TEXT NOT NULL,
  file_path  TEXT,
  created_at INTEGER NOT NULL
);

CREATE INDEX idx_drafts_updated ON pattern_drafts(updated_at DESC);
CREATE INDEX idx_drafts_customer ON pattern_drafts(customer_id);
CREATE INDEX idx_profiles_customer ON measurement_profiles(customer_id);
```

- **Zero-Loss Rule:** Drafts store `measurements_snapshot_json` + `formula_version`, so updating a customer's weight/measurements a year later or upgrading formulas never silently mutates an archived pattern!
- **Backup `.zip`:** Contains `manifest.json` (`schemaVersion`, `appVersion`, `exportedAt`), `database_dump.json`, and `fabric_photos/*`. Restore validates schema version + runs in a single atomic SQLite transaction.

---

## 6. State Management, Routing & Error Handling

### 6.1 Riverpod Provider Architecture
- `databaseProvider` → singleton Drift `AppDatabase`
- `settingsProvider` → `AsyncNotifier<AppSettings>` (unit, theme, default margins, fit preset, onboarding status)
- `studioSessionProvider` → `Notifier<StudioSessionState>` (active draft being edited, selected components, measurements, overrides, undo/redo stacks `[past, future]`, dirty flag)
- `computedPatternProvider` → derived synchronous `Provider<PatternResult>` calling `DraftingEngine.generate(...)` memoized on `studioSessionProvider` inputs (< 3 ms per update!)
- `draftsListProvider` / `customersListProvider` → reactive Drift `.watch()` streams with search/filter params

### 6.2 GoRouter Route Table
| Path | Screen | Notes |
| --- | --- | --- |
| `/` | `HomeScreen` | Redirects to `/onboarding` on first launch |
| `/onboarding` | `OnboardingScreen` | Units + default cut mode |
| `/studio/style` | `StyleBuilderScreen` | Step 1 |
| `/studio/preview` | `SketchPreviewScreen` | Step 2 |
| `/studio/customer` | `CustomerLinkScreen` | Step 3 |
| `/studio/measurements` | `MeasurementsScreen` | Step 4 |
| `/studio/canvas` | `PatternCanvasScreen` | Step 5 (optional `?draftId=...`) |
| `/outputs/:draftId` | `OutputHubScreen` | Picker for Guide / PDF / Roll / Projector / Vector |
| `/outputs/:draftId/guide` | `MarkingGuideScreen` | Output #1 |
| `/outputs/:draftId/pdf-tiled` | `TiledPdfScreen` | Output #2 |
| `/outputs/:draftId/pdf-roll` | `RollPdfScreen` | Output #3 |
| `/outputs/:draftId/projector` | `ProjectorScreen` | Output #4 (fullscreen immersive) |
| `/outputs/:draftId/vector` | `VectorExportScreen` | Output #5 (PLT / DXF / SVG) |
| `/drafts` | `DraftsLibraryScreen` | Tab 3 |
| `/customers` | `CustomersListScreen` | Tab 4 |
| `/customers/:id` | `CustomerDetailScreen` | Profiles + history |
| `/settings` | `SettingsScreen` | Preferences, themes, backup, test ruler |

### 6.3 Typed Error & Warning Policy
- **`GeometryError` (blocking):** Impossible input (e.g., `length <= 0`, `backNeckDepth >= length`, `chest <= 0`, `NaN`). Shows exact inline field error + prevents generating broken cut files.
- **`FitWarning` (non-blocking):** Unusual ratio (e.g., `waist > centerChest`, `armholeEase < 0"` or `> 1.5"` for basic sleeve, `strapWidth < 1.5"`). Shows amber badge with clear explanation; tailor can proceed intentionally!
- **`ExportFailure`:** Disk full, permission denied, corrupted image path → actionable message with Retry/Choose Location.

---

## 7. Testing & Physical Fit-Validation Strategy

### 7.1 Automated Test Pyramid
1. **Math Unit Tests (`packages/pattern_core/test/math/`):**
   - Unit round-trips (`in ↔ mm ↔ cm ↔ pt ↔ hpgl` exact to `1e-9`).
   - Bézier arc-length vs known circle quadrant (`πr/2` within `0.001 mm`!).
   - Seam-allowance offset on rectangles/triangles/concave curves (verify zero self-intersections!).
   - Homography solver round-trip (`H * p_i == q_i` within `1e-6 px` on random skewed quads!).
2. **Parametric Sweep Tests (`blouse/` — HUGE Safety Net!):**
   - Generate EVERY blouse variant × `FO/BO` × `WP/WOP` × **ALL 19 sizes (`28`..`46`)** × extreme edge cases (petite bust `28"`, heavy bust `upper=36, center=42`, very deep back `11.5"`, boat neck `3.5"`, sleeveless/cap/full sleeve).
   - Assert on **every single generated piece**:
     - Zero `NaN` / `Infinity` coordinates.
     - Every `CUT` contour is **closed** (`start == end` within `0.05 mm`).
     - Positive non-zero area.
     - `|armholeTotalLen - 2*sleeveCapHalfLen|` within expected ease window!
     - On `Princess Cut`: `|centerSeamLen - sideSeamLen| < 1.5 mm`!
     - On `WP` blouses: `|pattiTopLen - frontWaistAfterDartLen| < 2.0 mm`!
3. **Golden SVG Snapshot Tests:** Commit canonical SVG outputs for `3-Dart Size 40`, `Princess Size 36`, `Katori Size 38` — catches accidental math regressions immediately!
4. **Serializer Round-Trip Tests:** Parse exported SVG (XML valid, exact `mm` width/height), HPGL (regex grammar check, all coords `>= 0`, balanced `PU`/`PD`/`ETX`), DXF (section balance `HEADER/TABLES/ENTITIES/EOF`, every layer declared), PDF (non-empty byte check + `pdf` page count assertion).
5. **Widget & Integration Tests (`apps/tailormaster/`):**
   - Unclipped decimals (`15.75 in`, `102.50 cm`) at `1.0×` and `1.3×` text scale.
   - Complete 5-step flow: pick `3-Dart BO` → skip customer → select `Size 40` → `Get Pattern` → edit `Side Seam` `2.0 → 1.5` → confirm live update & Undo restores `2.0` → save draft → reopen from DB!

### 7.2 Real-World Physical Fit-Validation Protocol *(Mandatory Before Public Launch!)*
Since we are starting without a master tailor chart:
1. **Ruler Check:** Print Page 1 of the Tiled A4 PDF at 100% scale; verify the `5.0 cm × 5.0 cm` and `2.0" × 2.0"` squares measure **exact ± 0.5 mm** with a steel ruler.
2. **Existing-Blouse Overlay:** Tape a tiled `3-Dart` draft (e.g., Size 34 or 38) together, cut brown paper/newspaper, and lay a well-fitting real blouse flat on top. Compare: shoulder width, neck drop/broad, armhole depth, chest/waist stitch lines, sleeve cap curve, and patti height.
3. **Muslin (`Asthar`) Test Garment:** Stitch 3–5 cheap cotton test blouses spanning small/medium/plus sizes (`30`, `34`, `38`, `42`, `46`).
4. **Fit Audit Checklist:**
   - [ ] Shoulders sit cleanly — **do not slide off** with deep back neck (`9–10"`).
   - [ ] Armhole curve lies flat — **no front puffing/bunching** or tight pinching.
   - [ ] Bust apex dart lands cleanly at bust point (`±0.5"`).
   - [ ] Waist hem stays level — **no riding up** in front.
   - [ ] Sleeve cap eases smoothly onto armhole with **no puckering** and allows raising arms freely.
   - [ ] Cross patti meets side seam evenly after closing front darts.
5. **Tune Constants:** Record any tweak inside `fit_presets.dart` (bump `formulaVersion`, e.g., `1.0.0 → 1.1.0`), re-run golden tests!

---

## 8. Phase-by-Phase Execution Plan (Phase 0 → Phase 12 Production Release)

> **Execution Philosophy:** One clean gated milestone at a time. Never move to the next phase until the **Exit Gate** passes!

### Phase 0 — Environment, Repo Scaffold & Workspace Foundation
- **Objective:** Set up clean Git repo, Dart workspace (`packages/pattern_core` + `apps/tailormaster`), linting, CI skeleton, and verify first build on Android emulator/device.
- **Tasks:**
  - Initialize `git init`, `.gitignore`, root `pubspec.yaml` workspace manifest.
  - Run `flutter doctor` (verify Android licenses, emulator/device via `adb devices`).
  - Create `packages/pattern_core` (`dart create -t package`) & `apps/tailormaster` (`flutter create --org com.tailormaster --platforms android,ios`).
  - Add core dependencies (`flutter_riverpod`, `go_router`, `freezed`, `drift`, `pdf`, `printing`, `flutter_svg`, `share_plus`, etc.) and run `build_runner`.
  - Configure strict `analysis_options.yaml` (`strict-casts`, `strict-raw-types`).
  - Bundle offline fonts (`Plus Jakarta Sans`, `JetBrains Mono`) in `assets/fonts/`.
  - Add GitHub Actions workflow `.github/workflows/ci.yml` running `dart analyze`, `dart test` (core), `flutter test` (app).
- **Exit Gate:** `flutter analyze` zero warnings, `dart test` green, blank branded app launches cleanly on Android device/emulator.

### Phase 1 — Geometry Kernel, Units, Canonical Pattern IR & Validators
- **Objective:** Build the bulletproof math core before writing a single line of drafting or UI code.
- **Tasks:**
  - Implement `units.dart`, `vec2.dart`, `cubic_bezier.dart` (incl. Gauss-Legendre arc-length & De Casteljau split), `offset_curve.dart`, `polygon_ops.dart`, `solvers.dart`, `homography.dart`.
  - Implement canonical IR models (`PatternDocument`, `PatternPiece`, `ContourPath`, `PathSegment`, `DartAnnotation`, `NotchMark`, `Grainline`, `DimensionCallout`, `AnchorPoint`, `MarkingStep`).
  - Implement `geometry_validator.dart` (closed loops, NaN guard, positive area, seam length checks) and `measurement_validator.dart`.
- **Tests:** 100% math unit coverage + edge cases (zero-length curve, sharp corner miter clamping, collinear homography guard).
- **Exit Gate:** `dart test packages/pattern_core/test/math` passes completely.

### Phase 2 — Design System, Tokens, Themes & Responsive App Shell
- **Objective:** Bring [`DESIGN_PLAN.md`](file:///a:/TailorMaster/DESIGN_PLAN.md) to life with reusable widgets and responsive navigation.
- **Tasks:**
  - Build `tokens.dart`, `studio_themes.dart` (`Royal & Gold` default + 6 optional palettes), `projector_palettes.dart`.
  - Build `breakpoints.dart` (Compact/Medium/Expanded/Large) & `GoRouter` shell (bottom nav on phone, navigation rail on tablet!).
  - Build core widgets: `TmButton`, `TmMeasurementField`, `TmTailorKeypad`, `TmStyleCard`, `TmFilterChipRow`, `TmBanner`, `TmBottomSheet`, `TmFitBadge`.
  - Setup `app_en.arb` + `l10n.yaml` so zero hardcoded UI strings sneak in!
  - Build Splash, Onboarding (2 cards: units + cut preference), Home Dashboard (empty & populated states).
- **Tests:** Widget golden checks at `360×640`, `390×844`, and `1024×768` + `1.3×` text scale!
- **Exit Gate:** Clean navigable shell across phone & tablet with zero layout overflows.

### Phase 3 — `3-Dart Basic Blouse` Engine + Sizes `28–46` + Anchor Composer
- **Objective:** Complete and mathematically verify the flagship blouse template matching our 4K `Size - 40` reference grid!
- **Tasks:**
  - Implement `standard_blouse_sizes.dart` (`28–46` even + linear odd interpolation) & `fit_presets.dart`.
  - Implement `blouse_inputs.dart` (13 measurements + 16 customization overrides) & `blouse_helpers.dart` (cupDiff, deep-neck shoulder reduction, armhole height binary solver).
  - Implement `three_dart_blouse.dart` supporting all 4 variants: `FO+WP`, `BO+WP`, `FO+WOP`, `BO+WOP` — **with closed contours, stitch lines, notches, grainlines, fold edge, and bust apex**.
  - Implement `sleeve_base.dart` (Basic, Short, Cap, Elbow, 3/4th, Full w/ armhole-cap ease solver).
  - Implement `neck_shapes.dart` (Round, U-Deep, V, Curved V, Square, Round Square, Boat, Close).
  - Implement `anchor_composer.dart` & `drafting_engine.dart`.
- **Tests:** Sweep test across ALL 19 sizes × 4 variants × basic sleeves/necks + golden SVG comparison checking `Size - 40` bounding boxes (`Back 16"×12"`, `Sleeve 8"×20.5"`, `Cross Patti 11"×4"`, `Apex Y=21"`)!
- **Exit Gate:** Zero validator errors across entire size/variant matrix!

### Phase 4 — Offline Database (Drift), Customer Profiles, Measurements & Drafts
- **Objective:** Full local persistence with zero-loss snapshot semantics.
- **Tasks:**
  - Implement Drift schema (`customers`, `measurement_profiles`, `pattern_drafts`, `projector_calibrations`, `export_history`) + codegen + migration v1.
  - Implement repositories & reactive Riverpod providers.
  - Build **Studio Step 3 (Customer Link)** (`Quick Draft` / `New` / `Existing`).
  - Build **Studio Step 4 (Smart Measurement Entry)**: `Size 28–46` preset dropdown, `in ↔ cm` live toggle, `BodyDiagramPainter` highlighting active field, docked `TmTailorKeypad` (`.25/.50/.75` + Prev/Next!), validation warnings, `Trial Measurement` version save!
  - Build **Customers Directory**, **Customer Detail**, and **Drafts Library** (search, filter, duplicate, rename, delete w/ Undo).
- **Tests:** Repository CRUD tests, snapshot immutability test (editing customer profile doesn't alter saved draft!), widget tests for unclipped decimals.
- **Exit Gate:** Full customer → measurement → draft save → app restart → reload round-trip verified!

### Phase 5 — Style Builder, Live 2D Technical Sketch & Fabric Preview
- **Objective:** Build Steps 1 & 2 of the Studio wizard so users visually assemble & preview their blouse before drafting.
- **Tasks:**
  - Build **Studio Step 1 (Style Builder)**: filter chips, FO/BO & WP/WOP toggles, modular component tabs, search + `speech_to_text` voice search mic, compatibility guard hints.
  - Build **`TechnicalSketchPainter`**: crisp parametric Front/Back vector drawing reflecting exact chosen body, sleeve, front neck, back neck, opening placket!
  - Build **Studio Step 2 (Preview)**: `Both`/`Front`/`Back` swipeable view, hue + tint/shade color picker, `Clear Color`, built-in fabric swatches + `image_picker` camera/gallery custom fabric photo clipped & tiled inside the garment silhouette w/ scale slider!
- **Exit Gate:** Changing any component updates the sketch instantly at 60fps; custom saree photo renders cleanly inside outline & persists with draft.

### Phase 6 — Interactive Pattern Canvas & Live Customization Sheet
- **Objective:** Build the hero drafting screen (**Studio Step 5**) with desktop-grade CAD clarity on mobile.
- **Tasks:**
  - Build shared **`PatternPainter`** supporting `RenderMode.interactive`, `.thumbnail`, `.markingFocus`, `.projector`.
  - Build `InteractiveViewer` pan/zoom (`0.25×`–`8×`), double-tap fit, sticky zoom-aware `TmRulerBars`, tap-piece focus card, Layers popover (`Cut`, `Stitch`, `Seam Shade`, `Darts`, `Notches`, `Grain`, `Grid`, `Dims`, clear `Include Front/Back Seam Allowance` toggles).
  - Build live `TmFitBadge` (`Armhole vs Sleeve Cap` ease readout!).
  - Build collapsible **Customization Bottom Sheet** (4 grouped tabs for all 16+ parameters), Undo/Redo stack, `Reset to Formula Defaults`, auto-save draft!
  - Tablet `≥840dp`: automatically show left Customization pane + right full Pattern Canvas!
- **Exit Gate:** Editing `Side Seam`, `Back Neck Broad`, `Patti Height`, or `Arm Stitch Height` re-drafts canvas smoothly with zero lag and full Undo/Redo!

### Phase 7 — Output #1: Interactive On-Screen Marking Guide
- **Objective:** First complete cutting-markings output — works with **phone + tape + chalk only**!
- **Tasks:**
  - Implement `marking_guide_generator.dart` for `Back`, `Front`, `Cross Patti`, `Sleeve` (dynamic numbers, anchor labels `A, B, C...`, curve midpoint tips!).
  - Build `MarkingGuideScreen` with piece tabs, highlighted gold edge/dimension pulse inside `PatternPainter(markingFocus)`, `Stitch + Margin` vs `Net Stitch First` toggle, Prev/Next step, `Mark Done` checklist persisted in `marking_progress_json`, `wakelock_plus` screen-always-on!
- **Tests:** Verify every piece generates ordered valid steps matching exact calculated dimensions in both `in` and `cm`.
- **Exit Gate:** User can follow every step on a real piece of newspaper/brown paper to recreate the exact Size 40 draft without needing a printer!

### Phase 8 — Output #2: True-Scale Tiled A4 / A3 PDF & Share Sheet *(MVP Milestone!)*
- **Objective:** Ship rock-solid true-scale printing for standard home/shop printers!
- **Tasks:**
  - Implement `pdf_tile_planner.dart` (auto Portrait/Landscape minimum-page optimizer, overlap margin, blank-tile suppression).
  - Implement `tiled_pdf_renderer.dart` using `package:pdf` (`1 mm = 72/25.4 pt`), Page 1 mandatory `2"×2"` + `5cm×5cm` calibration ruler square + mini `1:10` assembly map, registration crosses, row/col tape instructions, cut/stitch/dart/fold/notch/grain vector rendering!
  - Build `TiledPdfScreen` with interactive tile map preview, Print at 100% warning, native `Printing.layoutPdf(...)` print dialog, and `Share.shareXFiles(...)` WhatsApp/Drive share!
  - Add standalone `"Print Calibration Ruler Only"` button in Settings.
- **Tests:** Verify PDF byte output, exact page sizes (`595.28 × 841.89 pt` for A4), blank-tile suppression, and **physical print + steel ruler check (±0.5 mm)**!
- **Exit Gate:** **🎉 Internal V1.0 Alpha Complete** — Real end-to-end Blouse Drafting → On-Screen Marking Guide → True-Scale Printed A4 Pattern works flawlessly!

### Phase 9 — Full Blouse Catalog & Component Expansion
- **Objective:** Deliver the complete promised Blouse library!
- **Tasks:**
  - Add **`4-Dart Blouse`** (`four_dart_blouse.dart`) + marking guide steps.
  - Add **`Princess Cut Blouse`** (`FO/BO`, `WP/WOP`, exact matching princess seam arc-length invariant + double apex notch!) + marking guide steps.
  - Add **`Katori Blouse`** (Single & Double Katori cup expansion math!) + marking guide steps.
  - Add **`Sabyasachi Designer Blouse`** (deep sweetheart/V princess-yoke + padded cup toggle) + marking guide steps.
  - Add **Model Sleeves** (slash-and-spread geometry for Double Puff + Cuff, Victorius/Bishop, Pliegues, Umbrella, Angel, Waterfall, Middle Phrill, Origami Short).
  - Add **Full Front/Back Neck Library** (Glass, Matka, Pan, Pentagon, 3-Point Curve, Pot Neck 1–6, Keyhole), **Collars** (Mandarin, Shirt Band), **Backdrops** (Diamond, A-Cut, Wing/Model 15, Half-Moon/Model 5), **Patches**, and **Auto Bias Facing Strip** calculation!
  - Ensure Technical Sketch updates accurately for every new style!
- **Tests:** Sweep tests across ALL 5 blouse families × sizes `28–46` + golden SVG snapshots!
- **Exit Gate:** Every blouse variant & component renders accurately on both **Technical Sketch** AND **Closed Vector Cut Pattern** (no decorative-only mismatches!).

### Phase 10 — Outputs #3, #4 & #5: Roll PDF, Nesting, Projector Mode & Vector Exports
- **Objective:** Deliver professional shop & hardware outputs one by one (cleanly gated sub-milestones!).
  - **10A — Fabric Nesting & Yardage Estimator:** Implement `fabric_nester.dart` (`36"`/`44"`/`60"` folded/open), show estimated Main & Lining (`Asthar`) meterage inside Pattern Canvas & Roll PDF.
  - **10B — Output #3 (`A0` / `24"` / `36"` Roll PDF):** Continuous single-sheet nested PDF + print-shop share.
  - **10C — Output #4 (Projector Cutting Mode):** Build `ProjectorScreen` — 4-corner calibration grid with touch drag + `±1px` D-pad nudgers, `homography.dart` `Matrix4` perspective warp, saved `projector_calibrations` presets, Dark/Light/Neon palettes, mirror/rotate/piece-drag, scale-lock toggle, brightness boost & wake-lock! *(Document USB-C→HDMI adapter / Miracast latency note cleanly inside help sheet.)*
  - **10D — Output #5 (Plotter & Laser Vector Exports):** Implement `hpgl_exporter.dart` (`.plt`), `dxf_exporter.dart` (`.dxf` R12/AAMA), `svg_exporter.dart` (`.svg`), plus `VectorExportScreen` with layer mapping, flattening tolerance, cut-length estimate, and file save/share!
- **Tests:** Homography accuracy test, `.plt` & `.dxf` grammar/round-trip parser tests (open generated `.dxf` in FreeCAD/Inkscape/LibreCAD and `.svg` in Inkscape to confirm **1:1 physical dimensions**!).
- **Exit Gate:** Every output mode produces physically accurate 1:1 dimensions verified externally.

### Phase 11 — QA Hardening, Physical Fit Validation & Store Readiness
- **Objective:** Make TailorMaster rock-solid, fast, accessible, and physically trusted before public users cut real silk!
- **Tasks:**
  - Execute the **Physical Muslin Fit-Validation Protocol (Section 7.2)** on sizes `30`, `34`, `38`, `42`, `46` + refine `fit_presets.dart`!
  - Implement **Settings**, 7 studio themes, **Backup/Restore (`.zip`)**, and *How to Measure / How to Tape PDFs / Muslin Checklist* in-app help guides.
  - **Performance Pass:** Profile frame times in Flutter DevTools on a mid-range Android phone (`≤ 8ms` UI/raster per pan/zoom frame, `< 5ms` pattern regen, `< 2s` tiled PDF generation, image caching & thumbnail disposal).
  - **Accessibility Pass:** TalkBack / VoiceOver walkthrough, `48dp` target audit, contrast check, `1.3×` font scale audit.
  - **Offline & Edge Case QA:** Airplane mode test, low-storage handling, denied camera/mic permission graceful fallback, corrupted backup restore rejection (atomic rollback!).
  - **Crash Reporting (optional opt-in):** Hook up Firebase Crashlytics / Privacy-respecting error logging + verify zero customer PII or phone numbers leak to logs!
- **Exit Gate:** Zero P0/P1 bugs, 5 physical test garments passed fit check, clean DevTools profile, backup/restore verified!

### Phase 12 — Production Release & Post-Launch Ops
- **Objective:** Ship publicly to Google Play Store & Apple App Store with reproducible builds and rollback readiness.
- **Tasks:**
  - **App Identity & Signing:**
    - Finalize unique bundle IDs (`com.tailormaster.app` or chosen brand).
    - Generate Android upload keystore (store safely outside Git + enable **Play App Signing**!), configure `key.properties` / CI secrets.
    - Configure iOS signing certificates & provisioning via macOS CI (`Codemagic` / `GitHub Actions macos-latest`).
  - **Store Assets & Compliance:**
    - App icon (adaptive Android + iOS `1024×1024`), splash screen, feature graphic (`1024×500`).
    - High-res phone & tablet screenshots (Home, Style Builder, Fabric Preview, Smart Measurements, Pattern Canvas, Marking Guide, Tiled PDF, Projector Mode!).
    - Short promo description + detailed SEO description + honest Privacy Policy URL (explicitly stating data is stored **locally offline on device** in V1, optional camera/mic permissions only when used!).
    - Complete Google Play **Data Safety** form & Apple **App Privacy** nutrition label.
    - Set semantic versioning (`1.0.0+1`) & in-app changelog.
  - **Staged Rollout:**
    1. **Closed Internal Testing** (Google Play Internal Track + iOS TestFlight) — invite 10–25 real home tailors/boutiques for 2 weeks; collect real fabric fit feedback!
    2. Fix fit/UX issues → bump `1.0.1` / `1.0.0` RC.
    3. **Google Play Closed Beta** (satisfies Play Console new-personal-account 12-tester/14-day policy if applicable!).
    4. **Production Staged Rollout:** `10% → 25% → 50% → 100%` watching crash-free sessions (`≥ 99.5%`), ANR rate (`< 0.47%`), and user reviews!
  - **Post-Launch Runbook:** Triage dashboard, hotfix branch strategy (`release/1.0.x`), formula bug communication protocol (never silently change saved drafts' historical geometry — version formulas cleanly!).

---

## 9. Security, Privacy & CI/CD Checklist
- [ ] **No secrets in Git:** Keystores, `.jks`, `key.properties`, API keys strictly via CI secrets & `.gitignore`.
- [ ] **Least-privilege permissions:** Camera (fabric photo only), Microphone (voice search only), Photos/Files (save/import only) — requested just-in-time with clear rationale!
- [ ] **Local data safety:** Customer phone numbers & measurements stay on-device in V1; backups are user-controlled `.zip` files.
- [ ] **CI Pipeline checks on every PR:** `dart format --set-exit-if-changed`, `dart analyze`, `dart test packages/pattern_core` (incl. full 28–46 sweep!), `flutter test`, `flutter build apk --debug` (plus release bundle tag workflow!).

---

## 10. Risks Register & Mitigations

| Risk | Likelihood | Impact | Mitigation |
| --- | :---: | :---: | --- |
| Drafting formula mismatch ruins expensive silk | High | Critical | Automated armhole/seam/dart invariants + Phase 11 **5-size cotton muslin fit test** + prominent *"Test on newspaper/asthar first"* reminder for first-time custom cuts |
| Printers auto-scale PDF to 94–96% ("Fit to Page") | High | High | Giant Page 1 `2"×2"` / `5×5 cm` steel-ruler test square + bold 100% scale warning + standalone test-ruler print button |
| Curved model sleeves / Katori math edge cases at extreme sizes (`28"` / `46"`) | Medium | High | Strict parameter clamping + full 19-size sweep test matrix + graceful fallback warnings |
| Projector keystone misalignment / cast lag | Medium | Medium | 4-point DLT homography warp + scale lock + steel-ruler verification step + recommend wired USB-C→HDMI adapter over laggy Wi-Fi cast |
| Scope creep into Billing/ERP before drafting is great | High | High | Strict V1 boundary: **Drafting & Cutting Markings only**; park ERP/POS cleanly in Post-V1 Appendix |
| Windows-only local dev cannot sign iOS directly | Certain | Medium | Ship Android production first OR use GitHub Actions macOS / Codemagic for iOS builds & TestFlight |
| Play Store new-account testing requirement (14 days closed test) | Medium | Medium | Plan closed beta window early during Phase 11 physical fit-testing! |

---

## 11. Appendix A — Post-V1 Horizon (Prepared by Our Architecture)
Because `pattern_core` uses a clean `GarmentTemplate` plugin registry and `PatternDocument` IR, adding future modules **never requires rewriting V1**:
1. **Phase 13 — Churidar, Kurti & Salwar Pack:** Straight/A-line Kurti, Churidar pant (enforcing `45° BIAS` rotation lock + `miyani` gusset + `+6–8"` churi folds!), Patiala Salwar, Palazzo, Straight Cigarette Pant.
2. **Phase 14 — Kids & Extended Ethnic Pack:** Kids frocks/pattu pavadai, Lehenga/Skirt panels, Saree Petticoat (6-kali / 8-kali).
3. **Phase 15 — Surface Art & Design Tools:** `Applique` (`.plt`), `Maggam Works`, `Saree Paintings` placement overlays (from Gen 2 references!).
4. **Phase 16 — Boutique Suite (Optional Pro Module):** Order status tracker, Staff & Attendance, Inventory/Stock, GST POS Billing (`A4`/Thermal + WhatsApp invoice), P&L Analytics, multi-language (`te`, `ta`, `hi`, `kn`, `ml`).
5. **Phase 17 — Cloud Sync & Multi-Device:** Firebase/Supabase Auth, encrypted cross-device backup, Google Drive sync, Windows Desktop cutting-station companion app, optional subscription tiers (`Free`, `Printer`, `Projector`, `Plotter`, `Boutique Suite`).
6. **Phase 18 — Smart & 3D Preview:** Real parametric 3D blouse mesh (Three.js/WebGL or Filament) matching exact neck/opening/fabric, AI photo-to-style matcher, voice-dictated measurement walkthrough.

---

## 12. Appendix B — Indian Tailoring & CAD Glossary
| Term | Meaning |
| --- | --- |
| **FO / BO** | Front Open / Back Open (placement of hook-and-eye placket) |
| **WP / WOP** | With Patti / Without Patti (separate lower waist belt/yoke vs single continuous front) |
| **Cross Patti / Yoke** | Contoured waist band stitched under the front bust cup for lift & structure |
| **Apex / Front Dart Point** | High-shoulder point straight down to fullest point of bust |
| **Asthar** | Cotton inner lining fabric used inside silk/designer blouses |
| **Katori** | Shaped circular/cup center-front blouse panel (Single or Double split) |
| **Armhole / Armscye** | Curved sleeve-hole opening joining bodice to sleeve |
| **Sleeve Cap Ease** | Extra circumference on sleeve crown (`~0.5"–0.75"`) eased into armhole for natural shoulder rounding |
| **Grainline** | Parallel-to-selvage direction (`0°`); **Bias (`Ureb`)** = `45°` diagonal cut with natural stretch |
| **Notch** | Small alignment tick (`≤4mm`) cut into seam allowance to match pieces during stitching |
| **HPGL (`.plt`)** | Hewlett-Packard Graphics Language (`40 units/mm`) used by 24"+ garment plotters |
| **DXF-AAMA** | Apparel-industry CAD interchange format preserving cut, seam, drill, notch & grain layers |
| **Homography** | 3×3 projective matrix mapping a tilted projector's trapezoid back into a true 1:1 rectangle |
