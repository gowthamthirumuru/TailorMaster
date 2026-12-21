import 'dart:math' as math;

import '../../ir/annotations.dart';
import '../../ir/contour_path.dart';
import '../../ir/pattern_piece.dart';
import '../../math/cubic_bezier.dart';
import '../../math/units.dart';
import '../../math/vec2.dart';
import '../necks/neck_shapes.dart';
import 'blouse_helpers.dart';
import 'blouse_inputs.dart';

/// Shared Back Bodice piece builder reused across all 5 blouse families.
PatternPiece buildSharedBackPiece({
  required BlouseDraftRequest request,
  required BlouseDerivedMetrics metrics,
  required double topMargin,
  required double botMargin,
  required double sideSeam,
  required double placket,
  required double neckBroad,
  required double slope,
  required bool isBackOpen,
}) {
  final m = request.measurements;
  final totalH = m.lengthMm + topMargin + botMargin;
  final topStitchY = totalH - topMargin;
  final botStitchY = botMargin;
  final underarmY = math.max(
    botStitchY + inchToMm(2.0),
    totalH - metrics.armholeHeightMm,
  );
  final neckBottomY = math.max(
    botStitchY + inchToMm(1.0),
    totalH - metrics.effectiveBackNeckDepthMm,
  );

  final centerX = 0.0;
  final neckTopX = metrics.neckTopXMm + placket;
  final halfShX = metrics.effectiveHalfShoulderMm + placket;
  final neckMargin = topMargin > 0
      ? math.min(inchToMm(0.25), topMargin * 0.6)
      : 0.0;
  final armholeSeam = (sideSeam > 0 || topMargin > 0)
      ? math.min(inchToMm(0.375), topMargin > 0 ? topMargin : inchToMm(0.375))
      : 0.0;
  final neckMaxX = math.max(neckTopX + neckMargin, halfShX - inchToMm(0.25));
  final chestStitchX = metrics.effectiveUpperChestMm / 4.0 + placket;
  final backDartTotalW = inchToMm(1.0);
  final waistStitchX =
      metrics.effectiveWaistMm / 4.0 + backDartTotalW + placket;
  final chestCutX = chestStitchX + sideSeam;
  final waistCutX = waistStitchX + sideSeam;
  final hemFlareX = waistCutX + (sideSeam > 0 ? inchToMm(0.35) : 0.0);

  final neckSegs = buildNeckCurveSegments(
    style: request.backNeckStyle,
    centerX: centerX,
    bottomY: neckBottomY,
    neckTopX: neckTopX,
    topY: totalH,
    broadWidthMm: neckBroad + placket,
    maxAllowedX: neckMaxX,
  );

  final armholeCut = buildBackArmholeBezier(
    halfShoulderX: halfShX + armholeSeam,
    shoulderTipY: totalH - slope,
    chestX: chestStitchX + armholeSeam,
    underarmY: underarmY + armholeSeam,
    bellyFactor: request.fitPreset.armholeBackBellyFactor,
  );

  final cutContour = ContourPath(
    id: 'back_cut',
    isClosed: true,
    segments: [
      LineSegment(const Vec2(0, 0), Vec2(centerX, neckBottomY)),
      ...neckSegs,
      LineSegment(
        Vec2(neckTopX, totalH),
        Vec2(halfShX + armholeSeam, totalH - slope),
      ),
      CubicSegment(armholeCut),
      LineSegment(
        Vec2(chestStitchX + armholeSeam, underarmY + armholeSeam),
        Vec2(
          math.max(chestCutX, chestStitchX + armholeSeam),
          underarmY + armholeSeam,
        ),
      ),
      LineSegment(
        Vec2(
          math.max(chestCutX, chestStitchX + armholeSeam),
          underarmY + armholeSeam,
        ),
        Vec2(waistCutX, botStitchY),
      ),
      LineSegment(Vec2(waistCutX, botStitchY), Vec2(hemFlareX, 0)),
      LineSegment(Vec2(hemFlareX, 0), const Vec2(0, 0)),
    ],
  );

  final neckStitchBottomY = math.max(
    botStitchY + inchToMm(0.5),
    neckBottomY - neckMargin,
  );
  final neckStitchTopX = math.min(
    halfShX - inchToMm(0.2),
    neckTopX + neckMargin,
  );
  final neckStitchSegs = buildNeckCurveSegments(
    style: request.backNeckStyle,
    centerX: placket,
    bottomY: neckStitchBottomY,
    neckTopX: neckStitchTopX,
    topY: topStitchY,
    broadWidthMm: neckBroad + neckMargin,
    maxAllowedX: neckMaxX,
  );
  final armholeStitch = buildBackArmholeBezier(
    halfShoulderX: halfShX,
    shoulderTipY: topStitchY - slope,
    chestX: chestStitchX,
    underarmY: underarmY,
    bellyFactor: request.fitPreset.armholeBackBellyFactor,
  );

  final stitchContour = ContourPath(
    id: 'back_stitch',
    isClosed: true,
    segments: [
      LineSegment(Vec2(placket, botStitchY), Vec2(placket, neckStitchBottomY)),
      ...neckStitchSegs,
      LineSegment(
        Vec2(neckStitchTopX, topStitchY),
        Vec2(halfShX, topStitchY - slope),
      ),
      CubicSegment(armholeStitch),
      LineSegment(
        Vec2(chestStitchX, underarmY),
        Vec2(waistStitchX, botStitchY),
      ),
      LineSegment(Vec2(waistStitchX, botStitchY), Vec2(placket, botStitchY)),
    ],
  );

  final dartCenterX = placket + (waistStitchX - placket) * 0.45;
  final dartHeight = math.min(
    inchToMm(4.25),
    math.max(inchToMm(2.5), underarmY - botStitchY - inchToMm(1.0)),
  );
  final backDart = DartAnnotation(
    id: 'back_waist_dart',
    apex: Vec2(dartCenterX, botStitchY + dartHeight),
    legStart: Vec2(dartCenterX - backDartTotalW / 2, botStitchY),
    legEnd: Vec2(dartCenterX + backDartTotalW / 2, botStitchY),
    stitchStopPoint: Vec2(dartCenterX, botStitchY + dartHeight),
    intakeMm: backDartTotalW,
    label: 'Back Dart',
  );

  return PatternPiece(
    id: 'back',
    name: 'Back Part',
    cutContour: cutContour,
    stitchContour: stitchContour,
    cutQuantity: isBackOpen ? 2 : 1,
    isCutOnFold: !isBackOpen,
    grainType: GrainType.straight,
    foldEdges: [
      if (!isBackOpen)
        FoldEdge(start: const Vec2(0, 0), end: Vec2(0, neckBottomY)),
    ],
    darts: [backDart],
    notches: [
      NotchMark(
        position: armholeCut.pointAt(0.55),
        inwardNormal: armholeCut.rightNormalAt(0.55),
        style: NotchStyle.double,
        label: 'B',
      ),
      NotchMark(
        position: Vec2(chestStitchX, underarmY),
        inwardNormal: const Vec2(0, -1),
        style: NotchStyle.single,
      ),
    ],
    grainline: Grainline(
      start: Vec2(chestStitchX * 0.48, botStitchY + inchToMm(0.75)),
      end: Vec2(chestStitchX * 0.48, underarmY - inchToMm(0.5)),
      label: 'GRAINLINE',
    ),
    anchors: {
      'neckTop': AnchorPoint(name: 'neckTop', position: Vec2(neckTopX, totalH)),
      'shoulderTip': AnchorPoint(
        name: 'shoulderTip',
        position: Vec2(halfShX, totalH - slope),
      ),
      'underarm': AnchorPoint(
        name: 'underarm',
        position: Vec2(chestStitchX, underarmY),
      ),
    },
    labelPosition: Vec2(chestStitchX * 0.48, (botStitchY + neckBottomY) * 0.5),
  );
}

/// Shared contoured Cross Patti / Yoke Belt builder reused by 3-Dart, 4-Dart,
/// Princess (optional), Katori, and Sabyasachi blouses.
({PatternPiece piece, double netCurveLenMm, double netStitchCurveLenMm}) buildSharedCrossPattiPiece({
  required BlouseDraftRequest request,
  required BlouseDerivedMetrics metrics,
  required double sideSeam,
  required double placket,
  required Vec2 origin,
  String id = 'cross_patti',
  String name = 'Cross Patti',
  double? overrideHookSideHeightMm,
  double? targetTopStitchArcMm,
}) {
  final c = request.customization;
  final hookSideH = math.max(
    inchToMm(1.5),
    overrideHookSideHeightMm ?? c.pattiHookSideHeightMm ?? inchToMm(4.0),
  );
  final stitchDip = safeClamp(
    c.pattiStitchSideHeightMm ?? inchToMm(1.5),
    inchToMm(0.25),
    math.max(inchToMm(0.5), hookSideH - inchToMm(1.0)),
  );
  final endH = math.max(
    inchToMm(1.25),
    math.min(hookSideH, hookSideH - stitchDip * 0.25),
  );
  final joinMargin = math.min(inchToMm(0.5), endH * 0.25);

  CubicBezier stitchCurveFor(double lenMm) {
    final srX = math.max(placket + inchToMm(1.0), lenMm - sideSeam);
    return CubicBezier(
      Vec2(placket, hookSideH - joinMargin),
      Vec2(
        placket + (srX - placket) * 0.35,
        hookSideH - stitchDip * 0.72 - joinMargin,
      ),
      Vec2(
        placket + (srX - placket) * 0.70,
        hookSideH - stitchDip * 0.48 - joinMargin,
      ),
      Vec2(srX, endH - joinMargin),
    );
  }

  double pattiLen =
      metrics.effectiveWaistMm / 4.0 + sideSeam + placket + inchToMm(0.5);
  if (targetTopStitchArcMm != null && targetTopStitchArcMm > inchToMm(2.0)) {
    // Solve exact patti length so net STITCH top curve matches Front net lower
    // stitch curve within <= 0.2 mm across all sizes 28"-46"!
    var lo = sideSeam + placket + inchToMm(2.0);
    var hi = math.max(lo + inchToMm(2.0), targetTopStitchArcMm + sideSeam + placket + inchToMm(2.5));
    for (var iter = 0; iter < 24; iter++) {
      final mid = (lo + hi) * 0.5;
      if (stitchCurveFor(mid).arcLength() < targetTopStitchArcMm) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    pattiLen = (lo + hi) * 0.5;
  }

  final topCurve = CubicBezier(
    Vec2(0, hookSideH),
    Vec2(pattiLen * 0.35, hookSideH - stitchDip * 0.72),
    Vec2(pattiLen * 0.70, hookSideH - stitchDip * 0.48),
    Vec2(pattiLen, endH),
  );

  final stitchRightX = math.max(placket + inchToMm(1.0), pattiLen - sideSeam);
  final stitchTopCurve = stitchCurveFor(pattiLen);

  final raw = PatternPiece(
    id: id,
    name: name,
    cutContour: ContourPath(
      id: '${id}_cut',
      isClosed: true,
      segments: [
        LineSegment(const Vec2(0, 0), Vec2(pattiLen, 0)),
        LineSegment(Vec2(pattiLen, 0), Vec2(pattiLen, endH)),
        CubicSegment(topCurve.reversed()),
        LineSegment(Vec2(0, hookSideH), const Vec2(0, 0)),
      ],
    ),
    stitchContour: ContourPath(
      id: '${id}_stitch',
      isClosed: true,
      segments: [
        LineSegment(Vec2(placket, joinMargin), Vec2(stitchRightX, joinMargin)),
        LineSegment(
          Vec2(stitchRightX, joinMargin),
          Vec2(stitchRightX, endH - joinMargin),
        ),
        CubicSegment(stitchTopCurve.reversed()),
        LineSegment(
          Vec2(placket, hookSideH - joinMargin),
          Vec2(placket, joinMargin),
        ),
      ],
    ),
    cutQuantity: 2,
    isCutOnFold: request.opening == BlouseOpening.backOpen,
    isMirroredPair: request.opening != BlouseOpening.backOpen,
    foldEdges: [
      if (request.opening == BlouseOpening.backOpen)
        FoldEdge(start: const Vec2(0, 0), end: Vec2(0, hookSideH)),
    ],
    grainType: GrainType.straight,
    grainline: Grainline(
      start: Vec2(pattiLen * 0.25, endH * 0.42),
      end: Vec2(pattiLen * 0.75, endH * 0.42),
      label: 'GRAINLINE',
    ),
    labelPosition: Vec2(pattiLen * 0.5, endH * 0.52),
  );

  final rotated = raw.rotated(math.pi / 2.0);
  final box = rotated.boundingBox();
  final placed = rotated.translated(origin - Vec2(box.minX, box.minY));
  return (
    piece: placed,
    netCurveLenMm: topCurve.arcLength(),
    netStitchCurveLenMm: stitchTopCurve.arcLength(),
  );
}

/// Returns the net effective side-seam height (excluding top/bottom 0.5" join
/// margins) of a Cross Patti or Yoke Belt created by [buildSharedCrossPattiPiece].
double computePattiNetSideHeightMm({
  required BlouseCustomization customization,
  double? overrideHookSideHeightMm,
}) {
  final hookSideH = math.max(
    inchToMm(1.5),
    overrideHookSideHeightMm ??
        customization.pattiHookSideHeightMm ??
        inchToMm(4.0),
  );
  final stitchDip = safeClamp(
    customization.pattiStitchSideHeightMm ?? inchToMm(1.5),
    inchToMm(0.25),
    math.max(inchToMm(0.5), hookSideH - inchToMm(1.0)),
  );
  final endH = math.max(
    inchToMm(1.25),
    math.min(hookSideH, hookSideH - stitchDip * 0.25),
  );
  return math.max(inchToMm(0.75), endH - inchToMm(1.0));
}

/// Computes the FULL neckline circumference (left + right halves of both back
/// and front neck curves) for sizing a true 45° bias facing/piping strip.
double computeFullNeckCircumferenceMm({
  required BlouseDraftRequest request,
  required BlouseDerivedMetrics metrics,
  required double backNeckBroadMm,
  required double frontNeckBroadMm,
}) {
  final backHalf = buildNeckCurveSegments(
    style: request.backNeckStyle,
    centerX: 0,
    bottomY: 0,
    neckTopX: metrics.neckTopXMm,
    topY: metrics.effectiveBackNeckDepthMm,
    broadWidthMm: backNeckBroadMm,
  );
  final frontHalf = buildNeckCurveSegments(
    style: request.frontNeckStyle,
    centerX: 0,
    bottomY: 0,
    neckTopX: metrics.neckTopXMm,
    topY: metrics.effectiveFrontNeckDepthMm,
    broadWidthMm: frontNeckBroadMm,
  );
  return 2.0 * (measureNeckArcMm(backHalf) + measureNeckArcMm(frontHalf));
}

/// Generates an auto-calculated **45° cross-bias (`ureb`) neck facing / piping strip**
/// sized from the actual full back & front neckline curve circumference.
PatternPiece buildBiasFacingStripPiece({
  required double totalNeckArcMm,
  required Vec2 origin,
  double stripWidthMm = 38.1, // 1.5" standard piping/facing strip
}) {
  final lengthMm = totalNeckArcMm + inchToMm(2.5);
  final sa = math.min(inchToMm(0.25), stripWidthMm * 0.25);
  final raw = PatternPiece(
    id: 'bias_strip',
    name: 'Bias Neck Strip',
    cutContour: ContourPath.fromPoints(
      [
        Vec2.zero,
        Vec2(lengthMm, 0),
        Vec2(lengthMm, stripWidthMm),
        Vec2(0, stripWidthMm),
      ],
      id: 'bias_strip_cut',
      isClosed: true,
    ),
    stitchContour: ContourPath.fromPoints(
      [
        Vec2(sa, sa),
        Vec2(lengthMm - sa, sa),
        Vec2(lengthMm - sa, stripWidthMm - sa),
        Vec2(sa, stripWidthMm - sa),
      ],
      id: 'bias_strip_stitch',
      isClosed: true,
    ),
    cutQuantity: 1,
    grainType: GrainType.crossBias45,
    grainline: Grainline(
      start: Vec2(lengthMm * 0.25, stripWidthMm * 0.2),
      end: Vec2(lengthMm * 0.25 + stripWidthMm * 0.6, stripWidthMm * 0.8),
      grainType: GrainType.crossBias45,
      label: '45° BIAS',
    ),
    labelPosition: Vec2(lengthMm * 0.55, stripWidthMm * 0.5),
  );
  return raw.translated(origin);
}
