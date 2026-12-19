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
- **Phase 0 — Complete:** Git repo, Dart 3.9 pub workspace, `pattern_core` & `tailormaster` scaffolds, strict lints, core deps, starter branded shell (`Royal Navy & Gold`), and GitHub Actions CI.
- **Next:** Phase 1 — Geometry kernel, exact unit conversions, canonical Pattern IR & validators.
