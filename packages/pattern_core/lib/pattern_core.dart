/// Pure Dart parametric garment pattern drafting and CAD engine
/// for TailorMaster.
///
/// Zero Flutter imports — reusable across mobile, tablet, desktop, CLI,
/// and automated test sweeps.
library;

// Math kernel
export 'src/math/cubic_bezier.dart';
export 'src/math/homography.dart';
export 'src/math/offset_curve.dart';
export 'src/math/polygon_ops.dart';
export 'src/math/solvers.dart';
export 'src/math/units.dart';
export 'src/math/vec2.dart';

// Canonical Pattern IR (ASTM D6673-aligned layers)
export 'src/ir/annotations.dart';
export 'src/ir/contour_path.dart';
export 'src/ir/marking_step.dart';
export 'src/ir/pattern_document.dart';
export 'src/ir/pattern_piece.dart';

// Standard data & fit presets
export 'src/data/fit_presets.dart';
export 'src/data/standard_blouse_sizes.dart';

// Drafting engine & blouse builders
export 'src/drafting/blouse/blouse_helpers.dart';
export 'src/drafting/blouse/blouse_inputs.dart';
export 'src/drafting/blouse/blouse_parts.dart';
export 'src/drafting/blouse/four_dart_blouse.dart';
export 'src/drafting/blouse/katori_blouse.dart';
export 'src/drafting/blouse/princess_blouse.dart';
export 'src/drafting/blouse/sabyasachi_blouse.dart';
export 'src/drafting/blouse/three_dart_blouse.dart';
export 'src/drafting/drafting_engine.dart';
export 'src/drafting/marking_guide_generator.dart';
export 'src/drafting/necks/neck_shapes.dart';
export 'src/drafting/sleeves/sleeve_base.dart';

// Dedicated Blueprint Marking Engine
export 'src/marking/curve_plotter.dart';
export 'src/marking/geometry_extractors.dart';
export 'src/marking/marking_engine.dart';
export 'src/marking/marking_models.dart';
export 'src/marking/piece_marking_builders.dart';

// Exporters & layout planners
export 'src/export/dxf_exporter.dart';
export 'src/export/fabric_nester.dart';
export 'src/export/hpgl_exporter.dart';
export 'src/export/pdf_tile_planner.dart';
export 'src/export/svg_exporter.dart';

// Validation & diagnostics
export 'src/validation/diagnostics.dart';
export 'src/validation/geometry_validator.dart';
export 'src/validation/measurement_validator.dart';
