import 'package:meta/meta.dart';

import '../math/polygon_ops.dart';
import '../validation/diagnostics.dart';
import 'marking_step.dart';
import 'pattern_piece.dart';

/// Complete output emitted by the parametric drafting engine.
///
/// Serves as the single source of truth for the interactive Pattern Canvas,
/// Marking Guide, Tiled/Roll PDF, Projector Mode, SVG, HPGL `.plt`, and DXF.
@immutable
class PatternDocument {
  const PatternDocument({
    required this.id,
    required this.title,
    required this.garmentCategory,
    required this.templateId,
    required this.formulaVersion,
    required this.pieces,
    this.markingSteps = const [],
    this.diagnostics = const [],
    this.computedMetricsMm = const {},
    this.metadata = const {},
  });

  final String id;
  final String title;
  final String garmentCategory;
  final String templateId;
  final String formulaVersion;
  final List<PatternPiece> pieces;
  final List<MarkingStep> markingSteps;
  final List<PatternDiagnostic> diagnostics;

  /// Key shared metrics (e.g. `armholeRound`, `sleeveCapArc`, `armholeHeight`,
  /// `effectiveHalfShoulder`, `cupDelta`).
  final Map<String, double> computedMetricsMm;

  /// Extra display metadata (e.g. `presetSize`, `opening`, `hasPatti`).
  final Map<String, String> metadata;

  bool get hasErrors =>
      diagnostics.any((d) => d.severity == DiagnosticSeverity.error);

  bool get hasWarnings =>
      diagnostics.any((d) => d.severity == DiagnosticSeverity.warning);

  BoundingBox boundingBox() {
    if (pieces.isEmpty) {
      return const BoundingBox(minX: 0, minY: 0, maxX: 0, maxY: 0);
    }
    var box = pieces.first.boundingBox();
    for (final piece in pieces.skip(1)) {
      box = box.union(piece.boundingBox());
    }
    return box;
  }

  PatternPiece? pieceById(String pieceId) {
    for (final p in pieces) {
      if (p.id == pieceId) return p;
    }
    return null;
  }
}
