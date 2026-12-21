import 'dart:math' as math;

import '../../ir/annotations.dart';
import '../../ir/contour_path.dart';
import '../../ir/pattern_document.dart';
import '../../ir/pattern_piece.dart';
import '../../math/cubic_bezier.dart';
import '../../math/units.dart';
import '../../math/vec2.dart';
import '../../validation/geometry_validator.dart';
import '../necks/neck_shapes.dart';
import '../sleeves/sleeve_base.dart';
import 'blouse_helpers.dart';
import 'blouse_inputs.dart';
import 'blouse_parts.dart';

/// True parametric **Shoulder Princess Cut Blouse** splitting the front bodice
/// cleanly from **shoulder seam midpoint `P_sh`** → bust apex → waist hem.
///
/// Both `shoulder_princess_center` and `shoulder_princess_side` share the exact
/// same continuous `princessCurve` (`0.00 mm` arc-length mismatch!).
PatternDocument draftShoulderPrincessBlouse(BlouseDraftRequest request) {
  final m = request.measurements;
  final c = request.customization;
  final p = request.fitPreset;
  final metrics = computeDerivedBlouseMetrics(request);

  final topMargin = c.topMarginMm ?? inchToMm(p.topMarginIn);
  final botMargin = c.bottomMarginMm ?? inchToMm(p.bottomMarginIn);
  final sideSeam = c.includeFrontSeamAllowance
      ? (c.sideSeamMm ?? inchToMm(p.defaultSideSeamIn))
      : 0.0;
  final isBackOpen = request.opening == BlouseOpening.backOpen;
  final isFrontOpen = request.opening == BlouseOpening.frontOpen;
  final hook = c.hookSeamMm ?? inchToMm(p.defaultHookSeamIn);
  final backPlacket = isBackOpen ? hook : 0.0;
  final frontPlacket = isFrontOpen ? hook : 0.0;
  final sa = inchToMm(0.375);
  final slope = c.shoulderShape.slopeMm;
  final gapMm = inchToMm(1.5);

  final backPiece = buildSharedBackPiece(
    request: request,
    metrics: metrics,
    topMargin: topMargin,
    botMargin: botMargin,
    sideSeam: c.includeBackSeamAllowance ? sideSeam : 0.0,
    placket: backPlacket,
    neckBroad: c.backNeckBroadMm ?? math.max(metrics.neckTopXMm + inchToMm(0.5), inchToMm(3.0)),
    slope: slope,
    isBackOpen: isBackOpen,
  );
  final backBox = backPiece.boundingBox();

  final totalH = m.lengthMm + topMargin + botMargin + metrics.extraFrontLengthMm;
  final topStitchY = totalH - topMargin;
  final underarmY = math.max(inchToMm(4.5), totalH - metrics.armholeHeightMm);
  final neckTopX = metrics.neckTopXMm + frontPlacket;
  final halfShX = metrics.effectiveHalfShoulderMm + frontPlacket;
  final chestStitchX = metrics.effectiveCenterChestMm / 4.0 + inchToMm(0.25) + frontPlacket;
  final waistStitchX = metrics.effectiveWaistMm / 4.0 + inchToMm(2.0) + frontPlacket;
  final chestCutX = chestStitchX + sideSeam;
  final waistCutX = waistStitchX + sideSeam;

  // Shoulder midpoint `P_sh` dividing strap into two equal halves
  final pShX = (neckTopX + halfShX) * 0.5;
  final pShY = totalH - slope * 0.5;
  final apexX = metrics.apexOffsetXMm + frontPlacket;
  final apexY = safeClamp(topStitchY - m.frontDartPointMm, inchToMm(3.0), underarmY - inchToMm(0.5));
  final neckBotY = math.max(inchToMm(3.5), totalH - metrics.effectiveFrontNeckDepthMm);

  final seamCurve = CubicBezier(
    Vec2(apexX, botMargin),
    Vec2(apexX + inchToMm(0.35), apexY * 0.85),
    Vec2(pShX + inchToMm(0.2), apexY + (pShY - apexY) * 0.45),
    Vec2(pShX, pShY),
  );
  final seamLen = seamCurve.arcLength();

  // Center Front Panel
  final neckBroadMm =
      c.frontNeckBroadMm ?? math.max(metrics.neckTopXMm + inchToMm(0.35), inchToMm(2.9));
  final neckMaxX = math.max(neckTopX + sa, pShX - inchToMm(0.25));
  final neckSegs = buildNeckCurveSegments(
    style: request.frontNeckStyle,
    centerX: 0,
    bottomY: neckBotY,
    neckTopX: neckTopX,
    topY: totalH,
    broadWidthMm: neckBroadMm,
    maxAllowedX: neckMaxX,
  );
  // True curved stitch offsets for both center & side princess panels (fixes straight-line shortcut!)
  final seamOffset = sa * 0.4;
  final shoulderStitchY = topStitchY - slope * 0.5;
  CubicBezier offsetSeam(double sign) {
    final p0 = seamCurve.p0 + seamCurve.rightNormalAt(0.0) * (sign * seamOffset);
    final p1 = seamCurve.p1 + seamCurve.rightNormalAt(0.33) * (sign * seamOffset);
    final p2 = seamCurve.p2 + seamCurve.rightNormalAt(0.67) * (sign * seamOffset);
    final rawP3 = seamCurve.p3 + seamCurve.rightNormalAt(1.0) * (sign * seamOffset);
    return CubicBezier(
      Vec2(p0.x, botMargin),
      p1,
      p2,
      Vec2(rawP3.x, math.min(rawP3.y, shoulderStitchY)),
    );
  }
  final cfSeamStitch = offsetSeam(-1.0);
  final sideSeamStitch = offsetSeam(1.0);
  final neckStitchBotY = math.max(botMargin + inchToMm(0.5), neckBotY - sa * 0.5);
  final neckStitchSegs = buildNeckCurveSegments(
    style: request.frontNeckStyle,
    centerX: frontPlacket,
    bottomY: neckStitchBotY,
    neckTopX: neckTopX,
    topY: topStitchY,
    broadWidthMm: neckBroadMm,
    maxAllowedX: neckMaxX,
  );

  final cfCut = ContourPath(
    id: 'shoulder_princess_center_cut',
    isClosed: true,
    segments: [
      LineSegment(Vec2.zero, Vec2(0, neckBotY)),
      ...neckSegs,
      LineSegment(Vec2(neckTopX, totalH), Vec2(pShX, pShY)),
      CubicSegment(seamCurve.reversed()),
      LineSegment(Vec2(apexX, botMargin), Vec2(apexX, 0)),
      LineSegment(Vec2(apexX, 0), Vec2.zero),
    ],
  );
  final cfStitch = ContourPath(
    id: 'shoulder_princess_center_stitch',
    isClosed: true,
    segments: [
      LineSegment(Vec2(frontPlacket, botMargin), Vec2(frontPlacket, neckStitchBotY)),
      ...neckStitchSegs,
      LineSegment(Vec2(neckTopX, topStitchY), cfSeamStitch.p3),
      CubicSegment(cfSeamStitch.reversed()),
      LineSegment(cfSeamStitch.p0, Vec2(frontPlacket, botMargin)),
    ],
  );

  final centerPiece = PatternPiece(
    id: 'shoulder_princess_center',
    name: 'Shoulder Princess CF',
    cutContour: cfCut,
    stitchContour: cfStitch,
    cutQuantity: isFrontOpen ? 2 : 1,
    isCutOnFold: !isFrontOpen,
    isMirroredPair: isFrontOpen,
    foldEdges: [if (!isFrontOpen) FoldEdge(start: Vec2.zero, end: Vec2(0, neckBotY))],
    notches: [
      NotchMark(
        position: seamCurve.pointAt(0.52),
        inwardNormal: seamCurve.leftNormalAt(0.52),
        style: NotchStyle.double,
        label: 'APEX',
      ),
    ],
    drillHoles: [Vec2(apexX, apexY)],
    grainline: Grainline(
      start: Vec2(apexX * 0.45, botMargin + inchToMm(1.0)),
      end: Vec2(apexX * 0.45, neckBotY - inchToMm(0.6)),
      label: 'GRAINLINE',
    ),
    labelPosition: Vec2(apexX * 0.48, (botMargin + neckBotY) * 0.52),
  ).translated(Vec2(0, backBox.maxY + gapMm));

  // Side Front Panel (shares exact `seamCurve`!)
  final armCut = buildFrontArmholeBezier(
    halfShoulderX: halfShX + sa,
    shoulderTipY: totalH - slope,
    chestX: chestStitchX + sa,
    underarmY: underarmY + sa,
    bellyFactor: p.armholeFrontBellyFactor,
    scoopMm: inchToMm(p.frontArmholeScoopIn),
  );
  final sideCut = ContourPath(
    id: 'shoulder_princess_side_cut',
    isClosed: true,
    segments: [
      LineSegment(Vec2(apexX, 0), Vec2(apexX, botMargin)),
      CubicSegment(seamCurve),
      LineSegment(Vec2(pShX, pShY), Vec2(halfShX + sa, totalH - slope)),
      CubicSegment(armCut),
      LineSegment(Vec2(chestStitchX + sa, underarmY + sa), Vec2(math.max(chestCutX, chestStitchX + sa), underarmY + sa)),
      LineSegment(Vec2(math.max(chestCutX, chestStitchX + sa), underarmY + sa), Vec2(waistCutX, botMargin)),
      LineSegment(Vec2(waistCutX, botMargin), Vec2(waistCutX, 0)),
      LineSegment(Vec2(waistCutX, 0), Vec2(apexX, 0)),
    ],
  );
  final armStitch = buildFrontArmholeBezier(
    halfShoulderX: halfShX,
    shoulderTipY: topStitchY - slope,
    chestX: chestStitchX,
    underarmY: underarmY,
    bellyFactor: p.armholeFrontBellyFactor,
    scoopMm: inchToMm(p.frontArmholeScoopIn),
  );
  final sideStitch = ContourPath(
    id: 'shoulder_princess_side_stitch',
    isClosed: true,
    segments: [
      CubicSegment(sideSeamStitch),
      LineSegment(sideSeamStitch.p3, Vec2(halfShX, topStitchY - slope)),
      CubicSegment(armStitch),
      LineSegment(Vec2(chestStitchX, underarmY), Vec2(waistStitchX, botMargin)),
      LineSegment(Vec2(waistStitchX, botMargin), sideSeamStitch.p0),
    ],
  );

  final centerBox = centerPiece.boundingBox();
  final sidePiece = PatternPiece(
    id: 'shoulder_princess_side',
    name: 'Shoulder Princess Side',
    cutContour: sideCut,
    stitchContour: sideStitch,
    cutQuantity: 2,
    isMirroredPair: true,
    notches: [
      NotchMark(
        position: seamCurve.pointAt(0.52),
        inwardNormal: seamCurve.rightNormalAt(0.52),
        style: NotchStyle.double,
        label: 'APEX',
      ),
    ],
    grainline: Grainline(
      start: Vec2((apexX + waistStitchX) * 0.5, botMargin + inchToMm(1.0)),
      end: Vec2((apexX + waistStitchX) * 0.5, underarmY - inchToMm(0.75)),
      label: 'GRAINLINE',
    ),
    labelPosition: Vec2((apexX + waistStitchX) * 0.5, (botMargin + underarmY) * 0.5),
  ).translated(Vec2(centerBox.maxX + gapMm - apexX, backBox.maxY + gapMm));

  final frontMaxY = math.max(centerPiece.boundingBox().maxY, sidePiece.boundingBox().maxY);
  final sleevePiece = buildBaseSleevePiece(
    request: request,
    metrics: metrics,
    origin: Vec2(0, frontMaxY + gapMm),
  );

  final pieces = [backPiece, centerPiece, sidePiece, sleevePiece];
  return PatternDocument(
    id: request.id,
    title: request.displayTitle,
    garmentCategory: 'blouse',
    templateId: request.templateId,
    formulaVersion: '2.1.0',
    pieces: pieces,
    diagnostics: pieces.expand((pc) => validatePatternPiece(pc)).toList(),
    computedMetricsMm: {
      'effectiveUpperChest': metrics.effectiveUpperChestMm,
      'effectiveCenterChest': metrics.effectiveCenterChestMm,
      'effectiveWaist': metrics.effectiveWaistMm,
      'totalArmholeArc': metrics.totalArmholeArcMm,
      'princessSeamArcMm': seamLen,
    },
    metadata: {
      'family': request.family.name,
      'catalogFamilyLabel': request.family.label,
      'opening': request.opening.code,
      'hasPatti': 'false',
    },
  );
}
