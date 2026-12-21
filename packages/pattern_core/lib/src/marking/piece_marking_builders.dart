import '../ir/annotations.dart';
import '../ir/marking_step.dart';
import '../ir/pattern_document.dart';
import '../ir/pattern_piece.dart';
import '../math/tailor_fractions.dart';
import '../math/units.dart';
import '../math/vec2.dart';
import 'curve_plotter.dart';
import 'geometry_extractors.dart';
import 'marking_models.dart';
import 'specialized_marking_builders.dart';

/// Builds the sweet-spot `PieceMarkingPlan` for any supported pattern piece.
///
/// Exact step counts (grouped by anchor corner — zero tap fatigue!):
/// - `back`: 6 steps
/// - `front` (3-Dart / 4-Dart): 7 steps
/// - `sleeve` (all 10 styles): 5 steps
/// - `cross_patti` / `sabya_belt`: 3 steps
/// - `princess_center` / `sabya_center` / `princess_side` / `sabya_side`: 4 steps
/// - `katori_cup` / `katori_side`: 4 steps
/// - `bias_strip`: 2 steps
PieceMarkingPlan buildPieceMarkingPlan({
  required PatternDocument document,
  required PatternPiece piece,
  required DisplayUnit unit,
  bool useFractions = false,
  required MarkingPrecision precision,
}) {
  final box = piece.boundingBox();
  final bl = Vec2(box.minX, box.minY);
  final tl = Vec2(box.minX, box.maxY);
  final tr = Vec2(box.maxX, box.maxY);
  final br = Vec2(box.maxX, box.minY);
  final corners = [
    MarkingCornerRef(
      id: 'A',
      label: 'Bottom-Left',
      position: bl,
      isOrigin: true,
    ),
    MarkingCornerRef(id: 'B', label: 'Top-Left', position: tl),
    MarkingCornerRef(id: 'C', label: 'Top-Right', position: tr),
    MarkingCornerRef(id: 'D', label: 'Bottom-Right', position: br),
  ];

  final specialized = buildSpecializedMarkingSteps(
    doc: document,
    piece: piece,
    unit: unit,
    useFractions: useFractions,
  );
  final rawBuilt = specialized ?? switch (piece.id) {
    'back' => _buildBackSteps(document, piece, unit, precision, useFractions: useFractions),
    'front' => _buildFrontSteps(document, piece, unit, precision, useFractions: useFractions),
    'sleeve' => _buildSleeveSteps(document, piece, unit, precision, useFractions: useFractions),
    'cross_patti' ||
    'sabya_belt' => _buildCrossPattiSteps(document, piece, unit, precision, useFractions: useFractions),
    'princess_center' ||
    'sabya_center' => _buildCenterPanelSteps(document, piece, unit, precision, useFractions: useFractions),
    'princess_side' || 'sabya_side' => _buildSidePanelSteps(
      document,
      piece,
      unit,
      precision,
      isKatori: false,
      useFractions: useFractions,
    ),
    'katori_cup' => _buildKatoriCupSteps(document, piece, unit, precision, useFractions: useFractions),
    'katori_side' => _buildSidePanelSteps(
      document,
      piece,
      unit,
      precision,
      isKatori: true,
      useFractions: useFractions,
    ),
    'bias_strip' => _buildBiasStripSteps(document, piece, unit, useFractions: useFractions),
    _ => _buildGenericSteps(piece, unit, useFractions: useFractions),
  };

  // Append Folded Canvas Cutout Guide when back piece carries ASTM L11 cutouts.
  final cutoutStep = piece.id == 'back'
      ? buildBackCutoutStep(
          piece: piece,
          stepNumber: rawBuilt.steps.length + 1,
          unit: unit,
          useFractions: useFractions,
        )
      : null;
  final built = cutoutStep == null
      ? rawBuilt
      : (
          steps: [...rawBuilt.steps, cutoutStep],
          checks: rawBuilt.checks,
        );

  // Accumulate `completedSoFar` progressively across steps so the diagram builds
  // cleanly line-by-line right before the tailor's eyes!
  final progressive = <MarkingStep>[];
  final accumulated = <MarkingGuidePrimitive>[];
  for (final step in built.steps) {
    progressive.add(step.withCompleted(List.unmodifiable(accumulated)));
    for (final p in step.primitives) {
      if (p is MarkingSegmentPrimitive &&
          p.style != MarkingLineStyle.rulerLeader &&
          p.style != MarkingLineStyle.dashedReference) {
        accumulated.add(
          MarkingSegmentPrimitive(
            from: p.from,
            to: p.to,
            style: p.style == MarkingLineStyle.foldRibbon
                ? MarkingLineStyle.foldRibbon
                : MarkingLineStyle.completedGhost,
          ),
        );
      } else if (p is MarkingCurvePrimitive &&
          p.style != MarkingLineStyle.rulerLeader) {
        accumulated.add(
          MarkingCurvePrimitive(
            path: p.path,
            style: MarkingLineStyle.completedGhost,
          ),
        );
      } else if (p is MarkingDartPrimitive) {
        accumulated.add(
          MarkingDartPrimitive(
            dart: p.dart,
            style: MarkingLineStyle.completedGhost,
            showLabels: false,
          ),
        );
      } else if (p is MarkingNotchPrimitive) {
        accumulated.add(
          MarkingNotchPrimitive(
            notch: p.notch,
            style: MarkingLineStyle.completedGhost,
          ),
        );
      }
    }
  }

  return PieceMarkingPlan(
    pieceId: piece.id,
    pieceName: piece.name,
    cutInstruction: piece.cutInstruction,
    isCutOnFold: piece.isCutOnFold,
    grainType: piece.grainType,
    masterBox: box,
    originCorner: bl,
    corners: corners,
    steps: progressive,
    verifyChecks: built.checks,
  );
}

({List<MarkingStep> steps, List<MarkingCheckItem> checks}) _buildBackSteps(
  PatternDocument doc,
  PatternPiece piece,
  DisplayUnit unit,
  MarkingPrecision precision, {
  bool useFractions = false,
}) {
  final box = piece.boundingBox();
  final m = doc.computedMetricsMm;
  final an = extractBodiceAnatomy(piece);
  String fmt(double mm) => formatDisplayMeasurement(mm, unit, useFractions: useFractions);
  final bl = Vec2(box.minX, box.minY);
  final tl = Vec2(box.minX, box.maxY);
  final shRed = m['shoulderReduction'] ?? 0.0;
  final backArmArc =
      m['backArmholeArc'] ?? sumSegmentLengths(an.armholeSegments);

  // Exact center-back line stops strictly at `an.centerNeckBottom` (never rises into neck air!).
  final centerLineStyle = piece.isCutOnFold
      ? MarkingLineStyle.foldRibbon
      : MarkingLineStyle.solidCurrent;

  // Neck curve dots relative to Top-Left corner B along top edge.
  final neckPoly = flattenSegments(an.neckSegments);
  final neckDots = sampleCurvePlotPoints(
    idPrefix: 'back:v2:neck',
    polyline: neckPoly,
    refOrigin: tl,
    axis: ReferenceAxis.horizontal,
    refAxisLabel: 'From Top-Left (B)',
    alongDirWord: 'Right →',
    offsetPosWord: 'Up ↑',
    offsetNegWord: 'Down ↓',
    unit: unit,
    useFractions: useFractions,
    precision: precision,
  );
  final neckCorner = Vec2(an.neckTop.x, an.centerNeckBottom.y);
  final neckDiag = findDiagonalCurveHit(
    corner: neckCorner,
    cornerLabel: 'Neck Box Corner',
    rayDirection: const Vec2(-1, 1),
    polyline: neckPoly,
  );

  // Armhole curve dots relative to shoulder tip X drop line.
  final armPoly = flattenSegments(an.armholeSegments);
  final armOrigin = Vec2(an.shoulderTip.x, an.shoulderTip.y);
  final armDots = sampleCurvePlotPoints(
    idPrefix: 'back:v2:armhole',
    polyline: armPoly,
    refOrigin: armOrigin,
    axis: ReferenceAxis.vertical,
    refAxisLabel: 'Down from Shoulder Tip (S)',
    alongDirWord: 'Down ↓',
    offsetPosWord: 'Right →',
    offsetNegWord: 'Left ←',
    unit: unit,
    useFractions: useFractions,
    precision: precision,
  );
  final armCorner = Vec2(an.shoulderTip.x, an.armholeEnd.y);
  final armDiag = findDiagonalCurveHit(
    corner: armCorner,
    cornerLabel: 'Armpit Corner',
    rayDirection: const Vec2(1, 1),
    polyline: armPoly,
  );

  final dart = piece.darts.firstOrNull;
  final backNotches = piece.notches
      .map((n) => MarkingNotchPrimitive(notch: n))
      .toList();

  final checks = <MarkingCheckItem>[
    MarkingCheckItem(
      label: 'Total Cut Width',
      valueMm: box.width,
      valueText: fmt(box.width),
      note: 'Includes side-seam reserve',
    ),
    MarkingCheckItem(
      label: 'Total Back Length',
      valueMm: box.height,
      valueText: fmt(box.height),
      note: 'Includes top & bottom margins',
    ),
    MarkingCheckItem(
      label: 'Neck Opening (W × D)',
      valueMm: an.neckWidthMm,
      valueText: '${fmt(an.neckWidthMm)} × ${fmt(an.neckDepthMm)}',
    ),
    MarkingCheckItem(
      label: 'Back Armhole Arc',
      valueMm: backArmArc,
      valueText: fmt(backArmArc),
      note: 'Stitch line',
    ),
    MarkingCheckItem(
      label: 'Side Seam Length',
      valueMm: an.sideSeamLengthMm,
      valueText: fmt(an.sideSeamLengthMm),
    ),
  ];

  final neckPath = pathFromSegments(an.neckSegments, id: 'back_neck_mark');
  final armPath = pathFromSegments(an.armholeSegments, id: 'back_arm_mark');
  final lowerPath = pathFromSegments(
    an.lowerWaistSegments,
    id: 'back_lower_mark',
  );

  return (
    checks: checks,
    steps: [
      // 1. Fold / Placket + Master Box (center line strictly ends at neckBottomY!)
      MarkingStep(
        stepNumber: 1,
        pieceId: piece.id,
        stableId: 'back:v2:setup_box',
        actionType: MarkingActionType.setupBox,
        title: piece.isCutOnFold
            ? 'Fold Cloth & Draw Back Box'
            : 'Draw Back Box & Placket Edge',
        startFromText: 'Bottom-Left Origin (A)',
        shortAction: 'Box ${fmt(box.width)} × ${fmt(box.height)}',
        allowanceNote: 'All box dimensions include cut seam margins',
        instruction: piece.isCutOnFold
            ? 'Fold lining lengthwise and align the FOLD edge along the left line. Draw a light box ${fmt(box.width)} wide × ${fmt(box.height)} tall, and mark the Center Back line stopping at ${fmt(an.centerEdgeHeightMm)} UP.'
            : 'Draw a light box ${fmt(box.width)} wide × ${fmt(box.height)} tall. The left edge holds the hook/eye placket allowance; mark Center Back UP to ${fmt(an.centerEdgeHeightMm)}.',
        dimensionMm: box.height,
        highlightPoint: an.centerNeckBottom,
        measureRows: [
          MarkingMeasureRow(
            label: 'Box Width (A → D)',
            valueMm: box.width,
            valueText: fmt(box.width),
            direction: '→ RIGHT',
          ),
          MarkingMeasureRow(
            label: 'Box Height (A → B)',
            valueMm: box.height,
            valueText: fmt(box.height),
            direction: '↑ UP',
          ),
          MarkingMeasureRow(
            label: 'Center Back Edge',
            valueMm: an.centerEdgeHeightMm,
            valueText: fmt(an.centerEdgeHeightMm),
            direction: '↑ Stop at Neck',
          ),
        ],
        primitives: [
          MarkingSegmentPrimitive(
            from: an.centerBottom,
            to: an.centerNeckBottom,
            style: centerLineStyle,
            dimensionMm: an.centerEdgeHeightMm,
            dimensionLabel: fmt(an.centerEdgeHeightMm),
            showDimensionArrows: true,
          ),
          MarkingSegmentPrimitive(
            from: bl,
            to: Vec2(box.maxX, box.minY),
            style: MarkingLineStyle.dashedReference,
            dimensionMm: box.width,
            dimensionLabel: fmt(box.width),
            showDimensionArrows: true,
          ),
          MarkingPointPrimitive(position: bl, label: 'A', isOrigin: true),
          MarkingPointPrimitive(position: an.centerNeckBottom, label: 'M'),
        ],
        tip:
            'Pre-shrink cotton lining (asthar) before folding. Cut lining first, then trace onto main fabric.',
      ),

      // 2. Neck Box + Neck Curve Plot Dots
      MarkingStep(
        stepNumber: 2,
        pieceId: piece.id,
        stableId: 'back:v2:neck_curve',
        actionType: MarkingActionType.plotCurve,
        title: 'Mark Back Neck Curve',
        startFromText: 'Top-Left Corner (B)',
        shortAction: 'Plot ${neckDots.length} dots & connect smoothly',
        instruction:
            'Mark neck width ${fmt(an.neckWidthMm)} RIGHT and depth ${fmt(an.neckDepthMm)} DOWN from (B). Plot the numbered dots below and connect smoothly (keep bottom 0.5" flat on fold so no beak forms).',
        dimensionMm: an.neckDepthMm,
        highlightPath: neckPath,
        highlightPoint: an.neckTop,
        diagonalGuide: neckDiag,
        curvePoints: neckDots,
        measureRows: [
          MarkingMeasureRow(
            label: 'Neck Width (B → N)',
            valueMm: an.neckWidthMm,
            valueText: fmt(an.neckWidthMm),
            direction: '→ RIGHT',
          ),
          MarkingMeasureRow(
            label: 'Neck Depth (B → M)',
            valueMm: an.neckDepthMm,
            valueText: fmt(an.neckDepthMm),
            direction: '↓ DOWN',
          ),
          if (neckDiag != null)
            MarkingMeasureRow(
              label: '45° Corner Diagonal',
              valueMm: neckDiag.distanceMm,
              valueText: fmt(neckDiag.distanceMm),
              direction: '↖ from Neck Corner',
            ),
        ],
        primitives: [
          MarkingSegmentPrimitive(
            from: tl,
            to: an.neckTop,
            style: MarkingLineStyle.dashedReference,
            dimensionMm: an.neckWidthMm,
            dimensionLabel: fmt(an.neckWidthMm),
            showDimensionArrows: true,
          ),
          MarkingSegmentPrimitive(
            from: an.neckTop,
            to: neckCorner,
            style: MarkingLineStyle.dashedReference,
          ),
          MarkingSegmentPrimitive(
            from: neckCorner,
            to: an.centerNeckBottom,
            style: MarkingLineStyle.dashedReference,
          ),
          if (neckPath != null)
            MarkingCurvePrimitive(
              path: neckPath,
              style: MarkingLineStyle.curveGuide,
              totalArcMm: sumSegmentLengths(an.neckSegments),
            ),
          MarkingPointPrimitive(position: an.neckTop, label: 'N'),
        ],
        tip:
            'Staystitch curved necklines right after cutting to stop stretching.',
      ),

      // 3. Shoulder, Slope & Armhole Depth Chest Line
      MarkingStep(
        stepNumber: 3,
        pieceId: piece.id,
        stableId: 'back:v2:shoulder_chest',
        actionType: MarkingActionType.straightLine,
        title: 'Shoulder, Slope & Chest Line',
        startFromText: 'Neck Top (N)',
        shortAction:
            'Shoulder ${fmt(an.shoulderWidthMm)} → Drop ${fmt(an.armholeDropMm)}',
        instruction:
            'From neck top (N), draw the shoulder line ${fmt(an.shoulderWidthMm)} RIGHT sloping DOWN by ${fmt(an.shoulderSlopeMm)} to (S). Drop ${fmt(an.armholeDropMm)} straight DOWN to draw the horizontal chest line across.',
        dimensionMm: an.shoulderWidthMm,
        highlightPoint: an.shoulderTip,
        measureRows: [
          MarkingMeasureRow(
            label: 'Shoulder Strap (N → S)',
            valueMm: an.shoulderWidthMm,
            valueText: fmt(an.shoulderWidthMm),
            direction: '→ RIGHT',
          ),
          MarkingMeasureRow(
            label: 'Shoulder Slope',
            valueMm: an.shoulderSlopeMm,
            valueText: fmt(an.shoulderSlopeMm),
            direction: '↓ DOWN at S',
          ),
          MarkingMeasureRow(
            label: 'Armhole Drop (S → Y)',
            valueMm: an.armholeDropMm,
            valueText: fmt(an.armholeDropMm),
            direction: '↓ DOWN',
          ),
        ],
        primitives: [
          MarkingSegmentPrimitive(
            from: an.neckTop,
            to: an.shoulderTip,
            style: MarkingLineStyle.solidCurrent,
            dimensionMm: an.shoulderWidthMm,
            dimensionLabel: fmt(an.shoulderWidthMm),
            showDimensionArrows: true,
          ),
          MarkingSegmentPrimitive(
            from: an.shoulderTip,
            to: armCorner,
            style: MarkingLineStyle.dashedReference,
            dimensionMm: an.armholeDropMm,
            dimensionLabel: fmt(an.armholeDropMm),
            showDimensionArrows: true,
          ),
          MarkingSegmentPrimitive(
            from: Vec2(box.minX, an.armholeEnd.y),
            to: an.underarmCorner,
            style: MarkingLineStyle.solidCurrent,
            dimensionMm: (an.underarmCorner.x - box.minX).abs(),
            dimensionLabel: fmt((an.underarmCorner.x - box.minX).abs()),
            showDimensionArrows: true,
          ),
          MarkingPointPrimitive(position: an.shoulderTip, label: 'S'),
        ],
        tip: shRed > 1.0
            ? 'Reduced by ${fmt(shRed)} for deep back neck to prevent shoulder slip.'
            : 'Full shoulder retained for boat / close neck support.',
      ),

      // 4. Armhole Curve Plot Dots + 2 Back Notches
      MarkingStep(
        stepNumber: 4,
        pieceId: piece.id,
        stableId: 'back:v2:armhole_curve',
        actionType: MarkingActionType.plotCurve,
        title: 'Mark Back Armhole Curve',
        startFromText: 'Shoulder Tip (S)',
        shortAction: 'Plot ${armDots.length} dots + snip 2 BACK notches',
        instruction:
            'From the vertical drop line at (S), plot the dots below and mark the 45° diagonal from the armpit corner. Blend into a smooth curve ending at the chest line, then mark 2 notches for BACK.',
        dimensionMm: armDiag?.distanceMm,
        highlightPath: armPath,
        highlightPoint: an.armholeEnd,
        diagonalGuide: armDiag,
        curvePoints: armDots,
        measureRows: [
          if (armDiag != null)
            MarkingMeasureRow(
              label: '45° Armpit Diagonal',
              valueMm: armDiag.distanceMm,
              valueText: fmt(armDiag.distanceMm),
              direction: '↗ from Armpit Corner',
            ),
          MarkingMeasureRow(
            label: 'Back Armhole Arc',
            valueMm: backArmArc,
            valueText: fmt(backArmArc),
            direction: 'Total stitch curve',
          ),
        ],
        primitives: [
          MarkingSegmentPrimitive(
            from: an.shoulderTip,
            to: armCorner,
            style: MarkingLineStyle.dashedReference,
          ),
          MarkingSegmentPrimitive(
            from: armCorner,
            to: an.armholeEnd,
            style: MarkingLineStyle.dashedReference,
          ),
          if (armPath != null)
            MarkingCurvePrimitive(
              path: armPath,
              style: MarkingLineStyle.curveGuide,
              totalArcMm: sumSegmentLengths(an.armholeSegments),
            ),
          ...backNotches,
        ],
        tip:
            'Keep a 0.375" flat run right at the underarm end so the side seam meets the sleeve smoothly.',
      ),

      // 5. Waist, Side Seam & Back Dart
      MarkingStep(
        stepNumber: 5,
        pieceId: piece.id,
        stableId: 'back:v2:waist_dart',
        actionType: MarkingActionType.dart,
        title: 'Side Seam, Hem & Back Dart',
        startFromText: 'Bottom-Left Origin (A)',
        shortAction: 'Join side seam + mark waist dart',
        instruction:
            'Connect the underarm corner straight down to the waist edge (${fmt(an.sideSeamLengthMm)}), then draw the bottom hem across. Mark the vertical back dart ${dart != null ? "${fmt(dart.centerBase.x - box.minX)} RIGHT of (A)" : "centered below shoulder"}.',
        dimensionMm: an.sideSeamLengthMm,
        highlightPoint: dart?.apex,
        measureRows: [
          MarkingMeasureRow(
            label: 'Side Seam Length',
            valueMm: an.sideSeamLengthMm,
            valueText: fmt(an.sideSeamLengthMm),
            direction: '↓ from Underarm',
          ),
          if (dart != null) ...[
            MarkingMeasureRow(
              label: 'Dart Center X',
              valueMm: dart.centerBase.x - box.minX,
              valueText: fmt(dart.centerBase.x - box.minX),
              direction: '→ RIGHT from A',
            ),
            MarkingMeasureRow(
              label: 'Dart Width × Height',
              valueMm: dart.intakeMm,
              valueText:
                  '${fmt(dart.intakeMm)} × ${fmt((dart.apex.y - dart.centerBase.y).abs())}',
              direction: '↑ from waist stitch',
            ),
          ],
        ],
        primitives: [
          MarkingSegmentPrimitive(
            from: an.underarmCorner,
            to: an.waistSideCorner,
            style: MarkingLineStyle.solidCurrent,
            dimensionMm: an.sideSeamLengthMm,
            dimensionLabel: fmt(an.sideSeamLengthMm),
            showDimensionArrows: true,
          ),
          if (lowerPath != null)
            MarkingCurvePrimitive(
              path: lowerPath,
              style: MarkingLineStyle.solidCurrent,
            ),
          if (dart != null)
            MarkingDartPrimitive(
              dart: dart,
              style: MarkingLineStyle.solidCurrent,
            ),
        ],
        tip:
            'End the dart smoothly to a point without backstitching so the back lies flat.',
      ),

      // 6. Verify Tape & Cut
      MarkingStep(
        stepNumber: 6,
        pieceId: piece.id,
        stableId: 'back:v2:verify_cut',
        actionType: MarkingActionType.verifyCut,
        title: 'Verify Back & Cut',
        startFromText: 'Full Back Piece',
        shortAction: piece.cutInstruction,
        instruction:
            'Double-check these tape measurements against your chalk outline before cutting along the outer line (never cut the Fold edge).',
        highlightPath: piece.cutContour,
        verifyChecks: checks,
        primitives: [
          MarkingCurvePrimitive(
            path: piece.cutContour,
            style: MarkingLineStyle.solidCurrent,
          ),
          ...backNotches,
        ],
        tip:
            'Draw 2–3 parallel let-out stitch lines inside the side-seam margin for easy future alterations.',
      ),
    ],
  );
}

({List<MarkingStep> steps, List<MarkingCheckItem> checks}) _buildFrontSteps(
  PatternDocument doc,
  PatternPiece piece,
  DisplayUnit unit,
  MarkingPrecision precision, {
  bool useFractions = false,
}) {
  final box = piece.boundingBox();
  final m = doc.computedMetricsMm;
  final an = extractBodiceAnatomy(piece);
  final isBias = piece.grainType == GrainType.crossBias45;
  final apex = piece.anchors['apex']?.position ?? box.center;
  final hookRise = (an.centerBottom.y - box.minY).abs();
  final frontArmArc =
      m['frontArmholeArc'] ?? sumSegmentLengths(an.armholeSegments);
  String fmt(double mm) => formatDisplayMeasurement(mm, unit, useFractions: useFractions);
  final tl = Vec2(box.minX, box.maxY);

  final neckPoly = flattenSegments(an.neckSegments);
  final neckDots = sampleCurvePlotPoints(
    idPrefix: 'front:v2:neck',
    polyline: neckPoly,
    refOrigin: tl,
    axis: ReferenceAxis.horizontal,
    refAxisLabel: 'From Top-Left (B)',
    alongDirWord: 'Right →',
    offsetPosWord: 'Up ↑',
    offsetNegWord: 'Down ↓',
    unit: unit,
    useFractions: useFractions,
    precision: precision,
  );
  final neckCorner = Vec2(an.neckTop.x, an.centerNeckBottom.y);
  final neckDiag = findDiagonalCurveHit(
    corner: neckCorner,
    cornerLabel: 'Neck Box Corner',
    rayDirection: const Vec2(-1, 1),
    polyline: neckPoly,
  );

  final armPoly = flattenSegments(an.armholeSegments);
  final armDots = sampleCurvePlotPoints(
    idPrefix: 'front:v2:armhole',
    polyline: armPoly,
    refOrigin: an.shoulderTip,
    axis: ReferenceAxis.vertical,
    refAxisLabel: 'Down from Shoulder Tip (S)',
    alongDirWord: 'Down ↓',
    offsetPosWord: 'Right →',
    offsetNegWord: 'Left ←',
    unit: unit,
    useFractions: useFractions,
    precision: precision,
  );
  final armCorner = Vec2(an.shoulderTip.x, an.armholeEnd.y);
  final armDiag = findDiagonalCurveHit(
    corner: armCorner,
    cornerLabel: 'Armpit Corner',
    rayDirection: const Vec2(1, 1),
    polyline: armPoly,
  );

  final lowerPoly = flattenSegments(an.lowerWaistSegments);
  final lowerDots = sampleCurvePlotPoints(
    idPrefix: 'front:v2:waist',
    polyline: lowerPoly,
    refOrigin: Vec2(box.minX, box.minY),
    axis: ReferenceAxis.horizontal,
    refAxisLabel: 'Along Bottom Baseline (A → D)',
    alongDirWord: 'Right →',
    offsetPosWord: 'Up ↑',
    offsetNegWord: 'Down ↓',
    unit: unit,
    useFractions: useFractions,
    precision: precision,
    fixedInteriorCount: 3,
  );

  final neckPath = pathFromSegments(an.neckSegments, id: 'front_neck_mark');
  final armPath = pathFromSegments(an.armholeSegments, id: 'front_arm_mark');
  final lowerPath = pathFromSegments(
    an.lowerWaistSegments,
    id: 'front_lower_mark',
  );
  final frontNotches = piece.notches
      .map((n) => MarkingNotchPrimitive(notch: n))
      .toList();

  final checks = <MarkingCheckItem>[
    MarkingCheckItem(
      label: 'Total Cut Width',
      valueMm: box.width,
      valueText: fmt(box.width),
    ),
    MarkingCheckItem(
      label: 'Total Front Height',
      valueMm: box.height,
      valueText: fmt(box.height),
    ),
    MarkingCheckItem(
      label: 'Front Armhole Arc',
      valueMm: frontArmArc,
      valueText: fmt(frontArmArc),
      note: 'Scooped deeper than Back',
    ),
    MarkingCheckItem(
      label: 'Apex (Right, Down)',
      valueMm: box.maxY - apex.y,
      valueText: '${fmt(apex.x - box.minX)}, ${fmt(box.maxY - apex.y)}',
    ),
    MarkingCheckItem(
      label: 'Side Seam Length',
      valueMm: an.sideSeamLengthMm,
      valueText: fmt(an.sideSeamLengthMm),
    ),
  ];

  final dartCount = piece.darts.length;
  final dartRows = <MarkingMeasureRow>[
    MarkingMeasureRow(
      label: 'Bust Apex X (Right)',
      valueMm: apex.x - box.minX,
      valueText: fmt(apex.x - box.minX),
      direction: '→ from Left Edge',
    ),
    MarkingMeasureRow(
      label: 'Bust Apex Y (Down)',
      valueMm: box.maxY - apex.y,
      valueText: fmt(box.maxY - apex.y),
      direction: '↓ from Shoulder Top',
    ),
    for (final d in piece.darts)
      MarkingMeasureRow(
        label: d.label ?? 'Dart',
        valueMm: d.intakeMm,
        valueText: fmt(d.intakeMm),
        direction:
            'Stop ${fmt((d.stitchStopPoint ?? d.apex).distanceTo(d.apex))} short',
      ),
  ];

  return (
    checks: checks,
    steps: [
      // 1. Grain & Master Box
      MarkingStep(
        stepNumber: 1,
        pieceId: piece.id,
        stableId: 'front:v2:setup_box',
        actionType: MarkingActionType.setupBox,
        title: isBias
            ? 'Align on 45° Cross Bias & Draw Box'
            : 'Align Straight Grain & Draw Box',
        startFromText: 'Bottom-Left Origin (A)',
        shortAction: 'Box ${fmt(box.width)} × ${fmt(box.height)}',
        instruction: isBias
            ? 'Place grain arrow parallel to the 45° bias diagonal for soft mold-to-body fit. Draw box ${fmt(box.width)} × ${fmt(box.height)}${hookRise > 1.0 ? ", lifting hook side UP ${fmt(hookRise)}" : ""}.'
            : 'Keep left center-front edge on ${piece.isCutOnFold ? "the FOLD (0° grain)" : "straight grain with placket"}. Draw box ${fmt(box.width)} × ${fmt(box.height)}${hookRise > 1.0 ? ", lifting hook side UP ${fmt(hookRise)}" : ""}.',
        dimensionMm: box.height,
        highlightPoint: an.centerBottom,
        measureRows: [
          MarkingMeasureRow(
            label: 'Box Width × Height',
            valueMm: box.width,
            valueText: '${fmt(box.width)} × ${fmt(box.height)}',
            direction: 'From A',
          ),
          if (hookRise > 1.0)
            MarkingMeasureRow(
              label: 'Hook-Side Rise',
              valueMm: hookRise,
              valueText: fmt(hookRise),
              direction: '↑ UP from A',
            ),
          MarkingMeasureRow(
            label: 'Center-Front Edge',
            valueMm: an.centerEdgeHeightMm,
            valueText: fmt(an.centerEdgeHeightMm),
            direction: '↑ Stop at Neck',
          ),
        ],
        primitives: [
          MarkingSegmentPrimitive(
            from: an.centerBottom,
            to: an.centerNeckBottom,
            style: piece.isCutOnFold
                ? MarkingLineStyle.foldRibbon
                : MarkingLineStyle.solidCurrent,
            dimensionMm: an.centerEdgeHeightMm,
            dimensionLabel: fmt(an.centerEdgeHeightMm),
            showDimensionArrows: true,
          ),
          if (piece.grainline != null)
            MarkingSegmentPrimitive(
              from: piece.grainline!.start,
              to: piece.grainline!.end,
              style: MarkingLineStyle.dashedReference,
            ),
          MarkingPointPrimitive(
            position: Vec2(box.minX, box.minY),
            label: 'A',
            isOrigin: true,
          ),
        ],
        tip: isBias
            ? 'Staystitch curves immediately so 45° bias edges never stretch!'
            : 'Straight cut uses less cloth (~0.85 m–1.0 m).',
      ),

      // 2. Front Neck Box + Plot Dots
      MarkingStep(
        stepNumber: 2,
        pieceId: piece.id,
        stableId: 'front:v2:neck_curve',
        actionType: MarkingActionType.plotCurve,
        title: 'Mark Front Neck Curve',
        startFromText: 'Top-Left Corner (B)',
        shortAction: 'Plot ${neckDots.length} dots & connect smoothly',
        instruction:
            'Mark neck width ${fmt(an.neckWidthMm)} RIGHT and depth ${fmt(an.neckDepthMm)} DOWN from (B). Plot each dot below and connect smoothly.',
        dimensionMm: an.neckDepthMm,
        highlightPath: neckPath,
        diagonalGuide: neckDiag,
        curvePoints: neckDots,
        measureRows: [
          MarkingMeasureRow(
            label: 'Neck Width (B → N)',
            valueMm: an.neckWidthMm,
            valueText: fmt(an.neckWidthMm),
            direction: '→ RIGHT',
          ),
          MarkingMeasureRow(
            label: 'Neck Depth',
            valueMm: an.neckDepthMm,
            valueText: fmt(an.neckDepthMm),
            direction: '↓ DOWN',
          ),
          if (neckDiag != null)
            MarkingMeasureRow(
              label: '45° Corner Diagonal',
              valueMm: neckDiag.distanceMm,
              valueText: fmt(neckDiag.distanceMm),
              direction: '↖ from Corner',
            ),
        ],
        primitives: [
          MarkingSegmentPrimitive(
            from: tl,
            to: an.neckTop,
            style: MarkingLineStyle.dashedReference,
            dimensionMm: an.neckWidthMm,
            dimensionLabel: fmt(an.neckWidthMm),
            showDimensionArrows: true,
          ),
          MarkingSegmentPrimitive(
            from: an.neckTop,
            to: neckCorner,
            style: MarkingLineStyle.dashedReference,
          ),
          if (neckPath != null)
            MarkingCurvePrimitive(
              path: neckPath,
              style: MarkingLineStyle.curveGuide,
              totalArcMm: sumSegmentLengths(an.neckSegments),
            ),
        ],
      ),

      // 3. Shoulder, Slope & Chest Line
      MarkingStep(
        stepNumber: 3,
        pieceId: piece.id,
        stableId: 'front:v2:shoulder_chest',
        actionType: MarkingActionType.straightLine,
        title: 'Shoulder, Slope & Chest Line',
        startFromText: 'Neck Top (N)',
        shortAction:
            'Shoulder ${fmt(an.shoulderWidthMm)} → Drop ${fmt(an.armholeDropMm)}',
        instruction:
            'Mark shoulder ${fmt(an.shoulderWidthMm)} RIGHT sloping DOWN ${fmt(an.shoulderSlopeMm)} to (S). Drop ${fmt(an.armholeDropMm)} straight DOWN and draw the chest line across.',
        dimensionMm: an.shoulderWidthMm,
        highlightPoint: an.shoulderTip,
        measureRows: [
          MarkingMeasureRow(
            label: 'Shoulder Strap',
            valueMm: an.shoulderWidthMm,
            valueText: fmt(an.shoulderWidthMm),
            direction: '→ RIGHT from N',
          ),
          MarkingMeasureRow(
            label: 'Shoulder Slope',
            valueMm: an.shoulderSlopeMm,
            valueText: fmt(an.shoulderSlopeMm),
            direction: '↓ DOWN',
          ),
          MarkingMeasureRow(
            label: 'Armhole Drop',
            valueMm: an.armholeDropMm,
            valueText: fmt(an.armholeDropMm),
            direction: '↓ to Chest Line',
          ),
        ],
        primitives: [
          MarkingSegmentPrimitive(
            from: an.neckTop,
            to: an.shoulderTip,
            style: MarkingLineStyle.solidCurrent,
            dimensionMm: an.shoulderWidthMm,
            dimensionLabel: fmt(an.shoulderWidthMm),
            showDimensionArrows: true,
          ),
          MarkingSegmentPrimitive(
            from: an.shoulderTip,
            to: armCorner,
            style: MarkingLineStyle.dashedReference,
            dimensionMm: an.armholeDropMm,
            dimensionLabel: fmt(an.armholeDropMm),
            showDimensionArrows: true,
          ),
          MarkingSegmentPrimitive(
            from: Vec2(box.minX, an.armholeEnd.y),
            to: an.underarmCorner,
            style: MarkingLineStyle.solidCurrent,
          ),
        ],
      ),

      // 4. Scooped Front Armhole Curve
      MarkingStep(
        stepNumber: 4,
        pieceId: piece.id,
        stableId: 'front:v2:armhole_curve',
        actionType: MarkingActionType.plotCurve,
        title: 'Mark Front Armhole Curve',
        startFromText: 'Shoulder Tip (S)',
        shortAction: 'Plot ${armDots.length} dots + snip 1 FRONT notch',
        instruction:
            'Plot the inward-scooped front armhole dots below (preventing armpit bunching) and connect smoothly to the chest line. Snip 1 notch for FRONT.',
        dimensionMm: armDiag?.distanceMm,
        highlightPath: armPath,
        diagonalGuide: armDiag,
        curvePoints: armDots,
        measureRows: [
          if (armDiag != null)
            MarkingMeasureRow(
              label: '45° Armpit Diagonal',
              valueMm: armDiag.distanceMm,
              valueText: fmt(armDiag.distanceMm),
              direction: '↗ from Armpit Corner',
            ),
          MarkingMeasureRow(
            label: 'Front Armhole Arc',
            valueMm: frontArmArc,
            valueText: fmt(frontArmArc),
            direction: 'Scooped curve',
          ),
        ],
        primitives: [
          MarkingSegmentPrimitive(
            from: an.shoulderTip,
            to: armCorner,
            style: MarkingLineStyle.dashedReference,
          ),
          if (armPath != null)
            MarkingCurvePrimitive(
              path: armPath,
              style: MarkingLineStyle.curveGuide,
              totalArcMm: sumSegmentLengths(an.armholeSegments),
            ),
          ...frontNotches,
        ],
      ),

      // 5. Shaped Lower Waist Curve & Side Seam
      MarkingStep(
        stepNumber: 5,
        pieceId: piece.id,
        stableId: 'front:v2:waist_side',
        actionType: MarkingActionType.plotCurve,
        title: 'Waist Curve & Side Seam',
        startFromText: 'Bottom Baseline (A → D)',
        shortAction: 'Side ${fmt(an.sideSeamLengthMm)} + shape bottom',
        instruction:
            'Draw the side seam straight down ${fmt(an.sideSeamLengthMm)} from underarm, then plot the gentle bottom curve dots upward from baseline (A → D) to match your Cross Patti / hem.',
        dimensionMm: an.sideSeamLengthMm,
        highlightPath: lowerPath,
        curvePoints: lowerDots,
        measureRows: [
          MarkingMeasureRow(
            label: 'Side Seam Length',
            valueMm: an.sideSeamLengthMm,
            valueText: fmt(an.sideSeamLengthMm),
            direction: '↓ from Underarm',
          ),
          MarkingMeasureRow(
            label: 'Waist Side Rise',
            valueMm: (an.waistSideCorner.y - box.minY).abs(),
            valueText: fmt((an.waistSideCorner.y - box.minY).abs()),
            direction: '↑ from D',
          ),
        ],
        primitives: [
          MarkingSegmentPrimitive(
            from: an.underarmCorner,
            to: an.waistSideCorner,
            style: MarkingLineStyle.solidCurrent,
            dimensionMm: an.sideSeamLengthMm,
            dimensionLabel: fmt(an.sideSeamLengthMm),
            showDimensionArrows: true,
          ),
          if (lowerPath != null)
            MarkingCurvePrimitive(
              path: lowerPath,
              style: MarkingLineStyle.curveGuide,
            ),
        ],
      ),

      // 6. Bust Apex & All 3–4 Darts (unified clear visual card!)
      MarkingStep(
        stepNumber: 6,
        pieceId: piece.id,
        stableId: 'front:v2:darts_apex',
        actionType: MarkingActionType.dart,
        title: 'Mark Apex & All $dartCount Front Darts',
        startFromText: 'Left Edge & Shoulder Top',
        shortAction: 'Punch apex + draw $dartCount darts',
        instruction: dartCount >= 4
            ? 'Punch the bust apex dot first, then draw Main Lower dart, Armhole dart, Hook-Side dart, and Side-Seam dart all aimed toward the apex — stopping short at each X mark.'
            : 'Punch the bust apex dot first, then draw Main Lower dart, Armhole dart, and Hook-Side dart all aimed toward the apex — stopping short at each X mark.',
        highlightPoint: apex,
        measureRows: dartRows,
        primitives: [
          MarkingPointPrimitive(position: apex, label: 'APEX', isOrigin: true),
          for (final d in piece.darts)
            MarkingDartPrimitive(dart: d, style: MarkingLineStyle.solidCurrent),
        ],
        tip:
            'Leave thread tails at dart tips and tie by hand — never backstitch on the bust point!',
      ),

      // 7. Verify & Cut
      MarkingStep(
        stepNumber: 7,
        pieceId: piece.id,
        stableId: 'front:v2:verify_cut',
        actionType: MarkingActionType.verifyCut,
        title: 'Verify Front & Cut',
        startFromText: 'Full Front Piece',
        shortAction: piece.cutInstruction,
        instruction:
            'Verify total width, height, apex, and armhole against your chalk marks, then cut strictly along the outer line.',
        highlightPath: piece.cutContour,
        verifyChecks: checks,
        primitives: [
          MarkingCurvePrimitive(
            path: piece.cutContour,
            style: MarkingLineStyle.solidCurrent,
          ),
          ...frontNotches,
        ],
      ),
    ],
  );
}

({List<MarkingStep> steps, List<MarkingCheckItem> checks}) _buildSleeveSteps(
  PatternDocument doc,
  PatternPiece piece,
  DisplayUnit unit,
  MarkingPrecision precision, {
  bool useFractions = false,
}) {
  final box = piece.boundingBox();
  final m = doc.computedMetricsMm;
  final an = extractSleeveAnatomy(piece);
  final capArc =
      m['sleeveCapArc'] ??
      (sumSegmentLengths(an.frontCapSegments) +
          sumSegmentLengths(an.backCapSegments));
  final armArc = m['totalArmholeArc'] ?? 0.0;
  String fmt(double mm) => formatDisplayMeasurement(mm, unit, useFractions: useFractions);

  final frontPoly = flattenSegments(an.frontCapSegments);
  final backPoly = flattenSegments(an.backCapSegments);
  final bicepY = an.capLeftJoin.y;

  // Front cap dots (Left half, tag F1..Fn) measured UP from horizontal bicep baseline.
  final frontDots = sampleCurvePlotPoints(
    idPrefix: 'sleeve:v2:front_cap',
    polyline: frontPoly,
    refOrigin: Vec2(an.centerX, bicepY),
    axis: ReferenceAxis.horizontal,
    refAxisLabel: 'Left of Center along Bicep',
    alongDirWord: 'Left ←',
    offsetPosWord: 'Up ↑',
    offsetNegWord: 'Down ↓',
    unit: unit,
    useFractions: useFractions,
    precision: precision,
    fixedInteriorCount: precision == MarkingPrecision.high ? 4 : 3,
    tagPrefix: 'F',
  );
  // Back cap dots (Right half, tag B1..Bn) measured UP from horizontal bicep baseline.
  final backDots = sampleCurvePlotPoints(
    idPrefix: 'sleeve:v2:back_cap',
    polyline: backPoly,
    refOrigin: Vec2(an.centerX, bicepY),
    axis: ReferenceAxis.horizontal,
    refAxisLabel: 'Right of Center along Bicep',
    alongDirWord: 'Right →',
    offsetPosWord: 'Up ↑',
    offsetNegWord: 'Down ↓',
    unit: unit,
    useFractions: useFractions,
    precision: precision,
    fixedInteriorCount: precision == MarkingPrecision.high ? 4 : 3,
    tagPrefix: 'B',
    isSecondary: true,
  );

  final frontPath = pathFromSegments(an.frontCapSegments, id: 'slv_front_cap');
  final backPath = pathFromSegments(an.backCapSegments, id: 'slv_back_cap');
  final hemLabel = an.isFlaredHem ? 'Flared Hem Width' : 'Bottom Hem Width';

  final checks = <MarkingCheckItem>[
    MarkingCheckItem(
      label: 'Total Sleeve Height',
      valueMm: box.height,
      valueText: fmt(box.height),
      note: 'Includes hem & cap margins',
    ),
    MarkingCheckItem(
      label: hemLabel,
      valueMm: an.hemWidthMm,
      valueText: fmt(an.hemWidthMm),
    ),
    MarkingCheckItem(
      label: 'Bicep Width (Cut)',
      valueMm: an.bicepWidthMm,
      valueText: fmt(an.bicepWidthMm),
    ),
    MarkingCheckItem(
      label: 'Cap Height Drop',
      valueMm: an.capHeightMm,
      valueText: fmt(an.capHeightMm),
    ),
    MarkingCheckItem(
      label: 'Sleeve Cap vs Armhole',
      valueMm: capArc,
      valueText: '${fmt(capArc)} vs ${fmt(armArc)}',
      note: 'Includes ease / gathers',
    ),
  ];

  return (
    checks: checks,
    steps: [
      // 1. Fold 4 Layers & Master Box
      MarkingStep(
        stepNumber: 1,
        pieceId: piece.id,
        stableId: 'sleeve:v2:setup_box',
        actionType: MarkingActionType.setupBox,
        title: 'Fold Cloth & Draw Sleeve Box',
        startFromText: 'Bottom Center (Fold Edge)',
        shortAction: 'Box ${fmt(box.width)} × ${fmt(box.height)}',
        instruction:
            'Fold cloth into 4 layers (mirror pair) with any saree border straight along the bottom edge. Draw a box ${fmt(box.width)} wide × ${fmt(box.height)} tall and mark the vertical Center Line up to the crown peak.',
        dimensionMm: box.height,
        highlightPoint: an.crown,
        measureRows: [
          MarkingMeasureRow(
            label: 'Total Width',
            valueMm: box.width,
            valueText: fmt(box.width),
            direction: '↔ Across',
          ),
          MarkingMeasureRow(
            label: 'Total Height',
            valueMm: box.height,
            valueText: fmt(box.height),
            direction: '↑ Bottom → Crown',
          ),
        ],
        primitives: [
          MarkingSegmentPrimitive(
            from: Vec2(an.centerX, an.hemLeft.y),
            to: an.crown,
            style: MarkingLineStyle.dashedReference,
            dimensionMm: box.height,
            dimensionLabel: fmt(box.height),
            showDimensionArrows: true,
          ),
          MarkingSegmentPrimitive(
            from: an.hemLeft,
            to: an.hemRight,
            style: MarkingLineStyle.solidCurrent,
          ),
          MarkingPointPrimitive(
            position: an.crown,
            label: 'CROWN',
            isOrigin: true,
          ),
        ],
        tip:
            'Verify one-way fabric motifs face UPWARD on both left and right sleeves!',
      ),

      // 2. Hem Width & Bicep Line
      MarkingStep(
        stepNumber: 2,
        pieceId: piece.id,
        stableId: 'sleeve:v2:hem_bicep',
        actionType: MarkingActionType.straightLine,
        title: 'Mark $hemLabel & Bicep Line',
        startFromText: 'Center Line',
        shortAction:
            'Cap Drop ${fmt(an.capHeightMm)} → Bicep ${fmt(an.bicepWidthMm)}',
        instruction:
            'Mark $hemLabel ${fmt(an.hemWidthMm)} total (${fmt(an.hemWidthMm / 2)} each side). Drop ${fmt(an.capHeightMm)} DOWN from Crown and draw the horizontal bicep line ${fmt(an.bicepWidthMm)} wide.',
        dimensionMm: an.bicepWidthMm,
        measureRows: [
          MarkingMeasureRow(
            label: hemLabel,
            valueMm: an.hemWidthMm,
            valueText: fmt(an.hemWidthMm),
            direction: '±${fmt(an.hemWidthMm / 2)} from center',
          ),
          MarkingMeasureRow(
            label: 'Cap Height Drop',
            valueMm: an.capHeightMm,
            valueText: fmt(an.capHeightMm),
            direction: '↓ from Crown',
          ),
          MarkingMeasureRow(
            label: 'Bicep Line Width',
            valueMm: an.bicepWidthMm,
            valueText: fmt(an.bicepWidthMm),
            direction: '±${fmt(an.bicepWidthMm / 2)} from center',
          ),
        ],
        primitives: [
          MarkingSegmentPrimitive(
            from: an.hemLeft,
            to: an.hemRight,
            style: MarkingLineStyle.solidCurrent,
            dimensionMm: an.hemWidthMm,
            dimensionLabel: fmt(an.hemWidthMm),
            showDimensionArrows: true,
          ),
          MarkingSegmentPrimitive(
            from: an.bicepLeft,
            to: an.bicepRight,
            style: MarkingLineStyle.solidCurrent,
            dimensionMm: an.bicepWidthMm,
            dimensionLabel: fmt(an.bicepWidthMm),
            showDimensionArrows: true,
          ),
          MarkingSegmentPrimitive(
            from: an.crown,
            to: Vec2(an.centerX, bicepY),
            style: MarkingLineStyle.dashedReference,
            dimensionMm: an.capHeightMm,
            dimensionLabel: fmt(an.capHeightMm),
            showDimensionArrows: true,
          ),
        ],
      ),

      // 3. Asymmetric Front & Back Cap Curves (single wide color-coded diagram!)
      MarkingStep(
        stepNumber: 3,
        pieceId: piece.id,
        stableId: 'sleeve:v2:cap_curves',
        actionType: MarkingActionType.plotCurve,
        title: 'Plot Front (F) & Back (B) Cap Curves',
        startFromText: 'Center on Bicep Line',
        shortAction: 'Plot F1..F${frontDots.length} & B1..B${backDots.length}',
        instruction:
            'From the center point on the bicep line, plot the left Front scoop dots (F) and fuller right Back loft dots (B) upward. Connect smoothly to Crown; snip 1F, 2B, and 1 center crown tick.',
        dimensionMm: capArc,
        highlightPoint: an.crown,
        curvePoints: [...frontDots, ...backDots],
        measureRows: [
          MarkingMeasureRow(
            label: 'Total Sleeve Cap',
            valueMm: capArc,
            valueText: fmt(capArc),
            direction: 'vs Armhole ${fmt(armArc)}',
          ),
        ],
        primitives: [
          MarkingSegmentPrimitive(
            from: an.capLeftJoin,
            to: an.capRightJoin,
            style: MarkingLineStyle.dashedReference,
          ),
          if (frontPath != null)
            MarkingCurvePrimitive(
              path: frontPath,
              style: MarkingLineStyle.curveGuide,
              label: 'FRONT',
            ),
          if (backPath != null)
            MarkingCurvePrimitive(
              path: backPath,
              style: MarkingLineStyle.curveGuideAlt,
              label: 'BACK',
            ),
          for (final n in piece.notches) MarkingNotchPrimitive(notch: n),
        ],
        tip:
            'Attach sleeve using the Flat Method: pin center crown tick to shoulder seam first, then stitch left and right!',
      ),

      // 4. Side Taper Lines
      MarkingStep(
        stepNumber: 4,
        pieceId: piece.id,
        stableId: 'sleeve:v2:side_tapers',
        actionType: MarkingActionType.straightLine,
        title: 'Connect Underarm Side Edges',
        startFromText: 'Bicep Outer Corners',
        shortAction: 'Join Bicep → Hem on both sides',
        instruction:
            'Draw straight chalk lines from left & right Bicep corners straight down to the Hem corners (${fmt(an.bicepLeft.distanceTo(an.hemLeft))} each side).',
        dimensionMm: an.bicepLeft.distanceTo(an.hemLeft),
        measureRows: [
          MarkingMeasureRow(
            label: 'Underarm Side Length',
            valueMm: an.bicepLeft.distanceTo(an.hemLeft),
            valueText: fmt(an.bicepLeft.distanceTo(an.hemLeft)),
            direction: 'Bicep → Hem',
          ),
        ],
        primitives: [
          MarkingSegmentPrimitive(
            from: an.bicepLeft,
            to: an.hemLeft,
            style: MarkingLineStyle.solidCurrent,
            dimensionMm: an.bicepLeft.distanceTo(an.hemLeft),
            dimensionLabel: fmt(an.bicepLeft.distanceTo(an.hemLeft)),
            showDimensionArrows: true,
          ),
          MarkingSegmentPrimitive(
            from: an.bicepRight,
            to: an.hemRight,
            style: MarkingLineStyle.solidCurrent,
          ),
        ],
      ),

      // 5. Verify & Cut
      MarkingStep(
        stepNumber: 5,
        pieceId: piece.id,
        stableId: 'sleeve:v2:verify_cut',
        actionType: MarkingActionType.verifyCut,
        title: 'Verify Sleeve & Cut',
        startFromText: 'Full Sleeve Piece',
        shortAction: piece.cutInstruction,
        instruction:
            'Check cap height, bicep, and hem widths before cutting. Remember to snip 1 notch on FRONT, 2 on BACK, and 1 center tick at Crown.',
        highlightPath: piece.cutContour,
        verifyChecks: checks,
        primitives: [
          MarkingCurvePrimitive(
            path: piece.cutContour,
            style: MarkingLineStyle.solidCurrent,
          ),
          for (final n in piece.notches) MarkingNotchPrimitive(notch: n),
        ],
      ),
    ],
  );
}

({List<MarkingStep> steps, List<MarkingCheckItem> checks})
_buildCrossPattiSteps(
  PatternDocument doc,
  PatternPiece piece,
  DisplayUnit unit,
  MarkingPrecision precision, {
  bool useFractions = false,
}) {
  final box = piece.boundingBox();
  final an = extractCrossPattiAnatomy(piece);
  String fmt(double mm) => formatDisplayMeasurement(mm, unit, useFractions: useFractions);

  final curvePoly = flattenSegments(an.curvedEdgeSegments);
  final curveDots = sampleCurvePlotPoints(
    idPrefix: '${piece.id}:v2:curve',
    polyline: curvePoly,
    refOrigin: an.bottomBaseStart,
    axis: ReferenceAxis.vertical,
    refAxisLabel: 'Up along Right Straight Edge',
    alongDirWord: 'Up ↑',
    offsetPosWord: 'Right →',
    offsetNegWord: 'Left ←',
    unit: unit,
    useFractions: useFractions,
    precision: precision,
  );
  final curvePath = pathFromSegments(
    an.curvedEdgeSegments,
    id: '${piece.id}_curve_mark',
  );
  final checks = [
    MarkingCheckItem(
      label: 'Belt Length (Bottom → Top)',
      valueMm: box.height,
      valueText: fmt(box.height),
    ),
    MarkingCheckItem(
      label: 'Hook/Center Width',
      valueMm: box.width,
      valueText: fmt(box.width),
      note: piece.isCutOnFold ? 'Bottom edge ON FOLD' : 'Includes placket',
    ),
  ];

  return (
    checks: checks,
    steps: [
      MarkingStep(
        stepNumber: 1,
        pieceId: piece.id,
        stableId: '${piece.id}:v2:setup_box',
        actionType: MarkingActionType.setupBox,
        title: 'Mark ${piece.name} Box',
        startFromText: 'Bottom-Right Corner',
        shortAction: '${fmt(box.width)} wide × ${fmt(box.height)} long',
        instruction: piece.isCutOnFold
            ? 'Draw a rectangle ${fmt(box.width)} wide × ${fmt(box.height)} long with the bottom edge strictly ON THE FOLD (cut 2 layers: main + lining).'
            : 'Draw a rectangle ${fmt(box.width)} wide × ${fmt(box.height)} long (cut 2 mirrored main + 2 lining pieces for firm support).',
        dimensionMm: box.height,
        measureRows: [
          MarkingMeasureRow(
            label: 'Total Length',
            valueMm: box.height,
            valueText: fmt(box.height),
            direction: '↑ Bottom → Top',
          ),
          MarkingMeasureRow(
            label: 'Hook / Center Width',
            valueMm: box.width,
            valueText: fmt(box.width),
            direction: '← Wide',
          ),
        ],
        primitives: [
          MarkingSegmentPrimitive(
            from: an.bottomBaseStart,
            to: an.bottomBaseEnd,
            style: MarkingLineStyle.solidCurrent,
            dimensionMm: box.height,
            dimensionLabel: fmt(box.height),
            showDimensionArrows: true,
          ),
          MarkingSegmentPrimitive(
            from: Vec2(box.minX, box.minY),
            to: Vec2(box.maxX, box.minY),
            style: piece.isCutOnFold
                ? MarkingLineStyle.foldRibbon
                : MarkingLineStyle.solidCurrent,
            dimensionMm: box.width,
            dimensionLabel: fmt(box.width),
            showDimensionArrows: true,
          ),
        ],
        tip: piece.id == 'sabya_belt'
            ? 'Fuse light cotton canvas interlining inside the Sabyasachi belt for crisp waist hold.'
            : 'Double-layering with cotton asthar gives firm lower-bust support.',
      ),
      MarkingStep(
        stepNumber: 2,
        pieceId: piece.id,
        stableId: '${piece.id}:v2:upper_curve',
        actionType: MarkingActionType.plotCurve,
        title: 'Plot Contoured Left Edge Curve',
        startFromText: 'Right Straight Edge',
        shortAction: 'Plot ${curveDots.length} dots LEFT',
        instruction:
            'Moving UP along the right straight edge, measure LEFT using the dots below and connect smoothly to form the waist curve.',
        highlightPath: curvePath,
        curvePoints: curveDots,
        primitives: [
          MarkingSegmentPrimitive(
            from: an.bottomBaseStart,
            to: an.bottomBaseEnd,
            style: MarkingLineStyle.dashedReference,
          ),
          if (curvePath != null)
            MarkingCurvePrimitive(
              path: curvePath,
              style: MarkingLineStyle.curveGuide,
            ),
        ],
      ),
      MarkingStep(
        stepNumber: 3,
        pieceId: piece.id,
        stableId: '${piece.id}:v2:verify_cut',
        actionType: MarkingActionType.verifyCut,
        title: 'Verify ${piece.name} & Cut',
        startFromText: 'Full Piece',
        shortAction: piece.cutInstruction,
        instruction:
            'Verify length and width below before cutting${piece.isCutOnFold ? " (keep bottom edge on FOLD)" : ""}.',
        highlightPath: piece.cutContour,
        verifyChecks: checks,
        primitives: [
          MarkingCurvePrimitive(
            path: piece.cutContour,
            style: MarkingLineStyle.solidCurrent,
          ),
        ],
      ),
    ],
  );
}

({List<MarkingStep> steps, List<MarkingCheckItem> checks})
_buildCenterPanelSteps(
  PatternDocument doc,
  PatternPiece piece,
  DisplayUnit unit,
  MarkingPrecision precision, {
  bool useFractions = false,
}) {
  final box = piece.boundingBox();
  final apex = piece.anchors['apex']?.position ?? box.center;
  final neckSegs = extractPanelNeckSegments(piece);
  final seamSegs = extractRightEdgeCurves(piece);
  String fmt(double mm) => formatDisplayMeasurement(mm, unit, useFractions: useFractions);

  final neckPoly = flattenSegments(neckSegs);
  final neckDots = sampleCurvePlotPoints(
    idPrefix: '${piece.id}:v2:neck',
    polyline: neckPoly,
    refOrigin: Vec2(box.minX, box.maxY),
    axis: ReferenceAxis.horizontal,
    refAxisLabel: 'From Top-Left (B)',
    alongDirWord: 'Right →',
    offsetPosWord: 'Up ↑',
    offsetNegWord: 'Down ↓',
    unit: unit,
    useFractions: useFractions,
    precision: precision,
  );
  final seamPoly = flattenSegments(seamSegs);
  final seamDots = sampleCurvePlotPoints(
    idPrefix: '${piece.id}:v2:seam',
    polyline: seamPoly,
    refOrigin: Vec2(box.minX, box.minY),
    axis: ReferenceAxis.vertical,
    refAxisLabel: 'Up from Bottom-Left (A)',
    alongDirWord: 'Up ↑',
    offsetPosWord: 'Right →',
    offsetNegWord: 'Left ←',
    unit: unit,
    useFractions: useFractions,
    precision: precision,
  );
  final neckPath = pathFromSegments(neckSegs, id: '${piece.id}_neck_mark');
  final seamPath = pathFromSegments(seamSegs, id: '${piece.id}_seam_mark');
  final seamArc = sumSegmentLengths(seamSegs);

  final checks = [
    MarkingCheckItem(
      label: 'Panel Width × Height',
      valueMm: box.width,
      valueText: '${fmt(box.width)} × ${fmt(box.height)}',
    ),
    MarkingCheckItem(
      label: 'Princess Seam Curve',
      valueMm: seamArc,
      valueText: fmt(seamArc),
      note: 'Matches Side Panel',
    ),
  ];

  return (
    checks: checks,
    steps: [
      MarkingStep(
        stepNumber: 1,
        pieceId: piece.id,
        stableId: '${piece.id}:v2:setup_box',
        actionType: MarkingActionType.setupBox,
        title: 'Fold / Grain & Draw Panel Box',
        startFromText: 'Bottom-Left Origin (A)',
        shortAction: '${fmt(box.width)} × ${fmt(box.height)}',
        instruction:
            'Place the left center edge ${piece.isCutOnFold ? "strictly on the FOLD" : "with hook allowance"}. Draw a light box ${fmt(box.width)} wide × ${fmt(box.height)} tall.',
        dimensionMm: box.height,
        primitives: [
          MarkingSegmentPrimitive(
            from: Vec2(box.minX, box.minY),
            to: Vec2(box.minX, box.maxY),
            style: piece.isCutOnFold
                ? MarkingLineStyle.foldRibbon
                : MarkingLineStyle.solidCurrent,
            dimensionMm: box.height,
            dimensionLabel: fmt(box.height),
            showDimensionArrows: true,
          ),
          MarkingPointPrimitive(
            position: Vec2(box.minX, box.minY),
            label: 'A',
            isOrigin: true,
          ),
        ],
      ),
      MarkingStep(
        stepNumber: 2,
        pieceId: piece.id,
        stableId: '${piece.id}:v2:neck_curve',
        actionType: MarkingActionType.plotCurve,
        title: 'Plot Center Panel Neck Curve',
        startFromText: 'Top-Left Corner (B)',
        shortAction: 'Plot ${neckDots.length} neck dots',
        instruction:
            'Plot the neckline dots below from Top-Left (B) and connect smoothly.',
        highlightPath: neckPath,
        curvePoints: neckDots,
        primitives: [
          if (neckPath != null)
            MarkingCurvePrimitive(
              path: neckPath,
              style: MarkingLineStyle.curveGuide,
            ),
        ],
      ),
      MarkingStep(
        stepNumber: 3,
        pieceId: piece.id,
        stableId: '${piece.id}:v2:princess_seam',
        actionType: MarkingActionType.plotCurve,
        title: 'Plot Princess Curve & Apex Notch',
        startFromText: 'Bottom-Left Origin (A)',
        shortAction: 'Plot ${seamDots.length} seam dots + double notch',
        instruction:
            'Measuring UP along the left edge from (A), mark each dot RIGHT below to draw the exact princess curve. Snip a double notch at the bust apex.',
        highlightPoint: apex,
        highlightPath: seamPath,
        curvePoints: seamDots,
        primitives: [
          if (seamPath != null)
            MarkingCurvePrimitive(
              path: seamPath,
              style: MarkingLineStyle.curveGuide,
              totalArcMm: seamArc,
            ),
          MarkingPointPrimitive(position: apex, label: 'APEX', isOrigin: true),
          for (final n in piece.notches) MarkingNotchPrimitive(notch: n),
        ],
        tip:
            'Press curved princess seams open over a rounded tailor ham for a sculpted look.',
      ),
      MarkingStep(
        stepNumber: 4,
        pieceId: piece.id,
        stableId: '${piece.id}:v2:verify_cut',
        actionType: MarkingActionType.verifyCut,
        title: 'Verify ${piece.name} & Cut',
        startFromText: 'Full Panel',
        shortAction: piece.cutInstruction,
        instruction:
            'Double-check dimensions below and cut cleanly along the outer line.',
        highlightPath: piece.cutContour,
        verifyChecks: checks,
        primitives: [
          MarkingCurvePrimitive(
            path: piece.cutContour,
            style: MarkingLineStyle.solidCurrent,
          ),
          for (final n in piece.notches) MarkingNotchPrimitive(notch: n),
        ],
      ),
    ],
  );
}

({List<MarkingStep> steps, List<MarkingCheckItem> checks}) _buildKatoriCupSteps(
  PatternDocument doc,
  PatternPiece piece,
  DisplayUnit unit,
  MarkingPrecision precision, {
  bool useFractions = false,
}) {
  final box = piece.boundingBox();
  final apex = piece.anchors['apex']?.position ?? box.center;
  final neckSegs = extractPanelNeckSegments(piece);
  final cradleSegs = extractRightEdgeCurves(piece);
  final dart = piece.darts.firstOrNull;
  String fmt(double mm) => formatDisplayMeasurement(mm, unit, useFractions: useFractions);

  final neckPoly = flattenSegments(neckSegs);
  final neckDots = sampleCurvePlotPoints(
    idPrefix: 'katori_cup:v2:neck',
    polyline: neckPoly,
    refOrigin: Vec2(box.minX, box.maxY),
    axis: ReferenceAxis.horizontal,
    refAxisLabel: 'From Top-Left (B)',
    alongDirWord: 'Right →',
    offsetPosWord: 'Up ↑',
    offsetNegWord: 'Down ↓',
    unit: unit,
    useFractions: useFractions,
    precision: precision,
  );
  final cradlePoly = flattenSegments(cradleSegs);
  final cradleDots = sampleCurvePlotPoints(
    idPrefix: 'katori_cup:v2:cradle',
    polyline: cradlePoly,
    refOrigin: Vec2(box.minX, box.minY),
    axis: ReferenceAxis.vertical,
    refAxisLabel: 'Up from Bottom-Left (A)',
    alongDirWord: 'Up ↑',
    offsetPosWord: 'Right →',
    offsetNegWord: 'Left ←',
    unit: unit,
    useFractions: useFractions,
    precision: precision,
  );
  final neckPath = pathFromSegments(neckSegs, id: 'katori_cup_neck');
  final cradlePath = pathFromSegments(cradleSegs, id: 'katori_cup_cradle');
  final cradleArc = sumSegmentLengths(cradleSegs);

  final checks = [
    MarkingCheckItem(
      label: 'Cup Box (W × H)',
      valueMm: box.width,
      valueText: '${fmt(box.width)} × ${fmt(box.height)}',
      note: '45° Cross Bias (Ureb)',
    ),
    MarkingCheckItem(
      label: 'Cradle Seam Arc',
      valueMm: cradleArc,
      valueText: fmt(cradleArc),
      note: 'Matches Side Cradle',
    ),
    if (dart != null)
      MarkingCheckItem(
        label: 'Cup V-Dart Intake',
        valueMm: dart.intakeMm,
        valueText: fmt(dart.intakeMm),
      ),
  ];

  return (
    checks: checks,
    steps: [
      MarkingStep(
        stepNumber: 1,
        pieceId: piece.id,
        stableId: 'katori_cup:v2:setup_box',
        actionType: MarkingActionType.setupBox,
        title: 'Align 45° Cross Bias & Draw Box',
        startFromText: '45° Diagonal Grain',
        shortAction: '${fmt(box.width)} × ${fmt(box.height)}',
        instruction:
            'Align the grain arrow strictly at 45° diagonal bias (ureb) so the cup molds smoothly around the bust. Draw box ${fmt(box.width)} × ${fmt(box.height)}.',
        dimensionMm: box.width,
        primitives: [
          if (piece.grainline != null)
            MarkingSegmentPrimitive(
              from: piece.grainline!.start,
              to: piece.grainline!.end,
              style: MarkingLineStyle.dashedReference,
            ),
          MarkingSegmentPrimitive(
            from: Vec2(box.minX, box.minY),
            to: Vec2(box.maxX, box.minY),
            style: MarkingLineStyle.solidCurrent,
            dimensionMm: box.width,
            dimensionLabel: fmt(box.width),
            showDimensionArrows: true,
          ),
          MarkingPointPrimitive(
            position: Vec2(box.minX, box.minY),
            label: 'A',
            isOrigin: true,
          ),
        ],
        tip:
            'To find exact 45° bias without a protractor, fold the straight selvage diagonally onto the cut cross-edge!',
      ),
      MarkingStep(
        stepNumber: 2,
        pieceId: piece.id,
        stableId: 'katori_cup:v2:neck_curve',
        actionType: MarkingActionType.plotCurve,
        title: 'Plot Katori Cup Neck Curve',
        startFromText: 'Top-Left Corner (B)',
        shortAction: 'Plot ${neckDots.length} neck dots',
        instruction:
            'Measure RIGHT and DOWN from (B) using the dots below, then blend smoothly.',
        highlightPath: neckPath,
        curvePoints: neckDots,
        primitives: [
          if (neckPath != null)
            MarkingCurvePrimitive(
              path: neckPath,
              style: MarkingLineStyle.curveGuide,
            ),
        ],
      ),
      MarkingStep(
        stepNumber: 3,
        pieceId: piece.id,
        stableId: 'katori_cup:v2:cradle_dart',
        actionType: MarkingActionType.plotCurve,
        title: 'Cradle Curve & Bottom Cup Dart',
        startFromText: 'Bottom-Left Origin (A)',
        shortAction: 'Plot ${cradleDots.length} cradle dots + V-dart',
        instruction:
            'Plot the right cradle curve dots UP from (A) and snip the double alignment notch. Mark the bottom V-dart pointing to the apex dot (stop 0.75" short!).',
        highlightPoint: apex,
        highlightPath: cradlePath,
        curvePoints: cradleDots,
        measureRows: [
          if (dart != null) ...[
            MarkingMeasureRow(
              label: 'Cup Dart Center X',
              valueMm: dart.centerBase.x - box.minX,
              valueText: fmt(dart.centerBase.x - box.minX),
              direction: '→ RIGHT from A',
            ),
            MarkingMeasureRow(
              label: 'Cup Dart Intake',
              valueMm: dart.intakeMm,
              valueText: fmt(dart.intakeMm),
              direction: 'Centered at base',
            ),
          ],
        ],
        primitives: [
          if (cradlePath != null)
            MarkingCurvePrimitive(
              path: cradlePath,
              style: MarkingLineStyle.curveGuide,
              totalArcMm: cradleArc,
            ),
          if (dart != null)
            MarkingDartPrimitive(
              dart: dart,
              style: MarkingLineStyle.solidCurrent,
            ),
          MarkingPointPrimitive(position: apex, label: 'APEX', isOrigin: true),
          for (final n in piece.notches) MarkingNotchPrimitive(notch: n),
        ],
      ),
      MarkingStep(
        stepNumber: 4,
        pieceId: piece.id,
        stableId: 'katori_cup:v2:verify_cut',
        actionType: MarkingActionType.verifyCut,
        title: 'Verify Katori Cup & Cut',
        startFromText: 'Full Cup Piece',
        shortAction: piece.cutInstruction,
        instruction:
            'Verify measurements and cut 2 mirrored bias cup pieces. Staystitch curves gently.',
        highlightPath: piece.cutContour,
        verifyChecks: checks,
        primitives: [
          MarkingCurvePrimitive(
            path: piece.cutContour,
            style: MarkingLineStyle.solidCurrent,
          ),
          for (final n in piece.notches) MarkingNotchPrimitive(notch: n),
        ],
      ),
    ],
  );
}

({List<MarkingStep> steps, List<MarkingCheckItem> checks}) _buildSidePanelSteps(
  PatternDocument doc,
  PatternPiece piece,
  DisplayUnit unit,
  MarkingPrecision precision, {
  required bool isKatori,
  bool useFractions = false,
}) {
  final box = piece.boundingBox();
  final armSegs = extractPanelArmholeSegments(piece);
  final innerSegs = extractLeftEdgeCurves(piece);
  String fmt(double mm) => formatDisplayMeasurement(mm, unit, useFractions: useFractions);

  final armPoly = flattenSegments(armSegs);
  final armOrigin = armSegs.isNotEmpty
      ? armSegs.first.start
      : Vec2(box.maxX, box.maxY);
  final armDots = sampleCurvePlotPoints(
    idPrefix: '${piece.id}:v2:armhole',
    polyline: armPoly,
    refOrigin: armOrigin,
    axis: ReferenceAxis.vertical,
    refAxisLabel: 'Down from Shoulder Tip',
    alongDirWord: 'Down ↓',
    offsetPosWord: 'Right →',
    offsetNegWord: 'Left ←',
    unit: unit,
    useFractions: useFractions,
    precision: precision,
  );
  final innerPoly = flattenSegments(innerSegs);
  final innerDots = sampleCurvePlotPoints(
    idPrefix: '${piece.id}:v2:inner',
    polyline: innerPoly,
    refOrigin: Vec2(box.minX, box.minY),
    axis: ReferenceAxis.vertical,
    refAxisLabel: 'Up from Bottom-Left (A)',
    alongDirWord: 'Up ↑',
    offsetPosWord: 'Right →',
    offsetNegWord: 'Left ←',
    unit: unit,
    useFractions: useFractions,
    precision: precision,
  );
  final armPath = pathFromSegments(armSegs, id: '${piece.id}_arm_mark');
  final innerPath = pathFromSegments(innerSegs, id: '${piece.id}_inner_mark');
  final innerName = isKatori ? 'Cradle Seam' : 'Princess Seam';

  final checks = [
    MarkingCheckItem(
      label: 'Side Panel (W × H)',
      valueMm: box.width,
      valueText: '${fmt(box.width)} × ${fmt(box.height)}',
    ),
    MarkingCheckItem(
      label: innerName,
      valueMm: sumSegmentLengths(innerSegs),
      valueText: fmt(sumSegmentLengths(innerSegs)),
      note: 'Matches partner piece',
    ),
  ];

  return (
    checks: checks,
    steps: [
      MarkingStep(
        stepNumber: 1,
        pieceId: piece.id,
        stableId: '${piece.id}:v2:setup_box',
        actionType: MarkingActionType.setupBox,
        title: 'Mark ${piece.name} Box (Mirror Pair)',
        startFromText: 'Bottom-Left Origin (A)',
        shortAction: '${fmt(box.width)} × ${fmt(box.height)}',
        instruction:
            'Cut 2 mirrored panels on straight grain. Draw a light box ${fmt(box.width)} wide × ${fmt(box.height)} tall.',
        dimensionMm: box.height,
        primitives: [
          MarkingSegmentPrimitive(
            from: Vec2(box.minX, box.minY),
            to: Vec2(box.maxX, box.minY),
            style: MarkingLineStyle.solidCurrent,
            dimensionMm: box.width,
            dimensionLabel: fmt(box.width),
            showDimensionArrows: true,
          ),
          MarkingPointPrimitive(
            position: Vec2(box.minX, box.minY),
            label: 'A',
            isOrigin: true,
          ),
        ],
      ),
      MarkingStep(
        stepNumber: 2,
        pieceId: piece.id,
        stableId: '${piece.id}:v2:armhole_curve',
        actionType: MarkingActionType.plotCurve,
        title: 'Plot Front Armhole Curve',
        startFromText: 'Top Shoulder Tip',
        shortAction: 'Plot ${armDots.length} armhole dots',
        instruction:
            'Plot the scooped armhole dots below and snip 1 notch for FRONT.',
        highlightPath: armPath,
        curvePoints: armDots,
        primitives: [
          if (armPath != null)
            MarkingCurvePrimitive(
              path: armPath,
              style: MarkingLineStyle.curveGuide,
            ),
          for (final n in piece.notches) MarkingNotchPrimitive(notch: n),
        ],
      ),
      MarkingStep(
        stepNumber: 3,
        pieceId: piece.id,
        stableId: '${piece.id}:v2:inner_seam',
        actionType: MarkingActionType.plotCurve,
        title: 'Plot Matching $innerName',
        startFromText: 'Bottom-Left Origin (A)',
        shortAction: 'Plot ${innerDots.length} seam dots',
        instruction:
            'Measure UP from (A) and mark each dot RIGHT below to draw the exact matching $innerName. Pin double notches together without stretching!',
        highlightPath: innerPath,
        curvePoints: innerDots,
        primitives: [
          if (innerPath != null)
            MarkingCurvePrimitive(
              path: innerPath,
              style: MarkingLineStyle.curveGuide,
              totalArcMm: sumSegmentLengths(innerSegs),
            ),
        ],
        tip:
            'Snip tiny V-reliefs in the curved seam allowance (stop 2 mm from stitch line).',
      ),
      MarkingStep(
        stepNumber: 4,
        pieceId: piece.id,
        stableId: '${piece.id}:v2:verify_cut',
        actionType: MarkingActionType.verifyCut,
        title: 'Verify ${piece.name} & Cut',
        startFromText: 'Full Panel',
        shortAction: piece.cutInstruction,
        instruction: 'Check total dimensions before cutting 2 mirrored panels.',
        highlightPath: piece.cutContour,
        verifyChecks: checks,
        primitives: [
          MarkingCurvePrimitive(
            path: piece.cutContour,
            style: MarkingLineStyle.solidCurrent,
          ),
          for (final n in piece.notches) MarkingNotchPrimitive(notch: n),
        ],
      ),
    ],
  );
}

({List<MarkingStep> steps, List<MarkingCheckItem> checks}) _buildBiasStripSteps(
  PatternDocument doc,
  PatternPiece piece,
  DisplayUnit unit, {
  bool useFractions = false,
}) {
  final box = piece.boundingBox();
  String fmt(double mm) => formatDisplayMeasurement(mm, unit, useFractions: useFractions);
  final checks = [
    MarkingCheckItem(
      label: 'Total Strip Length',
      valueMm: box.width,
      valueText: fmt(box.width),
      note: 'Full neck circumference + join ease',
    ),
    MarkingCheckItem(
      label: 'Strip Width',
      valueMm: box.height,
      valueText: fmt(box.height),
    ),
  ];

  return (
    checks: checks,
    steps: [
      MarkingStep(
        stepNumber: 1,
        pieceId: piece.id,
        stableId: 'bias_strip:v2:mark_strip',
        actionType: MarkingActionType.setupBox,
        title: 'Mark 45° Bias Piping Strip',
        startFromText: 'True 45° Bias Fold',
        shortAction: '${fmt(box.width)} long × ${fmt(box.height)} wide',
        instruction:
            'Fold straight selvage diagonally onto the cut cross-edge to get a crisp 45° line. Draw parallel strip ${fmt(box.width)} long × ${fmt(box.height)} wide.',
        dimensionMm: box.width,
        measureRows: [
          MarkingMeasureRow(
            label: 'Strip Length',
            valueMm: box.width,
            valueText: fmt(box.width),
            direction: 'Along 45° line',
          ),
          MarkingMeasureRow(
            label: 'Strip Width',
            valueMm: box.height,
            valueText: fmt(box.height),
            direction: 'Parallel width',
          ),
        ],
        primitives: [
          MarkingCurvePrimitive(
            path: piece.cutContour,
            style: MarkingLineStyle.solidCurrent,
          ),
        ],
        tip:
            'Join short ends at a 45° miter angle so piping lies completely flat around curves!',
      ),
      MarkingStep(
        stepNumber: 2,
        pieceId: piece.id,
        stableId: 'bias_strip:v2:verify_cut',
        actionType: MarkingActionType.verifyCut,
        title: 'Verify & Cut Bias Strip',
        startFromText: 'Full Strip',
        shortAction: piece.cutInstruction,
        instruction: 'Confirm length and width before cutting.',
        highlightPath: piece.cutContour,
        verifyChecks: checks,
        primitives: [
          MarkingCurvePrimitive(
            path: piece.cutContour,
            style: MarkingLineStyle.solidCurrent,
          ),
        ],
      ),
    ],
  );
}

({List<MarkingStep> steps, List<MarkingCheckItem> checks}) _buildGenericSteps(
  PatternPiece piece,
  DisplayUnit unit, {
  bool useFractions = false,
}) {
  final box = piece.boundingBox();
  String fmt(double mm) => formatDisplayMeasurement(mm, unit, useFractions: useFractions);
  return (
    checks: [
      MarkingCheckItem(
        label: 'Cut Size (W × H)',
        valueMm: box.width,
        valueText: '${fmt(box.width)} × ${fmt(box.height)}',
      ),
    ],
    steps: [
      MarkingStep(
        stepNumber: 1,
        pieceId: piece.id,
        stableId: '${piece.id}:v2:outline',
        actionType: MarkingActionType.verifyCut,
        title: 'Mark ${piece.name}',
        startFromText: 'Bottom-Left Origin (A)',
        shortAction: '${fmt(box.width)} × ${fmt(box.height)}',
        instruction:
            'Transfer closed outline (${fmt(box.width)} × ${fmt(box.height)}) — ${piece.cutInstruction}.',
        highlightPath: piece.cutContour,
        primitives: [
          MarkingCurvePrimitive(
            path: piece.cutContour,
            style: MarkingLineStyle.solidCurrent,
          ),
        ],
      ),
    ],
  );
}
