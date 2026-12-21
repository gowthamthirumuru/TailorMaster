import 'dart:math' as math;

import '../../ir/annotations.dart';
import '../../ir/contour_path.dart';
import '../../ir/pattern_document.dart';
import '../../ir/pattern_piece.dart';
import '../../math/cubic_bezier.dart';
import '../../math/units.dart';
import '../../math/vec2.dart';
import '../../validation/diagnostics.dart';
import '../../validation/geometry_validator.dart';
import '../../validation/measurement_validator.dart';
import '../necks/neck_shapes.dart';
import '../sleeves/fancy_sleeves.dart';
import '../sleeves/sleeve_base.dart';
import 'blouse_helpers.dart';
import 'blouse_inputs.dart';
import 'blouse_parts.dart';

/// Parametric generator for the classic Indian **3-Dart Basic Blouse**
/// (`FO`/`BO` × `WP`/`WOP`), matching the `Size 40` reference layout while
/// fixing all Gen 1 defects (closed contours, ASTM layers, notches, grainlines,
/// cup-delta compensation, and seam-length checks).
PatternDocument draftThreeDartBlouse(
  BlouseDraftRequest request, {
  double extraSideDartIntakeMm = 0.0,
}) {
  final m = request.measurements;
  final c = request.customization;
  final p = request.fitPreset;

  final diagnostics = <PatternDiagnostic>[
    ...validateBlouseMeasurements(
      lengthMm: m.lengthMm,
      upperChestMm: m.upperChestMm,
      centerChestMm: m.centerChestMm,
      waistMm: m.waistMm,
      fullShoulderMm: m.fullShoulderMm,
      strapWidthMm: m.strapWidthMm,
      frontNeckDepthMm: m.frontNeckDepthMm,
      backNeckDepthMm: m.backNeckDepthMm,
      frontDartPointMm: m.frontDartPointMm,
      armholeRoundMm: m.armholeRoundMm,
      sleeveLengthMm: m.sleeveLengthMm,
      sleeveRoundMm: m.sleeveRoundMm,
      middleHandRoundMm: m.middleHandRoundMm,
      source: m.source,
    ),
  ];

  final metrics = computeDerivedBlouseMetrics(request);

  final topMargin = c.topMarginMm ?? inchToMm(p.topMarginIn);
  final botMargin = c.bottomMarginMm ?? inchToMm(p.bottomMarginIn);
  final backSideSeam = c.includeBackSeamAllowance
      ? (c.sideSeamMm ?? inchToMm(p.defaultSideSeamIn))
      : 0.0;
  final frontSideSeam = c.includeFrontSeamAllowance
      ? (c.sideSeamMm ?? inchToMm(p.defaultSideSeamIn))
      : 0.0;

  final isBackOpen = request.opening == BlouseOpening.backOpen;
  final isFrontOpen = request.opening == BlouseOpening.frontOpen;
  final defaultHook = inchToMm(p.defaultHookSeamIn);
  final backPlacket = isBackOpen ? (c.hookSeamMm ?? defaultHook) : 0.0;
  final frontPlacket = isFrontOpen ? (c.hookSeamMm ?? defaultHook) : 0.0;

  final backNeckBroad =
      c.backNeckBroadMm ??
      math.max(metrics.neckTopXMm + inchToMm(0.5), inchToMm(3.0));
  final frontNeckBroad =
      c.frontNeckBroadMm ??
      math.max(metrics.neckTopXMm + inchToMm(0.35), inchToMm(2.9));

  final slope = c.shoulderShape.slopeMm;
  final gapMm = inchToMm(1.5);

  // 1) BACK PART (shared across all 5 blouse families)
  final backPiece = buildSharedBackPiece(
    request: request,
    metrics: metrics,
    topMargin: topMargin,
    botMargin: botMargin,
    sideSeam: backSideSeam,
    placket: backPlacket,
    neckBroad: backNeckBroad,
    slope: slope,
    isBackOpen: isBackOpen,
  );
  final backBox = backPiece.boundingBox();

  // 2) FRONT PART (placed cleanly above Back — drafted first so exact net
  // lower stitch arc drives exact Cross Patti top-curve length parity!)
  final frontOriginY = backBox.maxY + gapMm;
  final frontResult = _buildFrontPiece(
    request: request,
    metrics: metrics,
    topMargin: topMargin,
    botMargin: botMargin,
    sideSeam: frontSideSeam,
    placket: frontPlacket,
    neckBroad: frontNeckBroad,
    slope: slope,
    isFrontOpen: isFrontOpen,
    origin: Vec2(0, frontOriginY),
    extraSideDartIntakeMm: extraSideDartIntakeMm,
  );
  final frontPiece = frontResult.piece;
  final frontLowerEdgeArc = frontResult.netLowerWaistLenMm;
  final frontBox = frontPiece.boundingBox();

  // 3) CROSS PATTI (optional, rotated 90° beside Back, exact stitch parity!)
  PatternPiece? pattiPiece;
  double? pattiTopEdgeArc;
  if (request.hasPatti) {
    final pattiResult = buildSharedCrossPattiPiece(
      request: request,
      metrics: metrics,
      sideSeam: frontSideSeam,
      placket: frontPlacket,
      origin: Vec2(backBox.maxX + gapMm, inchToMm(1.5)),
      targetTopStitchArcMm: frontLowerEdgeArc,
    );
    pattiPiece = pattiResult.piece;
    pattiTopEdgeArc = pattiResult.netStitchCurveLenMm;
  }

  // 4) SLEEVE (placed cleanly above Front)
  final sleevePiece = buildBaseSleevePiece(
    request: request,
    metrics: metrics,
    origin: Vec2(0, frontBox.maxY + gapMm),
  );

  // Measure actual sleeve cap arc for Fit Check pill!
  final sleeveStitch = sleevePiece.stitchContour!;
  final sleeveCapArcMm = sleeveStitch.segments.whereType<CubicSegment>().fold(
    0.0,
    (sum, seg) => sum + seg.arcLength(),
  );

  // Measure exact stitch side seam lengths directly for Back-vs-Front verification.
  final backStitchSide = backPiece.stitchContour!.segments
      .whereType<LineSegment>()
      .where((s) => (s.start.x - s.end.x).abs() < 60 && s.start.y > s.end.y)
      .fold<double>(0.0, (m, s) => math.max(m, s.arcLength()));
  final frontStitchSide = frontResult.netSideSeamLenMm;
  final pattiNetSideH = request.hasPatti
      ? computePattiNetSideHeightMm(customization: c)
      : 0.0;

  final pieces = <PatternPiece>[
    backPiece,
    frontPiece,
    if (pattiPiece != null) pattiPiece,
    sleevePiece,
  ];

  final doc = PatternDocument(
    id: request.id,
    title: request.displayTitle,
    garmentCategory: 'blouse',
    templateId: request.templateId,
    formulaVersion: '1.0.0',
    pieces: pieces,
    diagnostics: [
      ...diagnostics,
      ...pieces.expand((pc) => validatePatternPiece(pc)),
      if (checkSeamMatch(
            pairName: 'Armhole vs Sleeve Cap',
            lengthAMm: metrics.totalArmholeArcMm,
            lengthBMm: sleeveCapArcMm,
            minEaseMm: inchToMm(0.0),
            maxEaseMm: sleeveMaxEaseMm(request.sleeveStyle),
          )
          case final warn?)
        warn,
      if (pattiTopEdgeArc != null && frontLowerEdgeArc > 0)
        if (checkSeamMatch(
              pairName: 'Cross Patti Top vs Front Bottom',
              lengthAMm: pattiTopEdgeArc,
              lengthBMm: frontLowerEdgeArc,
              minEaseMm: -inchToMm(0.15),
              maxEaseMm: inchToMm(0.15),
            )
            case final warn?)
          warn,
      if (backStitchSide > 0 && frontStitchSide > 0)
        if (checkSeamMatch(
              pairName: 'Back vs Front Side Seam',
              lengthAMm: backStitchSide,
              lengthBMm: frontStitchSide - extraSideDartIntakeMm + pattiNetSideH,
              minEaseMm: -inchToMm(0.35),
              maxEaseMm: inchToMm(0.35),
            )
            case final warn?)
          warn,
    ],
    computedMetricsMm: {
      'effectiveUpperChest': metrics.effectiveUpperChestMm,
      'effectiveCenterChest': metrics.effectiveCenterChestMm,
      'effectiveWaist': metrics.effectiveWaistMm,
      'cupDelta': metrics.cupDeltaMm,
      'extraFrontLength': metrics.extraFrontLengthMm,
      'shoulderReduction': metrics.shoulderReductionMm,
      'effectiveHalfShoulder': metrics.effectiveHalfShoulderMm,
      'neckTopX': metrics.neckTopXMm,
      'armholeHeight': metrics.armholeHeightMm,
      'backArmholeArc': metrics.backArmholeArcMm,
      'frontArmholeArc': metrics.frontArmholeArcMm,
      'totalArmholeArc': metrics.totalArmholeArcMm,
      'sleeveCapArc': sleeveCapArcMm,
      'sleeveCapEase': sleeveCapArcMm - metrics.totalArmholeArcMm,
      'sleeveCapFitEase': isGatheredSleeveCrown(request.sleeveStyle)
          ? request.fitPreset.sleeveCapEaseMm
          : sleeveCapArcMm - metrics.totalArmholeArcMm,
      'sleeveGatherAllowance': isGatheredSleeveCrown(request.sleeveStyle)
          ? math.max(
              0.0,
              (sleeveCapArcMm - metrics.totalArmholeArcMm) -
                  request.fitPreset.sleeveCapEaseMm,
            )
          : 0.0,
      'apexOffsetX': metrics.apexOffsetXMm,
      if (pattiTopEdgeArc != null) 'pattiTopCurveLen': pattiTopEdgeArc,
      'frontLowerCurveLen': frontLowerEdgeArc,
      'backStitchSide': backStitchSide,
      'frontStitchSide': frontStitchSide,
      'pattiNetSideH': pattiNetSideH,
      'extraSideDartIntake': extraSideDartIntakeMm,
    },
    metadata: {
      'family': BlouseFamily.threeDart.name,
      'opening': request.opening.code,
      'hasPatti': request.hasPatti.toString(),
      'sleeveStyle': request.sleeveStyle.label,
      'frontNeck': request.frontNeckStyle.label,
      'backNeck': request.backNeckStyle.label,
      'cutGrain': c.cutGrain.name,
      'source': m.source.name,
    },
  );

  return doc;
}

({PatternPiece piece, double netLowerWaistLenMm, double netSideSeamLenMm})
_buildFrontPiece({
  required BlouseDraftRequest request,
  required BlouseDerivedMetrics metrics,
  required double topMargin,
  required double botMargin,
  required double sideSeam,
  required double placket,
  required double neckBroad,
  required double slope,
  required bool isFrontOpen,
  required Vec2 origin,
  double extraSideDartIntakeMm = 0.0,
}) {
  final m = request.measurements;
  final c = request.customization;

  final mainDartH = c.middleDartHeightMm ?? inchToMm(2.5);
  final mainDartHalfW =
      c.middleDartHalfWidthMm ??
      (metrics.effectiveCenterChestMm / 28.0 + metrics.extraDartIntakeMm * 0.25)
          .clamp(inchToMm(1.0), inchToMm(1.65));

  final pattiAvgNet = request.hasPatti
      ? computePattiNetSideHeightMm(customization: c)
      : 0.0;
  // Add exact 4th side-dart intake to totalH & target side height so sewing
  // the side dart closed brings Front+Patti side seam EXACTLY flush to Back!
  final totalH = (request.hasPatti
          ? math.max(
              m.lengthMm -
                  pattiAvgNet +
                  topMargin +
                  botMargin +
                  inchToMm(0.75) +
                  metrics.extraFrontLengthMm,
              m.frontDartPointMm + mainDartH + inchToMm(1.5),
            )
          : (m.lengthMm + topMargin + botMargin + metrics.extraFrontLengthMm)) +
      extraSideDartIntakeMm;

  final topStitchY = totalH - topMargin;
  final underarmY = math.max(inchToMm(4.5), totalH - metrics.armholeHeightMm);
  final neckBottomY = math.max(
    inchToMm(3.5),
    totalH - metrics.effectiveFrontNeckDepthMm,
  );
  final backSideVertical = math.max(
    inchToMm(2.0),
    m.lengthMm + topMargin - metrics.armholeHeightMm,
  );
  final targetFrontSideVertical = (request.hasPatti
          ? math.max(inchToMm(2.0), backSideVertical - pattiAvgNet)
          : backSideVertical) +
      extraSideDartIntakeMm;
  final hookSideRise =
      c.frontHookSideHeightMm ?? (request.hasPatti ? inchToMm(2.0) : 0.0);
  // Solve sideWaistRise so Front stitch side seam + Patti net side == Back side seam.
  final sideWaistRise = math.max(
    0.0,
    underarmY - botMargin - targetFrontSideVertical,
  );

  final neckMargin = topMargin > 0
      ? math.min(inchToMm(0.25), topMargin * 0.6)
      : 0.0;
  final armholeSeam = (sideSeam > 0 || topMargin > 0)
      ? math.min(inchToMm(0.375), topMargin > 0 ? topMargin : inchToMm(0.375))
      : 0.0;
  final neckTopX = metrics.neckTopXMm + placket;
  final halfShX = metrics.effectiveHalfShoulderMm + placket;
  final neckMaxX = math.max(neckTopX + neckMargin, halfShX - inchToMm(0.25));
  final chestStitchX =
      metrics.effectiveCenterChestMm / 4.0 + inchToMm(0.25) + placket;
  final waistStitchX =
      metrics.effectiveWaistMm / 4.0 + 2.0 * mainDartHalfW + placket;
  final chestCutX = chestStitchX + sideSeam;
  final waistCutX = waistStitchX + sideSeam;

  final apexX = metrics.apexOffsetXMm + placket;
  final apexY = safeClamp(
    topStitchY - m.frontDartPointMm,
    mainDartH + inchToMm(1.2),
    underarmY - inchToMm(0.5),
  );

  // Lower front edge sweeps gently from hook side -> apex dart base -> side seam.
  final lowerLeftCurve = CubicBezier(
    Vec2(0, hookSideRise),
    Vec2(apexX * 0.35, hookSideRise * 0.25),
    Vec2(apexX * 0.65, 0),
    Vec2(apexX, 0),
  );
  final lowerRightCurve = CubicBezier(
    Vec2(apexX, 0),
    Vec2(apexX + (waistCutX - apexX) * 0.45, 0),
    Vec2(waistCutX - (waistCutX - apexX) * 0.25, sideWaistRise * 0.5),
    Vec2(waistCutX, sideWaistRise),
  );

  final neckSegs = buildNeckCurveSegments(
    style: request.frontNeckStyle,
    centerX: 0,
    bottomY: neckBottomY,
    neckTopX: neckTopX,
    topY: totalH,
    broadWidthMm: neckBroad + placket,
    maxAllowedX: neckMaxX,
  );

  final frontArmhole = buildFrontArmholeBezier(
    halfShoulderX: halfShX + armholeSeam,
    shoulderTipY: totalH - slope,
    chestX: chestStitchX + armholeSeam,
    underarmY: underarmY + armholeSeam,
    bellyFactor: request.fitPreset.armholeFrontBellyFactor,
    scoopMm: inchToMm(request.fitPreset.frontArmholeScoopIn),
  );

  // STRICTLY CLOSED cut contour (fixes Gen 1 open center-front bug!).
  final cutChestJoinX = math.max(chestCutX, chestStitchX + armholeSeam);
  final cutContour = ContourPath(
    id: 'front_cut',
    isClosed: true,
    segments: [
      LineSegment(Vec2(0, hookSideRise), Vec2(0, neckBottomY)),
      ...neckSegs,
      LineSegment(
        Vec2(neckTopX, totalH),
        Vec2(halfShX + armholeSeam, totalH - slope),
      ),
      CubicSegment(frontArmhole),
      LineSegment(
        Vec2(chestStitchX + armholeSeam, underarmY + armholeSeam),
        Vec2(cutChestJoinX, underarmY + armholeSeam),
      ),
      LineSegment(
        Vec2(cutChestJoinX, underarmY + armholeSeam),
        Vec2(waistCutX, sideWaistRise),
      ),
      CubicSegment(lowerRightCurve.reversed()),
      CubicSegment(lowerLeftCurve.reversed()),
    ],
  );

  final neckStitchBottomY = math.max(
    hookSideRise + botMargin + inchToMm(0.75),
    neckBottomY - neckMargin,
  );
  final neckStitchTopX = math.min(
    halfShX - inchToMm(0.2),
    neckTopX + neckMargin,
  );
  final armholeStitch = buildFrontArmholeBezier(
    halfShoulderX: halfShX,
    shoulderTipY: topStitchY - slope,
    chestX: chestStitchX,
    underarmY: underarmY,
    bellyFactor: request.fitPreset.armholeFrontBellyFactor,
    scoopMm: inchToMm(request.fitPreset.frontArmholeScoopIn),
  );

  // Parallel lower STITCH curves tracking cut curve cleanly (+botMargin)
  final lowerLeftStitchCurve = CubicBezier(
    Vec2(placket, hookSideRise + botMargin),
    Vec2(
      placket + (apexX - placket) * 0.35,
      botMargin + hookSideRise * 0.25,
    ),
    Vec2(placket + (apexX - placket) * 0.65, botMargin),
    Vec2(apexX, botMargin),
  );
  final lowerRightStitchCurve = CubicBezier(
    Vec2(apexX, botMargin),
    Vec2(apexX + (waistStitchX - apexX) * 0.45, botMargin),
    Vec2(
      waistStitchX - (waistStitchX - apexX) * 0.25,
      botMargin + sideWaistRise * 0.5,
    ),
    Vec2(waistStitchX, sideWaistRise + botMargin),
  );

  final stitchContour = ContourPath(
    id: 'front_stitch',
    isClosed: true,
    segments: [
      LineSegment(
        Vec2(placket, hookSideRise + botMargin),
        Vec2(placket, neckStitchBottomY),
      ),
      ...buildNeckCurveSegments(
        style: request.frontNeckStyle,
        centerX: placket,
        bottomY: neckStitchBottomY,
        neckTopX: neckStitchTopX,
        topY: topStitchY,
        broadWidthMm: neckBroad + neckMargin,
        maxAllowedX: neckMaxX,
      ),
      LineSegment(
        Vec2(neckStitchTopX, topStitchY),
        Vec2(halfShX, topStitchY - slope),
      ),
      CubicSegment(armholeStitch),
      LineSegment(
        Vec2(chestStitchX, underarmY),
        Vec2(waistStitchX, sideWaistRise + botMargin),
      ),
      CubicSegment(lowerRightStitchCurve.reversed()),
      CubicSegment(lowerLeftStitchCurve.reversed()),
    ],
  );

  // Sample exact dart-leg Y coordinates directly on lowerLeftCurve/lowerRightCurve
  // so mainDart sits flush on the curved cut hem with zero overshoot!
  double evalCurveYAtX(CubicBezier curve, double targetX) {
    var lo = 0.0;
    var hi = 1.0;
    for (var i = 0; i < 18; i++) {
      final mid = (lo + hi) * 0.5;
      if (curve.pointAt(mid).x < targetX) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    return curve.pointAt((lo + hi) * 0.5).y;
  }

  final dartLegLeftX = math.max(placket, apexX - mainDartHalfW);
  final dartLegRightX = math.min(waistCutX, apexX + mainDartHalfW);
  final dartLegLeftY = evalCurveYAtX(lowerLeftCurve, dartLegLeftX);
  final dartLegRightY = evalCurveYAtX(lowerRightCurve, dartLegRightX);

  // 3 Darts stopped 0.75"–1.0" short of bust apex (prevents pointy cone tip!).
  final apex = Vec2(apexX, apexY);
  final mainDart = DartAnnotation(
    id: 'front_main_dart',
    apex: apex,
    legStart: Vec2(dartLegLeftX, dartLegLeftY),
    legEnd: Vec2(dartLegRightX, dartLegRightY),
    stitchStopPoint: Vec2(apexX, mainDartH),
    intakeMm: mainDartHalfW * 2.0,
    label: 'Main Dart',
  );

  final armDartAnchor = frontArmhole.pointAt(0.58);
  final armDartDir = (apex - armDartAnchor).normalized();
  final armDartTan = armDartDir.perpLeft;
  final armDartW = inchToMm(0.5) + metrics.extraDartIntakeMm * 0.4;
  final armDart = DartAnnotation(
    id: 'front_armhole_dart',
    apex: apex,
    legStart: armDartAnchor + armDartTan * (armDartW / 2),
    legEnd: armDartAnchor - armDartTan * (armDartW / 2),
    stitchStopPoint: apex - armDartDir * inchToMm(1.25),
    intakeMm: armDartW,
    label: 'Armhole Dart',
  );

  final hookDartY = apexY;
  final hookDartW = inchToMm(0.5) + metrics.extraDartIntakeMm * 0.3;
  final hookDart = DartAnnotation(
    id: 'front_hook_dart',
    apex: apex,
    legStart: Vec2(placket, hookDartY - hookDartW / 2),
    legEnd: Vec2(placket, hookDartY + hookDartW / 2),
    stitchStopPoint: Vec2(
      math.max(placket + inchToMm(1.5), apexX - inchToMm(1.25)),
      hookDartY,
    ),
    intakeMm: hookDartW,
    label: 'Hook Dart',
  );

  // Grainline rotates 45° when Cross Cut / Bias is selected!
  final grainCenter = Vec2(chestStitchX * 0.48, (underarmY + botMargin) * 0.52);
  final grainLen = inchToMm(4.0);
  final grainAngle = c.cutGrain == GrainType.crossBias45
      ? math.pi / 4.0
      : math.pi / 2.0;
  final grainDir = Vec2(math.cos(grainAngle), math.sin(grainAngle));

  final piece = PatternPiece(
    id: 'front',
    name: 'Front Part',
    cutContour: cutContour,
    stitchContour: stitchContour,
    cutQuantity: isFrontOpen ? 2 : 1,
    isCutOnFold: !isFrontOpen,
    isMirroredPair: isFrontOpen,
    grainType: c.cutGrain,
    foldEdges: [
      if (!isFrontOpen)
        FoldEdge(start: Vec2(0, hookSideRise), end: Vec2(0, neckBottomY)),
    ],
    darts: [mainDart, armDart, hookDart],
    drillHoles: [apex],
    notches: [
      NotchMark(
        position: frontArmhole.pointAt(0.48),
        inwardNormal: frontArmhole.rightNormalAt(0.48),
        style: NotchStyle.single,
        label: 'F',
      ),
      NotchMark(
        position: Vec2(chestStitchX, underarmY),
        inwardNormal: const Vec2(0, -1),
        style: NotchStyle.single,
      ),
    ],
    grainline: Grainline(
      start: grainCenter - grainDir * (grainLen / 2),
      end: grainCenter + grainDir * (grainLen / 2),
      grainType: c.cutGrain,
      label: c.cutGrain == GrainType.crossBias45 ? '45° BIAS' : 'GRAINLINE',
    ),
    anchors: {
      'apex': AnchorPoint(name: 'apex', position: apex),
      'neckTop': AnchorPoint(name: 'neckTop', position: Vec2(neckTopX, totalH)),
      'shoulderTip': AnchorPoint(
        name: 'shoulderTip',
        position: Vec2(halfShX, totalH - slope),
      ),
    },
    labelPosition: Vec2(chestStitchX * 0.52, apexY + inchToMm(1.6)),
  );

  // Exact NET lower STITCH curve length after removing main dart intake.
  final netLowerLen = math.max(
    0.0,
    lowerLeftStitchCurve.arcLength() +
        lowerRightStitchCurve.arcLength() -
        mainDartHalfW * 2.0,
  );

  final netSideSeamLen = Vec2(
    chestStitchX,
    underarmY,
  ).distanceTo(Vec2(waistStitchX, sideWaistRise + botMargin));
  return (
    piece: piece.translated(origin),
    netLowerWaistLenMm: netLowerLen,
    netSideSeamLenMm: netSideSeamLen,
  );
}
