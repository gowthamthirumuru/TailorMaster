import 'dart:math' as math;

import '../ir/annotations.dart';
import '../ir/marking_step.dart';
import '../ir/pattern_document.dart';
import '../ir/pattern_piece.dart';
import '../math/tailor_fractions.dart';
import '../math/units.dart';
import 'marking_models.dart';

/// Dedicated Marking Guide v3 builders for Sprint 1 & Phase 1B specialized
/// blouse pieces (peplum/compass skirts, double katori split cups, shoulder
/// princess panels, corset panels, angrakha wrap, collars, patches, cuffs, and
/// contrast yokes).
({List<MarkingStep> steps, List<MarkingCheckItem> checks})?
buildSpecializedMarkingSteps({
  required PatternDocument doc,
  required PatternPiece piece,
  required DisplayUnit unit,
  bool useFractions = false,
}) {
  String fmt(double mm) =>
      formatDisplayMeasurement(mm, unit, useFractions: useFractions);
  final id = piece.id;

  if (id == 'peplum_skirt' ||
      id == 'umbrella_flounce' ||
      id == 'cape_mini_cloak') {
    return _buildCompassSwingSteps(piece, fmt);
  }
  if (id == 'double_katori_upper' || id == 'double_katori_lower') {
    return _buildDoubleKatoriSteps(doc, piece, fmt);
  }
  if (id == 'shoulder_princess_center' || id == 'shoulder_princess_side') {
    return _buildShoulderPrincessSteps(doc, piece, fmt);
  }
  if (id == 'corset_cf' ||
      id == 'corset_mid' ||
      id == 'corset_side' ||
      id == 'corset_modesty_panel') {
    return _buildCorsetPanelSteps(piece, fmt);
  }
  if (id == 'angrakha_front') {
    return _buildAngrakhaWrapSteps(doc, piece, fmt);
  }
  if (id.startsWith('collar_')) {
    return _buildCollarSteps(doc, piece, fmt);
  }
  if (id.startsWith('patch_') ||
      id == 'sleeve_cuff' ||
      id == 'upper_shoulder_yoke' ||
      id == 'jacket_front_facing' ||
      id == 'bardot_bicep_band' ||
      id == 'split_back_upper_yoke' ||
      id == 'asymmetric_pleat_drape' ||
      id == 'choli_tie_strap') {
    return _buildContrastOrTrimSteps(piece, fmt);
  }
  return null;
}

/// Optional **Folded Canvas Cutout Guide** step appended to Back Part when
/// decorative back-drop cutouts (`internalCutouts`) exist on ASTM L11.
MarkingStep? buildBackCutoutStep({
  required PatternPiece piece,
  required int stepNumber,
  required DisplayUnit unit,
  bool useFractions = false,
}) {
  if (piece.internalCutouts.isEmpty) return null;
  String fmt(double mm) =>
      formatDisplayMeasurement(mm, unit, useFractions: useFractions);
  final primary = piece.internalCutouts.first;
  final cBox = primary.boundingBox();
  final pBox = piece.boundingBox();
  final topDrop = (pBox.maxY - cBox.maxY).abs();
  final centerOffset = (cBox.center.x - pBox.minX).abs();

  return MarkingStep(
    stepNumber: stepNumber,
    pieceId: piece.id,
    stableId: 'back:v3:backdrop_cutout',
    actionType: MarkingActionType.plotCurve,
    title: 'Cut Back Drop Cutout (${piece.internalCutouts.length})',
    startFromText: 'Folded Buckram / Canvas',
    shortAction: 'Window ${fmt(cBox.width)} × ${fmt(cBox.height)}',
    instruction:
        'Trace the ${piece.internalCutouts.length} cutout opening(s) onto folded fusing canvas first (${fmt(cBox.width)} wide × ${fmt(cBox.height)} tall, starting ${fmt(topDrop)} DOWN from shoulder top and ${fmt(centerOffset)} RIGHT of center). Fuse onto lining, stitch inside the line, then snip & turn neatly.',
    dimensionMm: cBox.height,
    highlightPath: primary,
    measureRows: [
      MarkingMeasureRow(
        label: 'Cutout Size (W × H)',
        valueMm: cBox.width,
        valueText: '${fmt(cBox.width)} × ${fmt(cBox.height)}',
        direction: 'Inner window',
      ),
      MarkingMeasureRow(
        label: 'Top Margin from Shoulder',
        valueMm: topDrop,
        valueText: fmt(topDrop),
        direction: '↓ DOWN',
      ),
      MarkingMeasureRow(
        label: 'Bridge from Center',
        valueMm: centerOffset,
        valueText: fmt(centerOffset),
        direction: '→ RIGHT',
      ),
    ],
    primitives: [
      for (final cutout in piece.internalCutouts)
        MarkingCurvePrimitive(
          path: cutout,
          style: MarkingLineStyle.curveGuide,
        ),
    ],
    tip:
        'Clip curved inner corners every ½" (stop 2 mm before stitches) so the cutout turns flat with zero puckering.',
  );
}

({List<MarkingStep> steps, List<MarkingCheckItem> checks})
_buildCompassSwingSteps(PatternPiece piece, String Function(double) fmt) {
  final box = piece.boundingBox();
  final outerR = math.max(box.width * 0.5, box.height);
  final approxInnerR = math.max(inchToMm(2.0), outerR * 0.42);
  final dropLen = math.max(inchToMm(2.0), outerR - approxInnerR);
  final checks = [
    MarkingCheckItem(
      label: 'Outer Arc Span',
      valueMm: box.width,
      valueText: fmt(box.width),
      note: 'Folded half-circle width',
    ),
    MarkingCheckItem(
      label: 'Flounce / Drop Height',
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
        stableId: '${piece.id}:v3:compass_inner',
        actionType: MarkingActionType.setupBox,
        title: 'Compass-Swing Inner & Outer Arcs',
        startFromText: 'Folded Apex Corner',
        shortAction: 'Swing radius R₁ ≈ ${fmt(approxInnerR)} → R₂ ≈ ${fmt(outerR)}',
        instruction:
            'Fold cloth into a crisp square corner. Hold measuring tape zero-mark steady at the apex corner like a compass! Swing chalk at inner waist/arm radius (~${fmt(approxInnerR)}) and again at outer hem radius (~${fmt(outerR)}) so the flare hangs even all around.',
        dimensionMm: outerR,
        measureRows: [
          MarkingMeasureRow(
            label: 'Inner Radius (R₁)',
            valueMm: approxInnerR,
            valueText: fmt(approxInnerR),
            direction: 'Hold 0" at corner',
          ),
          MarkingMeasureRow(
            label: 'Outer Hem Radius (R₂)',
            valueMm: outerR,
            valueText: fmt(outerR),
            direction: 'Swing smooth arc',
          ),
          MarkingMeasureRow(
            label: 'Finished Drop Length',
            valueMm: dropLen,
            valueText: fmt(dropLen),
            direction: 'Along radial grain',
          ),
        ],
        primitives: [
          MarkingCurvePrimitive(
            path: piece.cutContour,
            style: MarkingLineStyle.curveGuide,
          ),
        ],
        tip:
            'Let circular pieces hang overnight before hemming — bias sides naturally drop ~¼" to ½"!',
      ),
      MarkingStep(
        stepNumber: 2,
        pieceId: piece.id,
        stableId: '${piece.id}:v3:verify_cut',
        actionType: MarkingActionType.verifyCut,
        title: 'Verify ${piece.name} & Cut',
        startFromText: 'Folded Arc',
        shortAction: piece.cutInstruction,
        instruction:
            'Check inner waist arc matches bodice waist before cutting on the outer chalk arc.',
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
_buildDoubleKatoriSteps(
  PatternDocument doc,
  PatternPiece piece,
  String Function(double) fmt,
) {
  final box = piece.boundingBox();
  final eqArc = doc.computedMetricsMm['katoriEquatorArcMm'] ?? box.width;
  final isUpper = piece.id == 'double_katori_upper';
  final checks = [
    MarkingCheckItem(
      label: 'Panel Width × Height',
      valueMm: box.width,
      valueText: '${fmt(box.width)} × ${fmt(box.height)}',
    ),
    MarkingCheckItem(
      label: 'Matched Equator Arc',
      valueMm: eqArc,
      valueText: fmt(eqArc),
      note: '0.00 mm parity with mate cup',
    ),
  ];

  return (
    checks: checks,
    steps: [
      MarkingStep(
        stepNumber: 1,
        pieceId: piece.id,
        stableId: '${piece.id}:v3:grain_box',
        actionType: MarkingActionType.setupBox,
        title: isUpper
            ? 'Align Upper Cup on 45° Cross Bias'
            : 'Align Lower Cradle on 0° Straight Grain',
        startFromText: 'Bottom-Left Origin (A)',
        shortAction: 'Box ${fmt(box.width)} × ${fmt(box.height)}',
        instruction: isUpper
            ? 'Place Upper Katori Cup strictly on 45° cross bias so the bust dome molds smoothly with zero wrinkles. Draw box ${fmt(box.width)} wide × ${fmt(box.height)} tall.'
            : 'Place Lower Katori Cradle strictly on 0° straight grain so it lifts and supports the bust firmly. Draw box ${fmt(box.width)} wide × ${fmt(box.height)} tall.',
        dimensionMm: box.height,
        measureRows: [
          MarkingMeasureRow(
            label: 'Cut Width',
            valueMm: box.width,
            valueText: fmt(box.width),
            direction: '→ RIGHT',
          ),
          MarkingMeasureRow(
            label: 'Cut Height',
            valueMm: box.height,
            valueText: fmt(box.height),
            direction: '↑ UP',
          ),
          MarkingMeasureRow(
            label: 'Grain Direction',
            valueMm: 0,
            valueText: isUpper ? '45° Bias' : '0° Straight',
            direction: isUpper ? '↗ Diagonal' : '↑ Lengthwise',
          ),
        ],
        primitives: [
          MarkingCurvePrimitive(
            path: piece.cutContour,
            style: MarkingLineStyle.curveGuide,
          ),
        ],
        tip: isUpper
            ? 'Pin the double apex notch FIRST when joining Upper and Lower cups.'
            : 'Never cut the lower cradle on bias — it will sag after one wash.',
      ),
      MarkingStep(
        stepNumber: 2,
        pieceId: piece.id,
        stableId: '${piece.id}:v3:equator_seam',
        actionType: MarkingActionType.plotCurve,
        title: 'Mark Equator Split Seam & Notch',
        startFromText: 'Apex Double Notch',
        shortAction: 'Shared arc ${fmt(eqArc)}',
        instruction:
            'Mark the curved bust-equator join edge (${fmt(eqArc)}) and snip the double APEX notch at the center so both upper and lower cups lock together with zero puckers.',
        dimensionMm: eqArc,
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
_buildShoulderPrincessSteps(
  PatternDocument doc,
  PatternPiece piece,
  String Function(double) fmt,
) {
  final box = piece.boundingBox();
  final seamArc = doc.computedMetricsMm['princessSeamArcMm'] ?? box.height;
  final isCenter = piece.id == 'shoulder_princess_center';
  final checks = [
    MarkingCheckItem(
      label: 'Panel Size (W × H)',
      valueMm: box.width,
      valueText: '${fmt(box.width)} × ${fmt(box.height)}',
    ),
    MarkingCheckItem(
      label: 'Princess Seam Arc',
      valueMm: seamArc,
      valueText: fmt(seamArc),
      note: 'Exact CF ↔ Side match',
    ),
  ];

  return (
    checks: checks,
    steps: [
      MarkingStep(
        stepNumber: 1,
        pieceId: piece.id,
        stableId: '${piece.id}:v3:panel_outline',
        actionType: MarkingActionType.setupBox,
        title: isCenter
            ? 'Mark Shoulder Princess Center Panel'
            : 'Mark Shoulder Princess Side Panel',
        startFromText: 'Bottom-Left Origin (A)',
        shortAction: 'Box ${fmt(box.width)} × ${fmt(box.height)}',
        instruction: isCenter
            ? 'Keep left edge on ${piece.isCutOnFold ? "FOLD" : "straight front placket"}. Mark the panel from shoulder midpoint P_sh down past the bust apex to the waist hem.'
            : 'Align straight grain lengthwise. Mark the side panel starting from the exact same shoulder midpoint P_sh down to the waist hem.',
        dimensionMm: box.height,
        measureRows: [
          MarkingMeasureRow(
            label: 'Cut Width × Height',
            valueMm: box.width,
            valueText: '${fmt(box.width)} × ${fmt(box.height)}',
            direction: 'From A',
          ),
          MarkingMeasureRow(
            label: 'Shared Seam Arc',
            valueMm: seamArc,
            valueText: fmt(seamArc),
            direction: 'P_sh → Apex → Waist',
          ),
        ],
        primitives: [
          MarkingCurvePrimitive(
            path: piece.cutContour,
            style: MarkingLineStyle.curveGuide,
          ),
          for (final n in piece.notches) MarkingNotchPrimitive(notch: n),
        ],
        tip:
            'Always pin the double APEX notch first, then pin upward to P_sh and downward to waist.',
      ),
      MarkingStep(
        stepNumber: 2,
        pieceId: piece.id,
        stableId: '${piece.id}:v3:verify_cut',
        actionType: MarkingActionType.verifyCut,
        title: 'Verify ${piece.name} & Cut',
        startFromText: 'Full Panel',
        shortAction: piece.cutInstruction,
        instruction: 'Verify seam arc length matches its mate panel before cutting.',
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
_buildCorsetPanelSteps(PatternPiece piece, String Function(double) fmt) {
  final box = piece.boundingBox();
  final hasBoning = piece.internalLines.any(
    (l) => l.id?.contains('boning') ?? false,
  );
  final hasGrommets = piece.drillHoles.isNotEmpty;
  final checks = [
    MarkingCheckItem(
      label: 'Panel Width × Height',
      valueMm: box.width,
      valueText: '${fmt(box.width)} × ${fmt(box.height)}',
    ),
    if (hasBoning)
      const MarkingCheckItem(
        label: 'Boning Channel',
        valueMm: 0,
        valueText: 'Mark center rail',
        note: 'Leave ½" clear at top/bottom',
      ),
  ];

  return (
    checks: checks,
    steps: [
      MarkingStep(
        stepNumber: 1,
        pieceId: piece.id,
        stableId: '${piece.id}:v3:corset_mark',
        actionType: MarkingActionType.setupBox,
        title: 'Mark ${piece.name}',
        startFromText: 'Bottom-Left Origin (A)',
        shortAction: 'Panel ${fmt(box.width)} × ${fmt(box.height)}',
        instruction:
            'Align lengthwise grainline vertically so the corset never twists under tension. Trace outline, basque hem angle, and ${hasBoning ? "center boning channel line" : "seam lines"}.${hasGrommets ? " Punch/chalk ${piece.drillHoles.length} back lacing grommets." : ""}',
        dimensionMm: box.height,
        measureRows: [
          MarkingMeasureRow(
            label: 'Cut Width',
            valueMm: box.width,
            valueText: fmt(box.width),
            direction: '→ RIGHT',
          ),
          MarkingMeasureRow(
            label: 'Cut Height',
            valueMm: box.height,
            valueText: fmt(box.height),
            direction: '↑ UP',
          ),
        ],
        primitives: [
          MarkingCurvePrimitive(
            path: piece.cutContour,
            style: MarkingLineStyle.solidCurrent,
          ),
          for (final ln in piece.internalLines)
            MarkingCurvePrimitive(
              path: ln,
              style: MarkingLineStyle.dashedReference,
            ),
          for (final hole in piece.drillHoles)
            MarkingPointPrimitive(position: hole, label: '○'),
        ],
        tip:
            'Use firm cotton coutil or double canvas interfacing inside corset panels for zero roll.',
      ),
    ],
  );
}

({List<MarkingStep> steps, List<MarkingCheckItem> checks})
_buildAngrakhaWrapSteps(
  PatternDocument doc,
  PatternPiece piece,
  String Function(double) fmt,
) {
  final box = piece.boundingBox();
  final overlap = doc.computedMetricsMm['angrakhaOverlapMm'] ?? inchToMm(2.55);
  final checks = [
    MarkingCheckItem(
      label: 'Full Unfolded Width',
      valueMm: box.width,
      valueText: fmt(box.width),
    ),
    MarkingCheckItem(
      label: 'Diagonal Overlap',
      valueMm: overlap,
      valueText: fmt(overlap),
      note: 'Past Center-Front line',
    ),
  ];

  return (
    checks: checks,
    steps: [
      MarkingStep(
        stepNumber: 1,
        pieceId: piece.id,
        stableId: 'angrakha_front:v3:wrap_guide',
        actionType: MarkingActionType.setupBox,
        title: 'Mark Diagonal Wrap Front & CF Line',
        startFromText: 'Single Unfolded Layer',
        shortAction: 'Overlap ${fmt(overlap)} past CF',
        instruction:
            'Mark the full unfolded front width (${fmt(box.width)} × ${fmt(box.height)}). Draw the vertical Center-Front reference line ${fmt(overlap)} from the left edge and mark the dori tie anchor dot on the lower wrap point.',
        dimensionMm: overlap,
        measureRows: [
          MarkingMeasureRow(
            label: 'Total Cut Size',
            valueMm: box.width,
            valueText: '${fmt(box.width)} × ${fmt(box.height)}',
            direction: 'Cut 2 mirrored',
          ),
          MarkingMeasureRow(
            label: 'Wrap Overlap Past CF',
            valueMm: overlap,
            valueText: fmt(overlap),
            direction: '→ from left edge',
          ),
        ],
        verifyChecks: checks,
        primitives: [
          MarkingCurvePrimitive(
            path: piece.cutContour,
            style: MarkingLineStyle.solidCurrent,
          ),
          for (final ln in piece.internalLines)
            MarkingCurvePrimitive(
              path: ln,
              style: MarkingLineStyle.foldRibbon,
            ),
          for (final hole in piece.drillHoles)
            MarkingPointPrimitive(position: hole, label: 'DORI'),
        ],
        tip:
            'Sew an inner hidden button/tie on the under-flap so the wrap stays flat while sitting.',
      ),
    ],
  );
}

({List<MarkingStep> steps, List<MarkingCheckItem> checks}) _buildCollarSteps(
  PatternDocument doc,
  PatternPiece piece,
  String Function(double) fmt,
) {
  final box = piece.boundingBox();
  final bn = doc.computedMetricsMm['backNeckArcMm'] ?? box.width * 0.4;
  final fn = doc.computedMetricsMm['frontNeckArcMm'] ?? box.width * 0.6;
  final checks = [
    MarkingCheckItem(
      label: 'Collar Half-Length',
      valueMm: box.width,
      valueText: fmt(box.width),
      note: 'Measured BN + FN arc',
    ),
    MarkingCheckItem(
      label: 'Stand / Roll Height',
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
        stableId: '${piece.id}:v3:arc_check',
        actionType: MarkingActionType.setupBox,
        title: 'Fuse & Mark ${piece.name}',
        startFromText: piece.isCutOnFold ? 'Folded Buckram Edge' : 'Left Origin (A)',
        shortAction: '${fmt(box.width)} × ${fmt(box.height)}',
        instruction:
            'Always trace collar pieces directly onto fusible paper canvas/buckram FIRST. Verify bottom neck arc (${fmt(box.width)}) matches your bodice Back+Front neck (~${fmt(bn + fn)}). Iron cleanly before trimming.',
        dimensionMm: box.width,
        verifyChecks: checks,
        primitives: [
          MarkingCurvePrimitive(
            path: piece.cutContour,
            style: MarkingLineStyle.solidCurrent,
          ),
          for (final n in piece.notches) MarkingNotchPrimitive(notch: n),
        ],
        tip:
            'Snip a tiny notch at the Center-Back midpoint and Shoulder-Join mark so the collar sits evenly.',
      ),
    ],
  );
}

({List<MarkingStep> steps, List<MarkingCheckItem> checks})
_buildContrastOrTrimSteps(PatternPiece piece, String Function(double) fmt) {
  final box = piece.boundingBox();
  final grainText = piece.grainType == GrainType.crossBias45
      ? '45° Cross Bias'
      : '0° Straight Grain';
  final checks = [
    MarkingCheckItem(
      label: 'Cut Size (W × H)',
      valueMm: box.width,
      valueText: '${fmt(box.width)} × ${fmt(box.height)}',
      note: grainText,
    ),
  ];

  return (
    checks: checks,
    steps: [
      MarkingStep(
        stepNumber: 1,
        pieceId: piece.id,
        stableId: '${piece.id}:v3:contrast_mark',
        actionType: MarkingActionType.verifyCut,
        title: 'Mark ${piece.name}',
        startFromText: grainText,
        shortAction: '${fmt(box.width)} × ${fmt(box.height)}',
        instruction:
            'Cut from contrast fabric, border zari, or fused canvas as desired. Align on $grainText and transfer the closed outline (${fmt(box.width)} × ${fmt(box.height)}) — ${piece.cutInstruction}.',
        dimensionMm: box.width,
        verifyChecks: checks,
        primitives: [
          MarkingCurvePrimitive(
            path: piece.cutContour,
            style: MarkingLineStyle.solidCurrent,
          ),
        ],
        tip:
            'If using zari/embroidered border, align the woven pattern symmetrically before cutting.',
      ),
    ],
  );
}
