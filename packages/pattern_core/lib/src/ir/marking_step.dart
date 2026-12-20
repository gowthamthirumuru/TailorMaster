import 'package:meta/meta.dart';

import '../marking/marking_models.dart';
import '../math/vec2.dart';
import 'contour_path.dart';

/// One chalk-marking step emitted by the Blueprint Marking Engine.
///
/// Groups closely related measurements from the same anchor corner onto a single
/// scannable card while keeping curves, darts, and final checks crisp & exact.
@immutable
class MarkingStep {
  const MarkingStep({
    required this.stepNumber,
    required this.pieceId,
    required this.title,
    required this.instruction,
    this.stableId,
    this.actionType = MarkingActionType.straightLine,
    this.startFromText,
    this.shortAction,
    this.allowanceNote,
    this.referenceAnchor,
    this.targetAnchor,
    this.dimensionMm,
    this.highlightPath,
    this.highlightPoint,
    this.tip,
    this.measureRows = const [],
    this.primitives = const [],
    this.completedSoFar = const [],
    this.curvePoints = const [],
    this.diagonalGuide,
    this.verifyChecks = const [],
  });

  final int stepNumber;
  final String pieceId;
  final String title;
  final String instruction;

  /// Semantic persistent ID (e.g., `'back:v2:neck_curve'`) so checkmarks survive
  /// unit switches and precision toggles without misaligning on step-number edits.
  final String? stableId;
  final MarkingActionType actionType;
  final String? startFromText;
  final String? shortAction;
  final String? allowanceNote;
  final String? referenceAnchor;
  final String? targetAnchor;
  final double? dimensionMm;
  final ContourPath? highlightPath;
  final Vec2? highlightPoint;
  final String? tip;

  /// Compact scannable measurement rows (`label` · `value` · `direction`).
  final List<MarkingMeasureRow> measureRows;

  /// Exact geometric overlays drawn boldly for the current step.
  final List<MarkingGuidePrimitive> primitives;

  /// Progressive build-up primitives accumulated from earlier steps of this piece.
  final List<MarkingGuidePrimitive> completedSoFar;

  /// Exact numbered ruler-offset dots for curved seams.
  final List<CurvePlotPoint> curvePoints;

  /// Exact 45° corner bisector hit for armhole & neckline curves.
  final DiagonalGuide? diagonalGuide;

  /// Final tape-measure verification checklist (populated on Verify & Cut step).
  final List<MarkingCheckItem> verifyChecks;

  /// Stable persistence key used by `studioSessionProvider.completedMarkingSteps`.
  String get key => stableId ?? '$pieceId:$stepNumber';

  /// Returns a copy with [completedSoFar] populated by the Marking Engine.
  MarkingStep withCompleted(List<MarkingGuidePrimitive> completed) =>
      MarkingStep(
        stepNumber: stepNumber,
        pieceId: pieceId,
        title: title,
        instruction: instruction,
        stableId: stableId,
        actionType: actionType,
        startFromText: startFromText,
        shortAction: shortAction,
        allowanceNote: allowanceNote,
        referenceAnchor: referenceAnchor,
        targetAnchor: targetAnchor,
        dimensionMm: dimensionMm,
        highlightPath: highlightPath,
        highlightPoint: highlightPoint,
        tip: tip,
        measureRows: measureRows,
        primitives: primitives,
        completedSoFar: completed,
        curvePoints: curvePoints,
        diagonalGuide: diagonalGuide,
        verifyChecks: verifyChecks,
      );
}
