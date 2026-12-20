import 'package:meta/meta.dart';

import '../ir/annotations.dart';
import '../ir/contour_path.dart';
import '../ir/marking_step.dart';
import '../math/polygon_ops.dart';
import '../math/units.dart';
import '../math/vec2.dart';

/// Density preset for numbered curve-plotting dots emitted by the Marking Engine.
enum MarkingPrecision {
  /// Optimal 4–5 guide dots + true 45° corner diagonal for fast chalk marking.
  standard(label: 'Standard', interiorDots: 4, maxErrorMm: 1.5, maxDots: 7),

  /// High-precision 6–8 guide dots for steep designer necks & shaped seams.
  high(label: 'Precision', interiorDots: 6, maxErrorMm: 1.0, maxDots: 9);

  const MarkingPrecision({
    required this.label,
    required this.interiorDots,
    required this.maxErrorMm,
    required this.maxDots,
  });

  final String label;
  final int interiorDots;
  final double maxErrorMm;
  final int maxDots;
}

/// High-level category driving badge icons and visual emphasis in the UI.
enum MarkingActionType { setupBox, straightLine, plotCurve, dart, verifyCut }

/// Visual role for a single rendered primitive inside a marking step diagram.
enum MarkingLineStyle {
  solidCurrent,
  dashedReference,
  foldRibbon,
  curveGuide,
  curveGuideAlt,
  rulerLeader,
  completedGhost,
}

/// Named reference corner on a piece's rectangular Master Box (`A`, `B`, `C`, `D`).
@immutable
class MarkingCornerRef {
  const MarkingCornerRef({
    required this.id,
    required this.label,
    required this.position,
    this.isOrigin = false,
  });

  final String id;
  final String label;
  final Vec2 position;
  final bool isOrigin;
}

/// Compact scannable measurement row inside a grouped anchor-corner card.
@immutable
class MarkingMeasureRow {
  const MarkingMeasureRow({
    required this.label,
    required this.valueMm,
    required this.valueText,
    required this.direction,
    this.refId,
  });

  final String label;
  final double valueMm;
  final String valueText;
  final String direction;
  final String? refId;
}

/// Sealed geometric primitive rendered by `MarkingDiagramPainter`.
@immutable
sealed class MarkingGuidePrimitive {
  const MarkingGuidePrimitive();
}

@immutable
class MarkingSegmentPrimitive extends MarkingGuidePrimitive {
  const MarkingSegmentPrimitive({
    required this.from,
    required this.to,
    required this.style,
    this.dimensionMm,
    this.dimensionLabel,
    this.arrowOffsetPx = 14.0,
    this.showDimensionArrows = false,
  });

  final Vec2 from;
  final Vec2 to;
  final MarkingLineStyle style;
  final double? dimensionMm;
  final String? dimensionLabel;
  final double arrowOffsetPx;
  final bool showDimensionArrows;
}

@immutable
class MarkingCurvePrimitive extends MarkingGuidePrimitive {
  const MarkingCurvePrimitive({
    required this.path,
    required this.style,
    this.totalArcMm,
    this.label,
  });

  final ContourPath path;
  final MarkingLineStyle style;
  final double? totalArcMm;
  final String? label;
}

@immutable
class MarkingPointPrimitive extends MarkingGuidePrimitive {
  const MarkingPointPrimitive({
    required this.position,
    this.label,
    this.isOrigin = false,
    this.isStopMark = false,
    this.isCornerDiamond = false,
    this.index,
  });

  final Vec2 position;
  final String? label;
  final bool isOrigin;
  final bool isStopMark;
  final bool isCornerDiamond;
  final int? index;
}

@immutable
class MarkingDartPrimitive extends MarkingGuidePrimitive {
  const MarkingDartPrimitive({
    required this.dart,
    required this.style,
    this.showLabels = true,
  });

  final DartAnnotation dart;
  final MarkingLineStyle style;
  final bool showLabels;
}

@immutable
class MarkingNotchPrimitive extends MarkingGuidePrimitive {
  const MarkingNotchPrimitive({
    required this.notch,
    this.style = MarkingLineStyle.solidCurrent,
  });

  final NotchMark notch;
  final MarkingLineStyle style;
}

/// Exact numbered chalk dot along a curved seam, expressed as easy ruler
/// offsets (`along →` + `offset ↓/↑`) from a straight reference edge.
@immutable
class CurvePlotPoint {
  const CurvePlotPoint({
    required this.id,
    required this.index,
    required this.position,
    required this.refAxisLabel,
    required this.alongLabel,
    required this.offsetLabel,
    required this.alongDistanceMm,
    required this.offsetDistanceMm,
    required this.alongStart,
    required this.alongEnd,
    required this.leaderStart,
    required this.leaderEnd,
    this.tag = '',
    this.isCornerVertex = false,
    this.isSecondary = false,
  });

  /// Stable check-off ID (e.g. `'back:v2:neck_curve:dot1'`).
  final String id;
  final int index;
  final Vec2 position;
  final String refAxisLabel;
  final String alongLabel;
  final String offsetLabel;
  final double alongDistanceMm;
  final double offsetDistanceMm;
  final Vec2 alongStart;
  final Vec2 alongEnd;
  final Vec2 leaderStart;
  final Vec2 leaderEnd;

  /// Short label prefix such as `'1'`, `'F1'`, or `'B2'`.
  final String tag;

  /// True for sharp vertices on Square, Sweetheart, Matka, Pan, Pentagon, Glass.
  final bool isCornerVertex;

  /// Distinguishes back sleeve cap dots (cyan/teal) from front dots (emerald).
  final bool isSecondary;
}

/// Exact mathematical intersection of a 45° corner bisector ray with a curve.
@immutable
class DiagonalGuide {
  const DiagonalGuide({
    required this.corner,
    required this.cornerLabel,
    required this.curvePoint,
    required this.distanceMm,
  });

  final Vec2 corner;
  final String cornerLabel;
  final Vec2 curvePoint;
  final double distanceMm;
}

/// Final tape-measure verification row shown on a piece's Verify & Cut step.
@immutable
class MarkingCheckItem {
  const MarkingCheckItem({
    required this.label,
    required this.valueMm,
    required this.valueText,
    this.note,
  });

  final String label;
  final double valueMm;
  final String valueText;
  final String? note;
}

/// Complete marking blueprint for one pattern piece.
@immutable
class PieceMarkingPlan {
  const PieceMarkingPlan({
    required this.pieceId,
    required this.pieceName,
    required this.cutInstruction,
    required this.isCutOnFold,
    required this.grainType,
    required this.masterBox,
    required this.originCorner,
    required this.corners,
    required this.steps,
    required this.verifyChecks,
  });

  final String pieceId;
  final String pieceName;
  final String cutInstruction;
  final bool isCutOnFold;
  final GrainType grainType;
  final BoundingBox masterBox;
  final Vec2 originCorner;
  final List<MarkingCornerRef> corners;
  final List<MarkingStep> steps;
  final List<MarkingCheckItem> verifyChecks;
}

/// Top-level output of [MarkingEngine.generate].
@immutable
class MarkingGuidePlan {
  const MarkingGuidePlan({
    required this.documentId,
    required this.unit,
    required this.precision,
    required this.version,
    required this.pieces,
  });

  final String documentId;
  final DisplayUnit unit;
  final MarkingPrecision precision;
  final String version;
  final List<PieceMarkingPlan> pieces;

  /// Flattened ordered list across all pieces in recommended cutting order.
  List<MarkingStep> get allSteps => [for (final p in pieces) ...p.steps];

  PieceMarkingPlan? pieceById(String id) {
    for (final p in pieces) {
      if (p.id == id) return p;
    }
    return null;
  }
}

extension _PiecePlanId on PieceMarkingPlan {
  String get id => pieceId;
}
