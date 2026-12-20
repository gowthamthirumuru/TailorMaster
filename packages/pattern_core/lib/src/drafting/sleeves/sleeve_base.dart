import 'dart:math' as math;

import '../../ir/annotations.dart';
import '../../ir/contour_path.dart';
import '../../ir/pattern_piece.dart';
import '../../math/cubic_bezier.dart';
import '../../math/solvers.dart';
import '../../math/units.dart';
import '../../math/vec2.dart';
import '../blouse/blouse_helpers.dart';
import '../blouse/blouse_inputs.dart';

/// Builds a parametric set-in sleeve (`cap`, `short`, `basic`, `elbow`,
/// `threeQuarter`, `full`) with binary-search bicep width so the sleeve cap
/// matches the bodice armhole plus target ease (`~0.5"–0.75"`).
PatternPiece buildBaseSleevePiece({
  required BlouseDraftRequest request,
  required BlouseDerivedMetrics metrics,
  Vec2 origin = Vec2.zero,
}) {
  final m = request.measurements;
  final c = request.customization;
  final sideSeam =
      c.sideSeamMm ?? inchToMm(request.fitPreset.defaultSideSeamIn);
  final hemMargin = inchToMm(0.5);
  final topMargin = inchToMm(0.5);

  final finishedLen = request.sleeveStyle.defaultLengthIn == null
      ? m.sleeveLengthMm
      : inchToMm(request.sleeveStyle.defaultLengthIn!);
  // Model sleeve shaping (slash-and-spread / flare multipliers).
  final puffLiftMm = request.sleeveStyle == BasicSleeveStyle.puff
      ? inchToMm(1.6)
      : 0.0;
  final totalH = finishedLen + hemMargin + topMargin + puffLiftMm;

  // Cap height (arm stitch height) scales cleanly by size unless overridden.
  final defaultCapIn = switch (request.sleeveStyle) {
    BasicSleeveStyle.cap => 2.25,
    BasicSleeveStyle.short => 2.75,
    BasicSleeveStyle.angel => 2.85,
    BasicSleeveStyle.puff => 4.25,
    _ => (mmToInch(metrics.effectiveUpperChestMm) / 11.5).clamp(2.75, 4.0),
  };
  final capHeight = (c.armStitchHeightMm ?? inchToMm(defaultCapIn))
      .clamp(
        inchToMm(1.75),
        math.max(inchToMm(2.0), finishedLen + puffLiftMm - inchToMm(0.5)),
      )
      .toDouble();

  // Target half-cap arc = half of bodice armhole + half of ease.
  final targetEase = request.fitPreset.sleeveCapEaseMm;
  final targetHalfArc = (metrics.totalArmholeArcMm + targetEase) / 2.0;

  // Solve bicep half-width so symmetric baseline S-curve matches target arc.
  final minBicepHalf = math.max(m.middleHandRoundMm / 2.0 * 0.9, inchToMm(4.5));
  final maxBicepHalf = math.max(minBicepHalf + inchToMm(5.0), inchToMm(12.0));

  final baseHemHalf = m.sleeveRoundMm / 2.0;
  final hemFlareFactor = switch (request.sleeveStyle) {
    BasicSleeveStyle.bell => 1.55,
    BasicSleeveStyle.angel => 1.48,
    BasicSleeveStyle.bishop => 1.38,
    BasicSleeveStyle.puff => 1.18,
    _ => 1.0,
  };
  final hemHalfStitch = baseHemHalf * hemFlareFactor;

  final baseBicepHalf = solveMonotonicBisection(
    min: minBicepHalf,
    max: maxBicepHalf,
    target: targetHalfArc,
    tolerance: 0.2,
    evaluate: (bHalf) {
      final cBack = _halfCapCurve(
        halfWidth: bHalf,
        capHeight: math.max(inchToMm(1.75), capHeight - topMargin - puffLiftMm),
        sideSign: -1.0,
        scoopBias: 0.0,
      );
      return cBack.arcLength();
    },
  );
  // Puff sleeve spreads crown & bicep horizontally for gather volume.
  final solvedBicepHalf = request.sleeveStyle == BasicSleeveStyle.puff
      ? baseBicepHalf + inchToMm(1.4)
      : baseBicepHalf;

  // Ensure hem width stays inside cut bounding box origin (centerX >= hem + sideSeam).
  final centerX = math.max(solvedBicepHalf, hemHalfStitch) + sideSeam;
  final hemCutY = 0.0;
  final hemStitchY = hemMargin;
  final bicepY = totalH - capHeight;
  final crownStitchY = totalH - topMargin;
  final crownY = totalH;

  final leftHemCutX = centerX - hemHalfStitch - sideSeam;
  final rightHemCutX = centerX + hemHalfStitch + sideSeam;
  final leftBicepCutX = centerX - solvedBicepHalf - sideSeam;
  final rightBicepCutX = centerX + solvedBicepHalf + sideSeam;

  // Asymmetric net STITCH crown (left = FRONT scoop, right = BACK loft).
  // Clamp control point Y >= bicepY so front cap never dips below bicep line.
  final frontCap = CubicBezier(
    Vec2(centerX - solvedBicepHalf, bicepY),
    Vec2(centerX - solvedBicepHalf * 0.56, bicepY),
    Vec2(centerX - solvedBicepHalf * 0.42, crownStitchY),
    Vec2(centerX, crownStitchY),
  );
  final backCap = CubicBezier(
    Vec2(centerX, crownStitchY),
    Vec2(centerX + solvedBicepHalf * 0.44, crownStitchY),
    Vec2(centerX + solvedBicepHalf * 0.60, bicepY + 8.0),
    Vec2(centerX + solvedBicepHalf, bicepY),
  );

  // Outer CUT crown offset upward by `topMargin` (true cap seam allowance),
  // anchored cleanly at `bicepY` so stitch contour never dips below cut edge.
  final frontCapCut = CubicBezier(
    Vec2(centerX - solvedBicepHalf, bicepY),
    Vec2(centerX - solvedBicepHalf * 0.56, bicepY),
    Vec2(centerX - solvedBicepHalf * 0.42, crownY),
    Vec2(centerX, crownY),
  );
  final backCapCut = CubicBezier(
    Vec2(centerX, crownY),
    Vec2(centerX + solvedBicepHalf * 0.44, crownY),
    Vec2(centerX + solvedBicepHalf * 0.60, bicepY + 8.0),
    Vec2(centerX + solvedBicepHalf, bicepY),
  );

  final stitchContour = ContourPath(
    id: 'sleeve_stitch',
    isClosed: true,
    segments: [
      LineSegment(
        Vec2(centerX - hemHalfStitch, hemStitchY),
        Vec2(centerX + hemHalfStitch, hemStitchY),
      ),
      LineSegment(
        Vec2(centerX + hemHalfStitch, hemStitchY),
        Vec2(centerX + solvedBicepHalf, bicepY),
      ),
      CubicSegment(backCap.reversed()),
      CubicSegment(frontCap.reversed()),
      LineSegment(
        Vec2(centerX - solvedBicepHalf, bicepY),
        Vec2(centerX - hemHalfStitch, hemStitchY),
      ),
    ],
  );

  final cutContour = ContourPath(
    id: 'sleeve_cut',
    isClosed: true,
    segments: [
      LineSegment(Vec2(leftHemCutX, hemCutY), Vec2(rightHemCutX, hemCutY)),
      LineSegment(Vec2(rightHemCutX, hemCutY), Vec2(rightBicepCutX, bicepY)),
      LineSegment(
        Vec2(rightBicepCutX, bicepY),
        Vec2(centerX + solvedBicepHalf, bicepY),
      ),
      CubicSegment(backCapCut.reversed()),
      CubicSegment(frontCapCut.reversed()),
      LineSegment(
        Vec2(centerX - solvedBicepHalf, bicepY),
        Vec2(leftBicepCutX, bicepY),
      ),
      LineSegment(Vec2(leftBicepCutX, bicepY), Vec2(leftHemCutX, hemCutY)),
    ],
  );

  final frontNotchPos = frontCapCut.pointAt(0.45);
  final backNotchPos = backCapCut.pointAt(0.55);

  final piece = PatternPiece(
    id: 'sleeve',
    name: request.sleeveStyle.label,
    cutContour: cutContour,
    stitchContour: stitchContour,
    cutQuantity: 2,
    isMirroredPair: true,
    grainType: GrainType.straight,
    notches: [
      NotchMark(
        position: Vec2(centerX, crownY),
        inwardNormal: const Vec2(0, -1),
        style: NotchStyle.centerTick,
        label: 'SHOULDER',
      ),
      NotchMark(
        position: frontNotchPos,
        inwardNormal: frontCap.rightNormalAt(0.45),
        style: NotchStyle.single,
        label: 'F',
      ),
      NotchMark(
        position: backNotchPos,
        inwardNormal: backCap.rightNormalAt(0.55),
        style: NotchStyle.double,
        label: 'B',
      ),
    ],
    grainline: Grainline(
      start: Vec2(centerX, hemStitchY + inchToMm(0.75)),
      end: Vec2(centerX, crownY - inchToMm(1.0)),
      label: 'GRAINLINE',
    ),
    anchors: {
      'crown': AnchorPoint(name: 'crown', position: Vec2(centerX, crownY)),
      'hemCenter': AnchorPoint(
        name: 'hemCenter',
        position: Vec2(centerX, hemCutY),
      ),
    },
    dimensions: [
      DimensionCallout(
        from: Vec2(leftHemCutX, hemCutY),
        to: Vec2(rightHemCutX, hemCutY),
        valueMm: rightHemCutX - leftHemCutX,
        label: 'Hem Cut',
      ),
      DimensionCallout(
        from: Vec2(leftBicepCutX, bicepY),
        to: Vec2(rightBicepCutX, bicepY),
        valueMm: rightBicepCutX - leftBicepCutX,
        label: 'Bicep Cut',
      ),
    ],
    labelPosition: Vec2(centerX, hemStitchY + (bicepY - hemStitchY) * 0.55),
  );

  return piece.translated(origin);
}

CubicBezier _halfCapCurve({
  required double halfWidth,
  required double capHeight,
  required double sideSign,
  required double scoopBias,
}) {
  return CubicBezier(
    Vec2(0, capHeight),
    Vec2(sideSign * halfWidth * 0.42, capHeight),
    Vec2(sideSign * halfWidth * 0.58, scoopBias),
    Vec2(sideSign * halfWidth, 0),
  );
}
