# TailorMaster — Project Understanding & Architecture Blueprint

> **Document Purpose:** Complete baseline understanding derived from inspecting every file in [`references/`](file:///a:/TailorMaster/references/) (including 25 lossless 4K screenshots extracted from [`Demo.mp4`](file:///a:/TailorMaster/references/Demo.mp4)), plus drafting-domain and mobile-CAD engineering research. This file serves as the single source of truth before we create the **Design Plan** and **Implementation Plan** in the next phase.
>
> **Status:** Discovery Complete — Ready for Decisions & Planning  
> **Prepared:** 2026-12-19  
> **Target Platform:** Mobile App (Android & iOS; phone-first, tablet-friendly for drafting & projector cutting)

---

## 1. Executive Summary & Vision

We are building a **mobile-first digital tailoring & automated pattern-drafting app** (*working title: TailorMaster*, inspired by the reference suite **TailorTrix**) that takes a customer's body measurements as inputs and automatically generates **accurate, true-scale garment cutting markings and patterns** for Indian custom wear — including **blouses, churidars, kurtis, kids' wear**, and extensible garment families.

### Core Problem Solved
Traditional boutique tailoring depends on experienced masters manually drafting curves, darts, armholes, necks, and allowances on paper or directly on fabric for every customer. That is slow, error-prone, inconsistent across staff, and hard to scale.

### Core Product Promise
1. **Pick a garment & style** (e.g., 3-Dart Blouse, Princess Cut, Katori, Sabyasachi, Boat Neck, Double Puff Sleeve, Pot Neck back cutout — or Churidar/Kurti/Kids).
2. **Enter customer measurements** (or pick a standard size preset 28–46 and fine-tune decimals).
3. **Instantly generate true-scale cutting markings** — closed vector pattern pieces (Front, Back, Sleeve, Cross Patti/Yoke, collars, facings, etc.) with stitch lines, seam allowances, dart legs, bust apex, notches, fold edges, and grainlines.
4. **Fine-tune any drafting parameter live** (neck broad, dart width/height, armhole height, patti heights, side seam, hook seam, shoulder shape).
5. **Deliver the markings in the tailor's preferred output mode**:
   - **On-screen Step-by-Step Marking Guide** (inch/cm coordinates directly on mobile — works with zero extra hardware!)
   - **True-scale tiled PDF (A4 / A3)** with calibration square for regular printers
   - **Full-scale PDF (A0 / 24" roll)** for print shops
   - **Projector Cutting Mode** (high-contrast lines projected straight onto fabric with keystone calibration)
   - **Plotter / Laser Export** (HPGL `.plt`, DXF-AAMA, SVG)
6. **Optionally grow into a full Boutique Suite** (customer profiles, repeat orders, fabric preview, billing/POS with GST & WhatsApp invoices, inventory, staff, analytics).

---

## 2. Reference Audit (`references/`)

### 2.1 Original Reference Files Found
All 11 files in [`a:\TailorMaster\references`](file:///a:/TailorMaster/references) were inspected. Notably, the references span **two generations** of the TailorTrix product:

| File | Size | Type / Generation | What It Shows |
| --- | ---: | --- | --- |
| [`Demo.mp4`](file:///a:/TailorMaster/references/Demo.mp4) | 27.1 MB | Video (3840×2160, 34 fps, 62.5s, H.264 + AAC) — **Gen 1 (`TailorTrix \| Laser`, Dec 2023)** | Complete blouse design → sleeves → necks → patches → color/fabric upload → 3D preview → customer details → measurements (`Size 28–46`) → customization form → live 4-piece inch-grid pattern draft |
| [`unnamed.webp`](file:///a:/TailorMaster/references/unnamed.webp) | 38 KB | Image — **Gen 2 (`TailorTrix Professional Suite`, Aug 2026)** | Login screen (Email / Phone / Google auth; highlights `Orders`, `Measurements`, `Billing`) |
| [`unnamed (1).webp`](file:///a:/TailorMaster/references/unnamed%20%281%29.webp) | 38 KB | Image — **Gen 2** | Catalog UI: `Blouse` / `Churidar` / `Kids`, voice search mic, filter chips (`All`, `3 Dart`, `4 Dart`, `Princess`, `Katori`...), `Latest`, `Free Patterns`, `Color & Fabric`, `Info`, `+ New`, swipeable Front/Back sketch |
| [`unnamed (2).webp`](file:///a:/TailorMaster/references/unnamed%20%282%29.webp) | 35 KB | Image — **Gen 2** | `Backdrops` / cutout back designs (`Diamond`, `Model 15`, `A Cut`, `Model 5`), `Collar` tab, fabric-tinted Back View preview, `Clear Color` button |
| [`unnamed (3).webp`](file:///a:/TailorMaster/references/unnamed%20%283%29.webp) | 47 KB | Image — **Gen 2** | `Design Tools` → `Applique` (`Deer`, `Swan`, `Wild flower`, `Camel`), tabs `Applique` / `Maggam Works` / `Saree Paintings` / `Necks`, vector metadata **`plt \| W × H`** (inches) |
| [`unnamed (4).webp`](file:///a:/TailorMaster/references/unnamed%20%284%29.webp) | 43 KB | Image — **Gen 2** | `Design Tools` → `Saree Paintings` (`Bird` `png \| 8.00 × 16.00`, `Flower Painting 2` `other \| 4.00 × 4.00`, `Peacock Painting 3`, `Krishna's Flute`) |
| [`unnamed (5).webp`](file:///a:/TailorMaster/references/unnamed%20%285%29.webp) | 155 KB | Image — **Gen 2** | `System Configuration`: Sync storage (`Google Drive`, `Local Folder`, `Server DB`), 7 color themes, language (`EN`), tiered hardware add-ons (`Printer` active, `Plotter Suite` Rs 30,000 + 18% GST up to 24" continuous paper, `Projector Suite` Rs 55,000 + 18% GST direct fabric projection) |
| [`unnamed (6).webp`](file:///a:/TailorMaster/references/unnamed%20%286%29.webp) | 142 KB | Image — **Gen 2** | `Settings Console` / `Owner Profile`: license key, variant (`printer`), expiration, sign-in audit history; mentions `"Google Play Console Demo Account"` (confirming Android/mobile app) |
| [`unnamed (7).webp`](file:///a:/TailorMaster/references/unnamed%20%287%29.webp) | 142 KB | Image — **Duplicate** | **Byte-for-byte identical copy of `unnamed (6).webp`** (SHA-256 `5A00BED9...40D129`) |
| [`unnamed (8).webp`](file:///a:/TailorMaster/references/unnamed%20%288%29.webp) | 28 KB | Image — **Gen 2** | `Boutique Suite` / `Boutique Profile`: Logo, GST, PAN, Mobile/WhatsApp, socials, address, hours, UPI ID, Holiday Calendar; right-rail map of full ERP modules (`Staff & Attendance`, `Customers & Bookings`, `Orders & Design`, `Inventory & Stock`, `Sales & POS Billing`, `P&L & Analytics`, `Utilities & Branches`) |
| [`unnamed (9).webp`](file:///a:/TailorMaster/references/unnamed%20%289%29.webp) | 151 KB | Image — **Gen 2** | `Boutique Billing`: `A4 Paper` / `Thermal` live preview, `From Catalog` / `Stitch` / `Retail` line items, `Quick Add Customer's Past Items`, GST rate, discount (`₹` / `%`), advance payment & mode, Print + WhatsApp sharing, Terms & Return Policy |

> **Audio Note:** `Demo.mp4` contains an AAC audio track (`mp4a`), but local audio-extraction/transcription tools (`ffmpeg`, `whisper`) were not installed on this machine. All visual content of the 62.5s video was sampled every 0.5s (125 frames across 5 contact sheets) and verified with 25 full-resolution 4K screenshots; no screen after `61.5s` introduced new UI (frame diff at `62.47s` was `1.20`). If `Demo.mp4` contains spoken commentary with extra requirements, we can transcribe it once `ffmpeg`/a transcriber is available.

### 2.2 Extracted 4K Video Screenshots (`references/demo_screenshots/`)
All 25 key screenshots extracted from `Demo.mp4` (3840×2160 lossless PNG, 37.9 MB total) are saved in [`a:\TailorMaster\references\demo_screenshots`](file:///a:/TailorMaster/references/demo_screenshots):

| # | Screenshot | Timestamp | What It Captures |
| ---: | --- | ---: | --- |
| 01 | [`01_blouse_catalog_main.png`](file:///a:/TailorMaster/references/demo_screenshots/01_blouse_catalog_main.png) | 0.0s | Main blouse catalog (`All`, `3 Dart`, `4 Dart`, `Princess`, `Katori`, `Sabyasachi`; `Total Items 58`) & Front/Back technical sketch |
| 02 | [`02_sleeve_default_tab.png`](file:///a:/TailorMaster/references/demo_screenshots/02_sleeve_default_tab.png) | 2.5s | Sleeve picker (`Total Items 35`: Elbow, 3/4th, Full, Cap, Short, Basic, Double puff) |
| 03 | [`03_neck_default_tab.png`](file:///a:/TailorMaster/references/demo_screenshots/03_neck_default_tab.png) | 4.0s | Necks picker (`Front Necks` / `Back Necks`, `Default Necks` / `Model Necks`, 10 items) |
| 04 | [`04_patches_tab.png`](file:///a:/TailorMaster/references/demo_screenshots/04_patches_tab.png) | 6.0s | Patches picker (`Patch Model 1`, `Patch Model 2`) |
| 05 | [`05_model_sleeve_victorius.png`](file:///a:/TailorMaster/references/demo_screenshots/05_model_sleeve_victorius.png) | 11.0s | Live sketch update: `Victorius Sleeve` |
| 06 | [`06_model_sleeve_pliegues.png`](file:///a:/TailorMaster/references/demo_screenshots/06_model_sleeve_pliegues.png) | 12.0s | Live sketch update: `Pliegues Sleeve` |
| 07 | [`07_model_sleeve_double_puff.png`](file:///a:/TailorMaster/references/demo_screenshots/07_model_sleeve_double_puff.png) | 13.5s | Live sketch update: `Double Puff Sleeve` |
| 08 | [`08_model_sleeve_scrolled_list.png`](file:///a:/TailorMaster/references/demo_screenshots/08_model_sleeve_scrolled_list.png) | 15.5s | Clean sleeve list scroll showing Victorius, Pliegues, Double puff (other sleeves seen in contact sheet at 16.0s: Middle phrill, Water Fall, Angel, Origami Short, Umbrella Model 1, Umbrella) |
| 09 | [`09_front_neck_v_square_pentagon.png`](file:///a:/TailorMaster/references/demo_screenshots/09_front_neck_v_square_pentagon.png) | 19.5s | Front necks (`Square`, `V`, `Pantagon` [sic], `Round Square`, `3 Point Curve`) |
| 10 | [`10_back_neck_model_necks.png`](file:///a:/TailorMaster/references/demo_screenshots/10_back_neck_model_necks.png) | 25.5s | Back necks `Model Necks` (`Total Items 20`: Pentagon, Square, V, Pot, 3 Point Curve Shape, Square Round) |
| 11 | [`11_back_neck_pot_neck_variations.png`](file:///a:/TailorMaster/references/demo_screenshots/11_back_neck_pot_neck_variations.png) | 29.5s | Back `Pot Neck 1–6` cutout variations (`Pot Neck 2` live sketch) |
| 12 | [`12_color_picker_bar.png`](file:///a:/TailorMaster/references/demo_screenshots/12_color_picker_bar.png) | 32.5s | Solid color picker (hue strip + tint/shade bar) filling Front & Back sketch |
| 13 | [`13_fabric_texture_upload_1.png`](file:///a:/TailorMaster/references/demo_screenshots/13_fabric_texture_upload_1.png) | 40.5s | Fabric swatch textures + `Choose File` / `Upload` custom fabric mapped to sketch |
| 14 | [`14_fabric_texture_upload_2.png`](file:///a:/TailorMaster/references/demo_screenshots/14_fabric_texture_upload_2.png) | 41.5s | Custom uploaded printed fabric preview clipped to blouse outline |
| 15 | [`15_3d_mode_entry_boat_neck.png`](file:///a:/TailorMaster/references/demo_screenshots/15_3d_mode_entry_boat_neck.png) | 45.0s | `3 Dart Boat Neck FO`, `Collars` / `Back Drops` tabs visible, blue `3D` toggle button |
| 16 | [`16_3d_view_front.png`](file:///a:/TailorMaster/references/demo_screenshots/16_3d_view_front.png) | 46.0s | 3D preview mode (front/angled rotatable mesh) + `Technical View` toggle |
| 17 | [`17_3d_view_back_buttons.png`](file:///a:/TailorMaster/references/demo_screenshots/17_3d_view_back_buttons.png) | 47.5s | 3D preview mode rotated to back view (showing buttons) |
| 18 | [`18_3d_view_princess_cut.png`](file:///a:/TailorMaster/references/demo_screenshots/18_3d_view_princess_cut.png) | 49.5s | `Princess` tab (`Total Items 22`: FO/BO × WP/WOP variants) with 3D preview |
| 19 | [`19_customer_details_form.png`](file:///a:/TailorMaster/references/demo_screenshots/19_customer_details_form.png) | 52.5s | `Customer Details` (+ `GST Details`, `Payment Details`), `New`/`Old Customer`, Customer ID, order/delivery dates |
| 20 | [`20_measurement_form_filled.png`](file:///a:/TailorMaster/references/demo_screenshots/20_measurement_form_filled.png) | 55.0s | 13-field Blouse Measurement Form (default Size 38 values), `Get Pattern`, `Save`, `Clear`, `Trial Measurement` |
| 21 | [`21_measurement_size_dropdown.png`](file:///a:/TailorMaster/references/demo_screenshots/21_measurement_size_dropdown.png) | 56.5s | Standard size preset dropdown: `Size - 28` through `Size - 46` (step 1) |
| 22 | [`22_measurement_size_40_filled.png`](file:///a:/TailorMaster/references/demo_screenshots/22_measurement_size_40_filled.png) | 57.5s | Auto-filled `Size - 40` measurements prior to clicking `Get Pattern` |
| 23 | [`23_pattern_generated_toast.png`](file:///a:/TailorMaster/references/demo_screenshots/23_pattern_generated_toast.png) | 58.0s | Generated Pattern Page immediately after click (`Data Added Successfully!` toast) |
| 24 | [`24_pattern_pieces_and_customization.png`](file:///a:/TailorMaster/references/demo_screenshots/24_pattern_pieces_and_customization.png) | 59.0s | **Core Screen:** 16-field `Customization Form` + 4 drafted blouse pieces on an inch grid + `Cut Pattern` button |
| 25 | [`25_pattern_pieces_zoom_inspect.png`](file:///a:/TailorMaster/references/demo_screenshots/25_pattern_pieces_zoom_inspect.png) | 61.5s | Pattern grid cursor interaction check (same final state as #24) |

---

## 3. End-to-End Product Flow

```mermaid
flowchart LR
    A["Sign In / Guest / Offline Mode"] --> B["Select Garment Category\n(Blouse, Churidar, Kids...)"]
    B --> C["Configure Style\n(Base Cut + Sleeve + Front/Back Neck\n+ Collar / Backdrop / Patch)"]
    C --> D["Visual Preview\n(2D Technical Sketch, Color,\nCustom Fabric Photo, Optional 3D)"]
    D --> E["Customer Profile\n(New or Existing Repeat Customer\n+ Order & Delivery Date)"]
    E --> F["Measurements Input\n(Size 28-46 Preset, Decimal Entry,\nTrial Adjustments, Validation)"]
    F --> G["Parametric Drafting Engine\n(Calculates Exact Pattern Geometry\n& Layout in Real Units)"]
    G --> H["Interactive Customization\n(Edit Neck Broad, Darts, Patti,\nArmhole, Side/Hook Seam, Live Re-draft)"]
    H --> I["Fabric Nesting & Export\n(On-Screen Marking Guide, A4 Tiled PDF,\nA0/Roll PDF, Projector, PLT/DXF/Laser)"]
    I --> J["Optional Boutique Suite\n(Save Order, Print/WhatsApp Bill,\nTrack Delivery & Alterations)"]
```

---

## 4. Deep Breakdown of Every Functional Area

### 4.1 Garment Catalog & Modular Style Builder
The app does **not** store static pre-drawn patterns for every combination (that would explode combinatorially: `58 bases × 35 sleeves × 10 front necks × 20 back necks = 406,000+` combinations!). Instead, it composes a **base bodice block** with **modular component slots**:

- **Garment Categories (observed in Gen 2):** `Blouse`, `Churidar`, `Kids` (extensible to Kurti/Kameez, Salwar, Palazzo, Straight Pant, Lehenga/Skirt, Saree Petticoat, Uniforms, Men's Shirt/Kurta later).
- **Blouse Base Families (observed):**
  - `3 Dart` (cross-cut / basic single-belt)
  - `4 Dart` (Bombay / Madras cut with 4th side-waist dart)
  - `Princess` (`Total Items 22` — e.g., Boat Neck, Deep Neck, WP/WOP)
  - `Katori` (single/double katori bust cup drafting)
  - `Sabyasachi` (designer princess/yoke hybrid silhouette)
- **Domain Shorthand Glossary:**
  - `FO` = **Front Open** (hook/eye placket down center front; adds hook seam allowance)
  - `BO` = **Back Open** (hook/eye placket down center back)
  - `WP` = **With Patti** (separate waist belt / cross-patti yoke piece)
  - `WOP` = **Without Patti** (continuous front panel to hem)
- **Component Slots (observed):**
  - **Sleeve** (`35` items): Basic, Short, Cap, Elbow, 3/4th, Full, Double Puff, Victorius, Pliegues, Middle Phrill, Water Fall, Angel, Origami Short, Umbrella (Model 1 / standard), etc.
  - **Front Neck** (`Default Necks` & `Model Necks`): Round, Curved V, V, Square, Round Square, Glass, Matka, Pan, Pentagon, 3 Point Curve, Without Neck, etc.
  - **Back Neck** (`Default Necks` & `Model Necks`, `20+` items): All defaults + Pot Neck 1–6, cutout & keyhole variants.
  - **Collars** (visible in Gen 2 & 3D-mode tab bar).
  - **Backdrops / Back Cutouts** (Gen 2): Diamond, A Cut, Wing Cutout (`Model 15`), Half-moon (`Model 5`), etc.
  - **Patches** (Gen 1): Decorative overlay templates (`Patch Model 1`, `Patch Model 2`).
- **Surface Art / Design Tools (Gen 2 — optional add-on module):**
  - `Applique` (`.plt` vector motifs with inch dimensions, e.g., `7.00 × 10.00`)
  - `Maggam Works` (embroidery/beadwork placement templates)
  - `Saree Paintings` (`.png` / line art templates with inch dimensions)
  - `Necks` (decorative neckline artwork)
- **UX Helpers:** Search bar, **voice search**, filter chips, `Latest`, `Free Patterns`, `+ New` (custom saved styles).

### 4.2 Visual Preview (2D Flat Sketch, Fabric & Color, 3D)
- **2D Technical Sketch:** `Both` / `Front View` / `Back View` (on mobile: swipeable Front ↔ Back card with breadcrumb summary of selected base + sleeve + front neck + back neck).
- **Color Fill:** Continuous hue + shade/tint slider + `Clear Color`.
- **Fabric Texture Upload:** Built-in fabric swatches + upload/camera-capture a photo of the customer's actual saree/fabric, tiled/clipped inside the garment silhouette so the customer can approve how the cut looks before cutting!
- **3D Preview (Later Phase):** Rotatable garment mesh showing neckline/back opening/buttons (`3D` ↔ `Technical View` toggle). Note: in the Gen 1 demo video, the 3D view used a preset clay mesh (even showing back buttons on a Front Open boat neck). For our app, 2D accurate technical sketches are P0; real 3D preview is a Phase 6 nice-to-have.

### 4.3 Customer Details & Order Tracking
- Toggle between **`New Customer`** (auto-generates Customer ID like `TT030-003`) and **`Old Customer`** (search by name/phone, auto-load saved measurement profile & past orders!).
- Fields observed: Customer ID, Name, Email, Phone Number, Address, Order Date, Expected Delivery Date.
- Related tabs observed: `GST Details`, `Payment Details` (advance/balance).

### 4.4 Measurement Input System (Observed Exact Fields)
From [`20_measurement_form_filled.png`](file:///a:/TailorMaster/references/demo_screenshots/20_measurement_form_filled.png), [`21_measurement_size_dropdown.png`](file:///a:/TailorMaster/references/demo_screenshots/21_measurement_size_dropdown.png), and [`22_measurement_size_40_filled.png`](file:///a:/TailorMaster/references/demo_screenshots/22_measurement_size_40_filled.png), here are **all 13 blouse measurement inputs** and the exact preset values visible:

| # | Measurement Field | Default (≈ Size 38) | `Size - 40` Preset | Unit | Notes / Purpose |
| ---: | --- | ---: | ---: | --- | --- |
| 1 | `Length` | `14` | `15` | in | Ready blouse length (back high-shoulder point to hem) |
| 2 | `Upper Chest` | `38` | `40` | in | Chest circumference above bust apex |
| 3 | `Center Chest` | `38` | `40` | in | Full bust circumference at apex |
| 4 | `Shoulder Width` | `2.5` | `2.5` | in | Finished shoulder strap width |
| 5 | `Sleeve Length` | `7` | `7` | in | Shoulder point to sleeve hem |
| 6 | `Sleeve Round` | `12.5`* | `12.5`* | in | Sleeve opening circumference |
| 7 | `Middle Hand Round` | `13` | `13.5`* | in | Upper arm / bicep circumference |
| 8 | `Front Neck Height` | `7` | `7` | in | Front neck drop measured vertically or diagonally |
| 9 | `Back Neck Height` | `10` | `10` | in | Back neck drop |
| 10 | `Waist Loose` | `32` | `34` | in | Finished waist circumference |
| 11 | `Front Dart Point` | `9.5` | `10` | in | High-shoulder point down to bust apex |
| 12 | `Full Shoulder` | `15` | `15.5`* | in | Full back shoulder tip-to-tip |
| 13 | `Armhole Round` | `17` | `18` | in | Total armscye circumference around shoulder joint |

*\*Trailing digit was slightly clipped in the reference app's narrow input box (`12.!`, `13.!`, `15.!`, likely `.5`). Confirmed by cross-checking the pattern grid geometry below.*

- **Preset Dropdown:** `Size - 28` through `Size - 46` (1-inch steps, 19 sizes). Selecting a size auto-fills all 13 fields as a starting template, which the tailor can override for individual body asymmetry.
- **Buttons:** `Get Pattern`, `Save`, `Clear`, `Trial Measurement` (spelled `Trail Measurment` in ref — stores/retrieves trial-fitted revisions!).
- **What we should add for mobile excellence:**
  - **Inches ↔ Centimeters** toggle (store internally in exact **mm** or float **inches** with zero rounding drift).
  - **Visual measurement guide illustration** next to the focused input field (tap `Front Dart Point` → highlights shoulder-to-apex on a clean body diagram!).
  - **Tailor-friendly keypad** with quick `.25`, `.5`, `.75` buttons.
  - **Live validation warnings** (e.g., Waist > Chest unusual, Back Neck > Length impossible, Armhole Round mismatch with derived chest/shoulder).
  - **Garment-specific dynamic forms** (e.g., Churidar adds Hip, Crotch/Aasan, Knee, Calf, Ankle/Mohri, Churi extra length, Top Length, Slit height).

### 4.5 Core IP: Parametric Drafting Engine & Customization Form
From [`24_pattern_pieces_and_customization.png`](file:///a:/TailorMaster/references/demo_screenshots/24_pattern_pieces_and_customization.png) (`Pattern Page / 3 Dart Basic Blouse Back Open`, `Size - 40`), here are **all 16 customization parameters** and the exact geometry verified straight off the `0–21.5" × 0–42"` drafting grid:

#### Customization Form Parameters (Observed)
| Parameter | Observed (`Size - 40`, BO) | Editable? | Geometric Role (Verified on Grid) |
| --- | ---: | --- | --- |
| `Front Dart Distance` | `3` | Yes | Offset distance guiding front dart positioning / spacing |
| `Middle Dart Height` | `2.5` | Yes | Height of main lower bust dart (`17.0` → `19.5` = `2.5"`) |
| `Middle Dart Width` | `1.4` | Yes | Half-width of main lower dart leg on each side (`2 × 1.4 = 2.8"` intake) |
| `Back Neck Broad` | `3.5` | Yes | Width/curve allowance shaping back neckline opening |
| `Front Neck Broad` | `3.5` | Yes | Width/curve allowance shaping front neckline opening |
| `Front Hook Side Height` | `2` | Yes | Vertical rise/shaping at front center-hook edge |
| `Patti Hook Side Height` | `4` | Yes | Cross-patti height on the center-hook edge (matches `17 - 13 = 4.0"`!) |
| `Patti Stitch Side Height` | `1.5` | Yes | Shaping/drop parameter for cross-patti side-seam edge *(confirm exact formula with master tailor)* |
| `Side Seam` | `2` | Yes | Extra side-seam allowance margin added outside stitch line (`10 → 12` = `2.0"`) |
| `Hook Seam` | `0` | Yes | Center hook/eye placket allowance (`0"` for Back Open; non-zero e.g. `0.5"` for Front Open) |
| `Armhole Round` | `18` | Yes | Target armscye curve length (cross-checked against sleeve cap curve!) |
| `Full Shoulder` | `15.5`* | **Read-only** | Carried from Measurement Form (`15.5"` in gray box) |
| `Armhole Height` | `6.12`* | **Read-only** | Computed armhole depth (`16.0 - 6.12 ≈ 9.88"` matches back underarm line!) |
| `Half Shoulder` | `5.75`* | **Read-only** | Reduced half-shoulder accounting for deep back neck (`7.75 - 2.0 = 5.75"` — prevents shoulder slip!) |
| `Arm Stitch Height` | `3.5` | Yes | Sleeve cap height (`40.0 - 36.5 = 3.5"`!) |
| `Shoulder Shape` | `Straight` | Dropdown | Controls shoulder slope/shape (e.g., Straight vs Sloped) |
| `Front Without` / `Back Without` | Unchecked | Checkboxes | *Exact meaning ambiguous in demo (likely without seam allowance, lining, or dart) — confirm with tailor.* |

#### Exact Piece Layout Verified on `Size - 40` Drafting Grid (`1 minor cell = 1"`, `1 major = 5"`)

```text
Y (inches)
40 ┼        ╭──────────────╮          ← SLEEVE (crown peak Y=40.0, cap height 3.5")
36 ┼  ╲    ╱                ╲    ╱    ← bicep line Y=36.5, width X=0..20.5"
32 ┼    ╲──────────────────────╱      ← hem Y=32.0, width 16.5" (12.5" + 2+2" seam), notches at 4.0, 10.25, 16.5
   │
31 ┼      ┌──┐                        ← FRONT (top cut Y=31.0, stitch Y=30.5; shoulder strap X≈2.75..5.75)
25 ┼  ────┘  └──────┐   ┌─┐           ← armhole line Y=25.0, armhole dart toward apex
21 ┼        •       │   │ │           ← bust apex (X=4.0, Y=21.0 = 31 - 10")
17 ┼──╮    /|\     ╱    └─┘           ← main dart (X=4.0, height=2.5", leg spread ±1.4")
   │
16 ┼      ┌──┐                        ← BACK (top cut Y=16.0, stitch Y=15.5; height=15+0.5+0.5=16")
13 ┼      │  │           ┌────┐       ← CROSS PATTI (rotated 90°: X=13..17 width 4.0", Y=2..13 length 11.0")
10 ┼      │  └──────┬─┐  )    │       ← underarm Y=9.88 (16-6.12"), chest stitch X=10.0, cut X=12.0 (+2")
 6 ┼  ────┘         │ │  )    │       ← back neck drop Y=6.0 (16 - 10")
 0 ┼────────────────┴─┘  └────┘       ← hem cut Y=0.0, stitch Y=0.5, waist stitch X=9.5 (34/4 + 1" dart), cut X=11.5
   0    5    10   15   20   X (inches)
```

> **Crucial Domain Note — Mathematical Formulas Are Only the Starting Point:** Indian blouse drafting varies regionally (South Indian vs Mumbai/Madras vs Kolkata/North Indian fits, deep-neck shoulder reduction curves, high-bust vs full-bust cup sizing, front armhole scoop depth, churidar bias stretch). Our drafting engine **must** expose formulas as **clean, versioned, configurable template profiles** validated physically by cutting and stitching real test blouses across sizes 28–46!

### 4.6 Cutting Markings Delivery Modes (Hardware Matrix)
The **real magic** of the app is getting accurate markings onto real cloth — for both small home tailors and big automated boutiques:

| Output Mode | Hardware Needed | Priority | How It Works |
| --- | --- | :---: | --- |
| **1. Interactive Marking Guide** | Phone only (measuring tape + chalk!) | **P0 (MVP)** | Shows each piece cleanly with step-by-step callout dimensions from reference fold/edge (`0 → A → B → C`), curve offsets, dart angles, notch distances, plus toggleable grid. Zero printer needed! |
| **2. Tiled A4 / A3 PDF** | Standard home/office printer | **P0 (MVP)** | Splits full-scale 1:1 pattern across pages with exact `72 pt/in` coordinates, `1"×1"` & `5 cm×5 cm` verification square, crop marks, glue tabs, and tile map (`R1C1`..`RnCm`). |
| **3. Large-Format PDF (A0 / 24" Roll)** | Local print shop | **P1** | Exports single continuous full-scale sheet nested for 24" or 36" roll printing. |
| **4. Projector Mode** | Mini overhead projector + phone/tablet (HDMI/cast) | **P2** | Full-screen black/white high-contrast vector view with thick bright cutting lines, movable/rotatable pieces, and **4-corner keystone/homography calibration grid** matched to a physical cutting mat! |
| **5. Plotter / Laser Export** | Pen plotter (`.plt` HPGL) or Laser / CAD (`.dxf`, `.svg`) | **P2** | True-scale absolute-coordinate vector export with separate **Cut**, **Stitch**, **Text/Notch**, and **Dart** layers. |
| **6. WhatsApp / File Share** | Built-in share sheet | **P0** | Send PDF / marking summary / invoice straight to a cutting master or customer. |

### 4.7 Boutique Suite / ERP Ecosystem (Observed in Gen 2 — Later Phases)
From [`unnamed (5).webp`](file:///a:/TailorMaster/references/unnamed%20%285%29.webp)–[`unnamed (9).webp`](file:///a:/TailorMaster/references/unnamed%20%289%29.webp), TailorTrix expands beyond pattern drafting into full boutique management:
- **Setup:** Boutique Profile (logo, GST, PAN, address, hours, UPI ID, social links, holiday calendar), Staff & Attendance.
- **CRM:** Customers & Bookings.
- **Workflow:** Orders & Design tracking (status pipeline: Measured → Cut → Stitched → Trial → Ready → Delivered).
- **Logistics:** Inventory & Stock (fabrics, linings, threads, buttons, laces, cups).
- **Billing / POS:** Live preview (`A4 Paper` / `Thermal` 58mm/80mm), item sources (`From Catalog` / `Stitch` / `Retail`), `Quick Add Customer's Past Items`, GST rate, discount (`₹`/`%`), advance & payment mode, Terms & Return Policy, Print & WhatsApp invoice share.
- **Reports:** P&L & Analytics, Utilities & Branches.
- **System Config:** Storage sync (`Local Folder`, `Google Drive`, `Server DB`), 7 color themes (`Classic`, `Ocean Breeze`, `Lavender Dream`, `Sage & Sand`, `Royal & Gold`, `Peach Fizz`, `Blush & Berry`), Multi-language (`EN` + regional languages).
- **Licensing Tiers:** `Printer`, `Plotter Suite`, `Projector Suite` (+ `Laser` variant).

### 4.8 Defects & UX Gaps Found in Reference (We Will Fix These)
| Observed Issue in Reference (`Demo.mp4` / Gen 1) | Why It Matters | Our Improvement |
| --- | --- | --- |
| Narrow textboxes clip decimals (`12.!`, `13.!`, `15.!`, `5.7!`, `6.12`) | Tailors cannot verify `15.5"` vs `15.25"` — **dangerous before cutting silk!** | Full-width readable inputs with decimal-friendly mobile keypad + clear unit labels |
| Open center-front contour on Front pattern piece (`X=0` vertical line missing) | Plotters, lasers, and SVG fills break on unclosed paths | Strict invariant: **every cut piece is a mathematically closed contour**, validated by automated tests |
| Typos in UI (`Measurment`, `Trail Measurment`, `Pantagon Neck`, `VARITEY`) | Reduces trust in precision software | Consistent proofread copy & localization keys |
| No grainline, fold-line, seam-line vs cut-line legend, or notch/piece labels on grid | Beginners confuse stitch line vs cutting line or cut bias wrong (crucial for churidar!) | Standard CAD annotations: distinct dashed stitch line, solid cut line, grainline arrow, `FOLD` label, piece name, cut quantity (`CUT 2`) |
| 3D preview showed back buttons on a Front Open (`FO`) boat neck | Mismatched visual preview misleads customers | Single source of truth driving both technical sketch and cutting pattern (and 3D later) |
| Desktop split-pane layout | Unusable directly on a 6" smartphone screen | Mobile-first stepped wizard on phone; adaptive two-pane layout on tablet/landscape |
| Ambiguous `Front Without` / `Back Without` checkboxes | Unclear what gets excluded | Explicit labels with tooltips (e.g., `"Exclude seam allowance"`, `"Hide dart guides"`, etc.) |
| Clipped `"Cut Patt"` button at 100% scale | Awkward responsiveness | Responsive action bar + bottom sticky CTA |

---

## 5. How We Will Build This Entire Software (Architecture Blueprint)

### 5.1 Recommended Architecture Principle: **Pure Core Engine + Thin Mobile Shell**
The pattern-drafting math must **never** live inside UI widgets. Separate the system into clean, testable layers:

```mermaid
flowchart TB
    subgraph UI["Mobile App Shell (Phone & Tablet)"]
        Wiz["Design Wizard & Catalog"]
        Meas["Smart Measurement Form\n(Presets, Visual Guides, Voice)"]
        Canvas["Interactive Pattern Canvas\n(Zoom/Pan, Live Edit, Callouts)"]
        Proj["Projector Calibration Mode\n(4-Corner Homography)"]
        Boutique["Orders, Customers & Billing\n(Phase 5)"]
    end

    subgraph Core["Pure Parametric CAD Core (Zero UI Deps, 100% Unit-Tested)"]
        Rules["Garment Template Registry\n(Blouse, Churidar, Kids...)"]
        Mods["Component Modifiers\n(Neck, Sleeve, Backdrop, Collar)"]
        Solver["Drafting Solver\n(Measurements + Overrides → Curves)"]
        IR["Canonical Pattern IR\n(Closed Paths, Layers, Notches, Text)"]
        Nest["Fabric Layout / Nesting Engine\n(36''/44''/60'', Fold & Bias Rules)"]
        Valid["Geometry Validator\n(Closed Loops, Curve Lengths, Fit Checks)"]
    end

    subgraph Export["Output & Hardware Adapters"]
        Guide["Step-by-Step Marking Guide"]
        PDF["True-Scale PDF Engine\n(A4/A3 Tiled, A0 Roll, 72 pt/in)"]
        Vec["Vector Serializers\n(HPGL .plt, DXF-AAMA, SVG)"]
    end

    subgraph Data["Offline-First Data Layer"]
        Local["Local SQLite DB + File Cache"]
        Sync["Optional Cloud Sync\n(Auth, Backup, Google Drive / Server DB)"]
    end

    UI --> Core
    Core --> Export
    UI --> Data
    Core --> Data
```

### 5.2 Key Technical Decisions (Options to Confirm in Next Step)

| Area | Option A (Recommended Baseline) | Option B | Notes |
| --- | --- | --- | --- |
| **Mobile Framework** | **Flutter (Dart)** — single codebase for Android, iOS, Tablet, Windows Desktop & Web; native 60fps `CustomPainter` for crisp vector CAD & projector rendering; rock-solid offline `Drift`/SQLite & exact PDF generation (`pdf` package) | **React Native (Expo / TypeScript)** — great if you want JS/TS ecosystem, `react-native-svg` / Skia canvas, fast web sharing | Compare team familiarity in planning step; both can build this cleanly. Flutter excels for CAD-canvas precision, multi-platform desktop+tablet+mobile parity (like TailorTrix itself!), and projector full-screen output. |
| **Unit System (Internal)** | **Millimeters (`double`)** or exact **inches (`double`)** stored with 4 decimal precision, converted purely at UI display time | Dual stored values (avoid — risks drift!) | Pick **mm** internally (ISO/DXF/PDF friendly) and default display to **inches** for Indian tailors, with instant `in ↔ cm` toggle! |
| **Curve Representation** | **Cubic Bézier segments + polylines** with exact arc-length sampling (`armholeLength == sleeveCapLength ± tolerance`!) | Raw dense point lists | Cubic Béziers guarantee buttery-smooth curves at any zoom/plotter scale AND enable exact armhole-to-sleeve-cap matching! |
| **Pattern Composition** | **Anchor-point modular graph**: base block publishes anchors (`shoulderNeck`, `shoulderTip`, `armholeBottom`, `centerFrontNeck`, `waistSide`, `bustApex`), and sleeve/neck/backdrop plugins attach & splice cleanly onto those anchors | Separate hardcoded file per combo | Only modular anchors scale to 50+ blouses × 35+ sleeves × 30+ necks × churidar/kids without duplicating math! |
| **Fabric Nesting** | Start with **deterministic manual-drag + template auto-pack** (respecting fold edge, grainline, and 45° bias for churidar); add automated bounding-box / NFP bin-packing in Phase 3 | Heavy genetic nesting on day 1 (overkill for 4–6 pieces) | Also outputs estimated **fabric meterage** (`0.80m`, `1.00m`, `1.25m`, etc.)! |
| **Projector Calibration** | Interactive **4-point perspective warp (3×3 homography matrix)** projected onto a cutting mat grid (`1"×1"` / `5 cm×5 cm`) with saved calibration profiles per projector height | Manual pinch-zoom only (fails if projector tilts even 2°) | Mobile connects via USB-C/HDMI adapter or screen cast; high-contrast mode (white/cyan/neon lines on pure black background, or bold black on white for dark fabrics!). |
| **Plotter / Laser Export** | Direct **HPGL `.plt`** (`1 plotter unit = 0.025 mm = 1/40 mm`, i.e., `1016 units/in`) + **DXF R12 / AAMA** (separate layers for `CUT`, `SEAM`, `DART`, `GRAIN`, `NOTCH`, `TEXT`) + **SVG** | PDF only (blocks hardware tiers) | Clean IR makes writing SVG, PDF, PLT, and DXF straightforward pure serializers (<300 LOC each). |
| **Backend & Offline** | **Offline-first local SQLite** + optional **Firebase** or **Supabase** (Auth, Cloud Firestore/Postgres sync, Cloud Storage for fabric photos & exported PDFs) | Online-only API | Tailoring shops frequently have spotty internet; drafting & viewing saved customers **must work 100% offline**. |
| **Voice Input / Search** | On-device Speech-to-Text (`speech_to_text`) for hands-free measurement dictation while holding a measuring tape! | Typing only | Huge real-world UX win on mobile. |

### 5.3 Proposed Core Data Model

```mermaid
erDiagram
    BOUTIQUE ||--o{ USER : employs
    BOUTIQUE ||--o{ CUSTOMER : serves
    BOUTIQUE ||--o{ FABRIC_SWATCH : stores
    CUSTOMER ||--o{ MEASUREMENT_PROFILE : has
    CUSTOMER ||--o{ ORDER : places
    GARMENT_TEMPLATE ||--o{ PATTERN_DRAFT : generates
    STYLE_COMPONENT }o--o{ PATTERN_DRAFT : composes
    ORDER ||--o{ PATTERN_DRAFT : contains
    MEASUREMENT_PROFILE ||--o{ PATTERN_DRAFT : feeds
    PATTERN_DRAFT ||--o{ EXPORT_JOB : produces
    ORDER ||--o| INVOICE : bills

    CUSTOMER {
        string id PK
        string customerCode
        string name
        string phone
        string email
        string address
    }
    MEASUREMENT_PROFILE {
        string id PK
        string customerId FK
        string garmentCategory
        string label "Regular / Trial 1 / Wedding"
        json measurementsMm
        string presetSize
        datetime updatedAt
    }
    GARMENT_TEMPLATE {
        string id PK
        string category "blouse | churidar | kids"
        string family "3_dart | 4_dart | princess | katori | sabyasachi"
        string openType "FO | BO | closed"
        bool hasPatti
        string formulaVersion
        json defaultParams
    }
    STYLE_COMPONENT {
        string id PK
        string slot "sleeve | front_neck | back_neck | collar | backdrop | patch"
        string name
        json geometryDef
        string thumbnailAsset
    }
    PATTERN_DRAFT {
        string id PK
        string orderId FK
        string templateId FK
        json selectedComponentIds
        json baseMeasurementsMm
        json customizationOverridesMm
        json fabricConfig "colorHex, swatchId, widthMm, biasFlag"
        json generatedPatternIR
        datetime createdAt
    }
    EXPORT_JOB {
        string id PK
        string patternDraftId FK
        string format "guide | pdf_tiled | pdf_roll | plt | dxf | svg | projector"
        json settings
        string outputPath
    }
    ORDER {
        string id PK
        string customerId FK
        string status "draft | measured | cut | stitched | trial | delivered"
        date orderDate
        date expectedDeliveryDate
    }
    INVOICE {
        string id PK
        string orderId FK
        string invoiceNo
        decimal subtotal
        decimal gstRate
        decimal discount
        decimal advancePaid
        string paymentMode
    }
```

### 5.4 Mobile-First UX Adaptation (Do NOT Clone Desktop Split-Pane)
On a **6-inch phone**, cramming a catalog + sketch + 16 inputs + pattern grid side by side will fail. Instead:
- **Phone (Portrait):** Clean **5-step progress flow** with sticky bottom CTA (`1. Style` → `2. Preview` → `3. Customer` → `4. Measure` → `5. Pattern & Export`), plus full-screen zoomable Pattern Canvas with a collapsible **bottom sheet** for live `Customization` adjustments!
- **Tablet / Foldable / Landscape:** Automatically upgrades to the **two-pane studio layout** (left controls/inputs, right live sketch or pattern grid) just like Gen 2 TailorTrix!
- **Shop-Floor Ergonomics:** Large tap targets (≥48dp), numeric keypad with `.25`/`.5`/`.75` quick keys, undo/redo on pattern tweaks, pinch-zoom with live ruler ticks, high-contrast outdoor/projector modes, instant WhatsApp share.

---

## 6. Phased Development Roadmap

| Phase | Scope | Exit Criteria |
| --- | --- | --- |
| **Phase 0: Drafting Spec & Validation** | Lock exact mathematical formulas & regional fit rules with a real tailor master for `3-Dart Blouse` (FO/BO, WP/WOP), sizes `28–46`, basic sleeve & round neck. Verify physically on paper + cloth! | Written formula spec + physical test garment approved across at least 3 sizes (e.g., 32, 36, 40) |
| **Phase 1: Core Mobile MVP** | Project scaffold, offline DB, `Customer` + `MeasurementProfile` (`Size 28–46` + decimals + `in/cm` + visual body guide), `3-Dart Blouse` parametric engine + closed-contour validator, `Customization Form` live re-draft, **On-Screen Step-by-Step Marking Guide**, **True-Scale Tiled A4/A3 PDF** w/ calibration square & WhatsApp share | Cut a real blouse from a tiled A4 PDF printout where the `1"×1"` / `5cm×5cm` square measures exact on a steel ruler! |
| **Phase 2: Full Blouse Catalog & Preview** | Add `4-Dart`, `Princess`, `Katori`, `Sabyasachi` templates; modular `Sleeve` (15–35 styles), `Front/Back Neck` (30+ shapes), `Collars`, `Backdrops`, `Patches`; live 2D technical sketch, color picker & custom fabric photo overlay; Trial Measurement history | All blouse styles compose cleanly on both preview **and** exported cut pattern with verified armhole-to-sleeve-cap matching |
| **Phase 3: Churidar, Kurtis & Kids** | Add `Churidar` pant (45° bias flag + miyani gusset + knee/calf/ankle/churi length), `Kameez/Kurti`, `Salwar`, `Palazzo`, `Straight Pant`, and `Kids` starter templates; fabric-width layout nesting + yardage calculator | Accurate bias-cut & straight-cut pattern generation with fabric meterage estimates |
| **Phase 4: Pro Hardware Outputs** | **Projector Cutting Mode** (high-contrast themes, rotation/pan, 4-corner homography calibration grid, saved projector presets), **A0 / 24" Roll PDF**, **HPGL `.plt`**, **DXF-AAMA**, **SVG** exports, Design Tools (`Applique` / `Maggam` / `Painting` templates) | Verified 1:1 projected square on cutting mat & `.plt`/`.dxf` opened cleanly in CAD/plotter viewer |
| **Phase 5: Boutique Suite & Cloud** | Optional Auth + Cloud Sync (Firebase/Supabase + Google Drive backup), Order status workflow, `POS Billing` (`A4`/`Thermal`, GST, advance, WhatsApp), Inventory & Stock, Staff/Attendance, P&L Analytics, multi-language UI (English + regional Indian languages), 7 color themes, tiered feature flags | Full offline-resilient boutique ops + verified cloud backup/restore |
| **Phase 6: Smart & 3D Enhancements** | Real parametric 3D draping preview, voice-guided measurement dictation, AI photo-to-blouse style matcher, AI fit-correction suggestions from trial feedback | Delighters layered on top of rock-solid drafting accuracy |

---

## 7. Biggest Risks & Open Questions to Resolve Before Planning

### Top Technical & Domain Risks
1. **Drafting Fit Accuracy (Highest Risk!):** Bad math ruins expensive silk sarees. Mitigation: automated geometry invariants (closed contours, armhole length ≈ sleeve cap curve length, seam allowance consistency, dart intake balance) **plus** physical paper-cut & stitched-garment sign-off across small/medium/plus sizes.
2. **True-Scale Printing Drift:** Phone PDF viewers often default to *"Fit to Page"* (~94–96% scale!). Mitigation: embed a bold **`CHECK THIS SQUARE: 5 cm × 5 cm / 2" × 2"`** warning banner on Page 1 and clear print-at-100% instructions.
3. **Regional Fit Differences:** South Indian, Mumbai, Kolkata, and North Indian tailors use different default neck drops, deep-neck shoulder reductions, and ease values. Mitigation: support customizable **Boutique Fit Presets** (`Tight / Regular / Loose`, regional defaults, custom default `Side Seam` & `Hook Seam`).
4. **Curve Complexity on Model Sleeves & Cutouts:** Decorative sleeves (Victorius, Pliegues, Origami, Umbrella) need *slash-and-spread* / pleat-allowance geometry — not just decorative sketch lines! Mitigation: start with structural sleeves first, then author algorithmic slash-and-spread transforms per model sleeve.
5. **Churidar & Bias Grainlines:** Cutting a churidar on the straight grain twists and restricts movement. Mitigation: enforce grainline & `45° BIAS` annotations plus rotation locks in the nesting engine.

### Open Questions to Decide Before Writing Design & Implementation Plans
1. **MVP Scope:** Should V1 focus strictly on **Pattern Drafting + Cutting Markings** (leaner, faster launch), or include basic **Orders & Billing** from day one?
2. **Platform Priority:** Android-first, or Android + iOS simultaneously? Should tablets (10–13" — great for cutting tables!) be first-class in V1?
3. **Tech Stack Preference:** **Flutter** (recommended for cross-platform canvas/PDF/desktop parity) or **React Native (Expo / TypeScript)**?
4. **App Brand & Aesthetic:** Keep the working name `TailorMaster` or choose a final brand name? Preferred theme direction (calm Navy & Gold like Gen 2, Maroon studio like Gen 1, or custom multi-theme)?
5. **Output Hardware Priority for V1:** Which outputs are must-have at launch — **On-screen Marking Guide + Tiled A4 PDF**, **Projector Mode**, **Plotter `.plt`/`.dxf`**, or **Laser**?
6. **Garment Rollout Order:** Blouse (3-Dart → 4-Dart → Princess → Katori → Sabyasachi) → Churidar/Kurti → Kids — or do you need Churidar in V1 as well?
7. **Languages:** English only for V1, or regional languages (e.g., Telugu, Tamil, Hindi, Kannada, Malayalam) from the start?
8. **Business Model / Multi-Tenancy:** Personal/single-boutique tool first, or multi-boutique SaaS app with subscription/license tiers (`Printer`, `Projector`, `Plotter`)?
9. **Drafting Formula Source:** Do you have an existing master tailor / printed drafting chart / formula sheets to verify exact calculations (including exact meaning of `Front Without` / `Back Without` and `Patti Stitch Side Height`)?
10. **Cloud & Auth:** Offline-only local storage for V1, or cloud login + backup (e.g., Firebase/Supabase) from day one?
