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
import '../sleeves/sleeve_base.dart';
import 'blouse_helpers.dart';
import 'blouse_inputs.dart';

/// Parametric generator for the classic Indian **3-Dart Basic Blouse**
/// (`FO`/`BO` × `WP`/`WOP`), matching the `Size 40` reference layout while
/// fixing all Gen 1 defects (closed contours, ASTM layers, notches, grainlines,
/// cup-delta compensation, and seam-length checks).
PatternDocument draftThreeDartBlouse(BlouseDraftRequest request) {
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

  // 1) BACK PART (placed at bottom-left, X=0, Y=0)
  final backPiece = _buildBackPiece(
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

  // 2) CROSS PATTI (optional, rotated 90° neatly beside Back just like ref!)
  PatternPiece? pattiPiece;
  double? pattiTopEdgeArc;
  double? frontLowerEdgeArc;
  if (request.hasPatti) {
    final pattiResult = _buildCrossPattiPiece(
      request: request,
      metrics: metrics,
      sideSeam: frontSideSeam,
      placket: frontPlacket,
      origin: Vec2(backBox.maxX + gapMm, inchToMm(1.5)),
    );
    pattiPiece = pattiResult.piece;
    pattiTopEdgeArc = pattiResult.netCurveLenMm;
  }

  // 3) FRONT PART (placed cleanly above Back)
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
  );
  final frontPiece = frontResult.piece;
  frontLowerEdgeArc = frontResult.netLowerWaistLenMm;
  final frontBox = frontPiece.boundingBox();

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
            maxEaseMm: inchToMm(1.75),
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
      'apexOffsetX': metrics.apexOffsetXMm,
      if (pattiTopEdgeArc != null) 'pattiTopCurveLen': pattiTopEdgeArc,
      'frontLowerCurveLen': frontLowerEdgeArc,
    },
    metadata: {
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

PatternPiece _buildBackPiece({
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
  );

  final armholeCut = buildBackArmholeBezier(
    halfShoulderX: halfShX,
    shoulderTipY: totalH - slope,
    chestX: chestStitchX,
    underarmY: underarmY,
    bellyFactor: request.fitPreset.armholeBackBellyFactor,
  );

  final cutContour = ContourPath(
    id: 'back_cut',
    isClosed: true,
    segments: [
      LineSegment(const Vec2(0, 0), Vec2(centerX, neckBottomY)),
      ...neckSegs,
      LineSegment(Vec2(neckTopX, totalH), Vec2(halfShX, totalH - slope)),
      CubicSegment(armholeCut),
      LineSegment(Vec2(chestStitchX, underarmY), Vec2(chestCutX, underarmY)),
      LineSegment(Vec2(chestCutX, underarmY), Vec2(waistCutX, botStitchY)),
      LineSegment(Vec2(waistCutX, botStitchY), Vec2(hemFlareX, 0)),
      LineSegment(Vec2(hemFlareX, 0), const Vec2(0, 0)),
    ],
  );

  final neckStitchSegs = buildNeckCurveSegments(
    style: request.backNeckStyle,
    centerX: placket,
    bottomY: neckBottomY,
    neckTopX: neckTopX,
    topY: topStitchY,
    broadWidthMm: neckBroad,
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
      LineSegment(Vec2(placket, botStitchY), Vec2(placket, neckBottomY)),
      ...neckStitchSegs,
      LineSegment(
        Vec2(neckTopX, topStitchY),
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

({PatternPiece piece, double netLowerWaistLenMm}) _buildFrontPiece({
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
}) {
  final m = request.measurements;
  final c = request.customization;

  final mainDartH = c.middleDartHeightMm ?? inchToMm(2.5);
  final mainDartHalfW =
      c.middleDartHalfWidthMm ??
      (metrics.effectiveCenterChestMm / 28.0 + metrics.extraDartIntakeMm * 0.25)
          .clamp(inchToMm(1.0), inchToMm(1.65));

  final pattiAvgNet = request.hasPatti ? inchToMm(2.75) : 0.0;
  final totalH = request.hasPatti
      ? math.max(
          m.lengthMm -
              pattiAvgNet +
              inchToMm(1.75) +
              metrics.extraFrontLengthMm,
          m.frontDartPointMm + mainDartH + inchToMm(1.5),
        )
      : (m.lengthMm + inchToMm(1.5) + metrics.extraFrontLengthMm);

  final topStitchY = totalH - topMargin;
  final underarmY = math.max(inchToMm(4.5), totalH - metrics.armholeHeightMm);
  final neckBottomY = math.max(
    inchToMm(3.5),
    totalH - metrics.effectiveFrontNeckDepthMm,
  );
  final hookSideRise =
      c.frontHookSideHeightMm ?? (request.hasPatti ? inchToMm(2.0) : 0.0);
  final sideWaistRise = request.hasPatti ? inchToMm(1.25) : 0.0;

  final neckTopX = metrics.neckTopXMm + placket;
  final halfShX = metrics.effectiveHalfShoulderMm + placket;
  final chestStitchX =
      metrics.effectiveCenterChestMm / 4.0 + inchToMm(0.25) + placket;
  final waistStitchX =
      metrics.effectiveWaistMm / 4.0 + 2.0 * mainDartHalfW + placket;
  final chestCutX = chestStitchX + sideSeam;
  final waistCutX = waistStitchX + sideSeam;

  final apexX = metrics.apexOffsetXMm + placket;
  final apexY = (topStitchY - m.frontDartPointMm).clamp(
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
  );

  final frontArmhole = buildFrontArmholeBezier(
    halfShoulderX: halfShX,
    shoulderTipY: totalH - slope,
    chestX: chestStitchX,
    underarmY: underarmY,
    bellyFactor: request.fitPreset.armholeFrontBellyFactor,
    scoopMm: inchToMm(request.fitPreset.frontArmholeScoopIn),
  );

  // STRICTLY CLOSED cut contour (fixes Gen 1 open center-front bug!).
  final cutContour = ContourPath(
    id: 'front_cut',
    isClosed: true,
    segments: [
      LineSegment(Vec2(0, hookSideRise), Vec2(0, neckBottomY)),
      ...neckSegs,
      LineSegment(Vec2(neckTopX, totalH), Vec2(halfShX, totalH - slope)),
      CubicSegment(frontArmhole),
      LineSegment(Vec2(chestStitchX, underarmY), Vec2(chestCutX, underarmY)),
      LineSegment(Vec2(chestCutX, underarmY), Vec2(waistCutX, sideWaistRise)),
      CubicSegment(lowerRightCurve.reversed()),
      CubicSegment(lowerLeftCurve.reversed()),
    ],
  );

  final armholeStitch = buildFrontArmholeBezier(
    halfShoulderX: halfShX,
    shoulderTipY: topStitchY - slope,
    chestX: chestStitchX,
    underarmY: underarmY,
    bellyFactor: request.fitPreset.armholeFrontBellyFactor,
    scoopMm: inchToMm(request.fitPreset.frontArmholeScoopIn),
  );

  final stitchContour = ContourPath(
    id: 'front_stitch',
    isClosed: true,
    segments: [
      LineSegment(
        Vec2(placket, hookSideRise + botMargin),
        Vec2(placket, neckBottomY),
      ),
      ...buildNeckCurveSegments(
        style: request.frontNeckStyle,
        centerX: placket,
        bottomY: neckBottomY,
        neckTopX: neckTopX,
        topY: topStitchY,
        broadWidthMm: neckBroad,
      ),
      LineSegment(
        Vec2(neckTopX, topStitchY),
        Vec2(halfShX, topStitchY - slope),
      ),
      CubicSegment(armholeStitch),
      LineSegment(
        Vec2(chestStitchX, underarmY),
        Vec2(waistStitchX, sideWaistRise + botMargin),
      ),
      LineSegment(
        Vec2(waistStitchX, sideWaistRise + botMargin),
        Vec2(apexX, botMargin),
      ),
      LineSegment(
        Vec2(apexX, botMargin),
        Vec2(placket, hookSideRise + botMargin),
      ),
    ],
  );

  // 3 Darts stopped 0.75"–1.0" short of bust apex (prevents pointy cone tip!).
  final apex = Vec2(apexX, apexY);
  final mainDart = DartAnnotation(
    id: 'front_main_dart',
    apex: apex,
    legStart: Vec2(apexX - mainDartHalfW, 0),
    legEnd: Vec2(apexX + mainDartHalfW, 0),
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

  // Net lower waist curve length after removing main dart intake.
  final netLowerLen = math.max(
    0.0,
    lowerLeftCurve.arcLength() +
        lowerRightCurve.arcLength() -
        mainDartHalfW * 2.0,
  );

  return (piece: piece.translated(origin), netLowerWaistLenMm: netLowerLen);
}

({PatternPiece piece, double netCurveLenMm}) _buildCrossPattiPiece({
  required BlouseDraftRequest request,
  required BlouseDerivedMetrics metrics,
  required double sideSeam,
  required double placket,
  required Vec2 origin,
}) {
  final c = request.customization;
  final pattiLen =
      metrics.effectiveWaistMm / 4.0 + sideSeam + placket + inchToMm(0.5);
  final hookSideH = c.pattiHookSideHeightMm ?? inchToMm(4.0);
  final stitchDip = (c.pattiStitchSideHeightMm ?? inchToMm(1.5)).clamp(
    inchToMm(0.25),
    hookSideH - inchToMm(1.75),
  );
  final endH = math.max(inchToMm(2.0), hookSideH - stitchDip * 0.25);

  // Build horizontally first (top curved edge), then rotate 90° for nesting!
  final topCurve = CubicBezier(
    Vec2(0, hookSideH),
    Vec2(pattiLen * 0.35, hookSideH - stitchDip * 0.72),
    Vec2(pattiLen * 0.70, hookSideH - stitchDip * 0.48),
    Vec2(pattiLen, endH),
  );

  final raw = PatternPiece(
    id: 'cross_patti',
    name: 'Cross Patti',
    cutContour: ContourPath(
      id: 'patti_cut',
      isClosed: true,
      segments: [
        LineSegment(const Vec2(0, 0), Vec2(pattiLen, 0)),
        LineSegment(Vec2(pattiLen, 0), Vec2(pattiLen, endH)),
        CubicSegment(topCurve.reversed()),
        LineSegment(Vec2(0, hookSideH), const Vec2(0, 0)),
      ],
    ),
    cutQuantity: 2,
    isMirroredPair: true,
    grainType: GrainType.straight,
    grainline: Grainline(
      start: Vec2(pattiLen * 0.25, endH * 0.42),
      end: Vec2(pattiLen * 0.75, endH * 0.42),
      label: 'GRAINLINE',
    ),
    labelPosition: Vec2(pattiLen * 0.5, endH * 0.52),
  );

  // Rotate 90° CCW so bottom-left stays positive beside the Back piece.
  final rotated = raw.rotated(math.pi / 2.0);
  final box = rotated.boundingBox();
  final placed = rotated.translated(origin - Vec2(box.minX, box.minY));
  return (piece: placed, netCurveLenMm: topCurve.arcLength());
}
