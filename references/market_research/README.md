# TailorMaster Market Research & Design Spec Archive (Phase 1A — Track A)

This folder stores the complete **`195`-model** blouse design encyclopedia researched from public tailoring references, existing TailorTrix demo clues, and original TailorMaster signature silhouettes (`★`).

> **Copyright & APK Policy:** All third-party screenshots saved inside `<category>/_screenshots/` are strictly for **internal engineering & tailoring-accuracy research**. They must **never** be bundled into the shipping Android/iOS APK. Phase 2 realistic previews will be original copyright-free assets built from these specs.

## Directory Structure

```text
references/market_research/
├── README.md
├── MASTER_CATALOG_INDEX.md       # Full 195-model index table & tier counts
├── blouses/                      # 27 construction families + compatibility matrix
│   ├── README.md
│   ├── _screenshots/
│   └── <model_id>/DESIGN_SPEC.md
├── sleeves/                      # 42 sleeve styles
├── necks/                        # 48 front & back necklines (incl. Pot 1..6)
├── collars/                      # 18 collar styles
├── backdrops/                    # 34 back cutouts, straps & closures
└── patches/                      # 26 patches, yokes & border panels
```

## Quick Links
- [Master Catalog Index (`195` Models)](./MASTER_CATALOG_INDEX.md)
- [Blouses (`27`)](./blouses/README.md)
- [Sleeves (`42`)](./sleeves/README.md)
- [Necklines (`48`)](./necks/README.md)
- [Collars (`18`)](./collars/README.md)
- [Back Drops & Cutouts (`34`)](./backdrops/README.md)
- [Patches & Panels (`26`)](./patches/README.md)

## Next Phase (Sub-Phase 1B)
Use each `<model_id>/DESIGN_SPEC.md` directly to expand `packages/pattern_core` (`catalog_registry.dart`, modular drafting generators, ASTM L8/L11 templates, and automated stress audit coverage across all `195` designs).
