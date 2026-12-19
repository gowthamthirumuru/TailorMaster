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

// Validation & diagnostics
export 'src/validation/diagnostics.dart';
export 'src/validation/geometry_validator.dart';
export 'src/validation/measurement_validator.dart';
