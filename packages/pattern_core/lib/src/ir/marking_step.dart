import 'package:meta/meta.dart';

import 'contour_path.dart';
import '../math/vec2.dart';

/// One chalk-marking instruction for the zero-hardware On-Screen Marking Guide.
@immutable
class MarkingStep {
  const MarkingStep({
    required this.stepNumber,
    required this.pieceId,
    required this.title,
    required this.instruction,
    this.referenceAnchor,
    this.targetAnchor,
    this.dimensionMm,
    this.highlightPath,
    this.highlightPoint,
    this.tip,
  });

  final int stepNumber;
  final String pieceId;
  final String title;
  final String instruction;
  final String? referenceAnchor;
  final String? targetAnchor;
  final double? dimensionMm;
  final ContourPath? highlightPath;
  final Vec2? highlightPoint;
  final String? tip;
}
