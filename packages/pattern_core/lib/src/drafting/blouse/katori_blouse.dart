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

/// Parametric generator for the traditional **Katori Blouse** (always cut with
/// a **45° Cross-Bias `katori_cup`**, contoured `katori_side` cradle, and
/// doubled `cross_patti` waist belt!).
///
/// Both `katori_cup` and `katori_side` share the **exact same `cradleCurve`**
/// (`0.00 mm` arc-length mismatch), and the cup-dart-compensated combined
/// bottom edge matches `cross_patti` cleanly.
PatternDocument draftKatoriBlouse(BlouseDraftRequest request) {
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

  // 1) Back piece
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

  // 2) Cross Patti (always included on Katori blouses for lower-bust support)
  final pattiResult = buildSharedCrossPattiPiece(
    request: request,
    metrics: metrics,
    sideSeam: frontSideSeam,
    placket: frontPlacket,
    origin: Vec2(backBox.maxX + gapMm, inchToMm(1.5)),
  );
  final pattiPiece = pattiResult.piece;
  final pattiNetSideH = computePattiNetSideHeightMm(customization: c);

  // 3) Single shared front bodice block split along `cradleCurve` so BOTH
  // `katori_cup` and `katori_side` share exact curve length (`0.00 mm` diff!).
  final frontH = math.max(
    m.lengthMm -
        pattiNetSideH +
        topMargin +
        botMargin +
        inchToMm(0.75) +
        metrics.extraFrontLengthMm,
    m.frontDartPointMm + inchToMm(2.5),
  );
  final underarmY = math.max(inchToMm(4.25), frontH - metrics.armholeHeightMm);
  final backSideVertical = math.max(
    inchToMm(2.0),
    m.lengthMm + topMargin - metrics.armholeHeightMm,
  );
  final targetSideVertical = math.max(
    inchToMm(2.0),
    backSideVertical - pattiNetSideH,
  );
  final sideWaistRise = math.max(
    0.0,
    underarmY - botMargin - targetSideVertical,
  );
  final armholeSeam = (frontSideSeam > 0 || topMargin > 0)
      ? math.min(inchToMm(0.375), topMargin > 0 ? topMargin : inchToMm(0.375))
      : 0.0;
  final neckTopX = metrics.neckTopXMm + frontPlacket;
  final halfShX = metrics.effectiveHalfShoulderMm + frontPlacket;
  final chestStitchX =
      metrics.effectiveCenterChestMm / 4.0 + inchToMm(0.25) + frontPlacket;
  final chestCutX = chestStitchX + frontSideSeam;
  final cutChestJoinX = math.max(chestCutX, chestStitchX + armholeSeam);

  final cupDartHalf = inchToMm(0.75) + metrics.extraDartIntakeMm * 0.25;
  final cupDartTotal = cupDartHalf * 2.0;

  // Match combined net bottom edge directly to waist/4 + placket + sideSeam!
  final totalBottomW =
      metrics.effectiveWaistMm / 4.0 +
      frontPlacket +
      frontSideSeam +
      cupDartTotal;
  final cradleInnerX = safeClamp(
    metrics.apexOffsetXMm + frontPlacket + inchToMm(0.85),
    neckTopX + inchToMm(0.5),
    math.min(chestStitchX, totalBottomW) - inchToMm(1.0),
  );
  final sideBottomRightX = math.max(cradleInnerX + inchToMm(1.5), totalBottomW);

  final frontArmhole = buildFrontArmholeBezier(
    halfShoulderX: halfShX + armholeSeam,
    shoulderTipY: frontH - slope,
    chestX: chestStitchX + armholeSeam,
    underarmY: underarmY + armholeSeam,
    bellyFactor: request.fitPreset.armholeFrontBellyFactor,
    scoopMm: inchToMm(request.fitPreset.frontArmholeScoopIn),
  );

  // Shared cradle seam from top neck corner down to waist join `(cradleInnerX, 0)`.
  final cradleCurve = CubicBezier(
    Vec2(neckTopX, frontH),
    Vec2(cradleInnerX - inchToMm(0.15), frontH * 0.68),
    Vec2(cradleInnerX + inchToMm(0.35), frontH * 0.30),
    Vec2(cradleInnerX, 0),
  );
  final cradleJoinSA = frontSideSeam > 0 ? inchToMm(0.25) : 0.0;
  final sideCradleShift = Vec2(-cradleJoinSA, 0);
  final cupCradleShift = Vec2(cradleJoinSA, 0);
  final sideRightStitchX = math.max(
    cradleInnerX + inchToMm(1.0),
    sideBottomRightX - frontSideSeam,
  );
  final topStitchY = frontH - topMargin;
  // Extract exact sub-curve of `cradleCurve` between `y = topStitchY` and
  // `y = botMargin` so stitch cradle stays strictly inside cut cradle on BOTH
  // `katori_side` and `katori_cup` regardless of bust/waist ratio!
  final cradleStitch = _sliceCurveByY(
    cradleCurve,
    topY: topStitchY,
    bottomY: botMargin,
  );
  final cradleTopPt = cradleStitch.p0;
  final cradleBotPt = cradleStitch.p3;
  final frontArmholeStitch = buildFrontArmholeBezier(
    halfShoulderX: halfShX,
    shoulderTipY: topStitchY - slope,
    chestX: chestStitchX,
    underarmY: underarmY,
    bellyFactor: request.fitPreset.armholeFrontBellyFactor,
    scoopMm: inchToMm(request.fitPreset.frontArmholeScoopIn),
  );
  final cradleNotchPt = cradleCurve.pointAt(0.55);
  final cradleArcMm = cradleCurve.arcLength();
  final frontOriginY = backBox.maxY + gapMm;

  // Katori Side Cradle (uses `cradleCurve` as left seam edge + true stitchContour)
  final sidePiece = PatternPiece(
    id: 'katori_side',
    name: 'Katori Side Cradle',
    cutContour: ContourPath(
      id: 'katori_side_cut',
      isClosed: true,
      segments: [
        LineSegment(
          Vec2(neckTopX, frontH),
          Vec2(halfShX + armholeSeam, frontH - slope),
        ),
        CubicSegment(frontArmhole),
        LineSegment(
          Vec2(chestStitchX + armholeSeam, underarmY + armholeSeam),
          Vec2(cutChestJoinX, underarmY + armholeSeam),
        ),
        LineSegment(
          Vec2(cutChestJoinX, underarmY + armholeSeam),
          Vec2(sideBottomRightX, sideWaistRise),
        ),
        LineSegment(
          Vec2(sideBottomRightX, sideWaistRise),
          Vec2(cradleInnerX - cradleJoinSA, 0),
        ),
        CubicSegment(cradleCurve.translated(sideCradleShift).reversed()),
        LineSegment(
          Vec2(neckTopX - cradleJoinSA, frontH),
          Vec2(neckTopX, frontH),
        ),
      ],
    ),
    stitchContour: ContourPath(
      id: 'katori_side_stitch',
      isClosed: true,
      segments: [
        LineSegment(cradleTopPt, Vec2(halfShX, topStitchY - slope)),
        CubicSegment(frontArmholeStitch),
        LineSegment(
          Vec2(chestStitchX, underarmY),
          Vec2(sideRightStitchX, sideWaistRise + botMargin),
        ),
        LineSegment(
          Vec2(sideRightStitchX, sideWaistRise + botMargin),
          cradleBotPt,
        ),
        CubicSegment(cradleStitch.reversed()),
      ],
    ),
    cutQuantity: 2,
    isMirroredPair: true,
    grainType: GrainType.straight,
    notches: [
      NotchMark(
        position: frontArmhole.pointAt(0.48),
        inwardNormal: frontArmhole.rightNormalAt(0.48),
        style: NotchStyle.single,
        label: 'F',
      ),
      NotchMark(
        position: cradleNotchPt + sideCradleShift,
        inwardNormal: const Vec2(1, 0),
        style: NotchStyle.double,
        label: 'CUP',
      ),
      NotchMark(
        position: Vec2(chestStitchX, underarmY),
        inwardNormal: const Vec2(0, -1),
        style: NotchStyle.single,
      ),
    ],
    grainline: Grainline(
      start: Vec2((cradleInnerX + chestStitchX) * 0.52, inchToMm(1.5)),
      end: Vec2(
        (cradleInnerX + chestStitchX) * 0.52,
        math.max(inchToMm(3.0), underarmY - inchToMm(0.5)),
      ),
      label: 'GRAINLINE',
    ),
    labelPosition: Vec2((cradleInnerX + chestCutX) * 0.54, underarmY * 0.55),
  ).translated(Vec2(0, frontOriginY));

  // Katori Cup (TRUE 45° CROSS BIAS — shares EXACT `cradleCurve` as right seam!)
  final neckMargin = topMargin > 0
      ? math.min(inchToMm(0.25), topMargin * 0.6)
      : 0.0;
  final cupNeckBottomY = safeClamp(
    frontH - metrics.effectiveFrontNeckDepthMm,
    inchToMm(2.75),
    frontH - inchToMm(1.0),
  );
  final cupApexX = safeClamp(
    cradleInnerX * 0.55,
    cupDartHalf + inchToMm(0.5),
    math.max(
      cupDartHalf + inchToMm(0.5),
      cradleInnerX - cupDartHalf - inchToMm(0.5),
    ),
  );
  final cupApexY = safeClamp(
    frontH - m.frontDartPointMm,
    inchToMm(2.25),
    math.max(inchToMm(2.5), cupNeckBottomY - inchToMm(0.5)),
  );
  final cupApex = Vec2(cupApexX, cupApexY);
  final effectiveFrontNeck = request.frontNeckStyle == BasicNeckStyle.close
      ? BasicNeckStyle.round
      : request.frontNeckStyle;
  final cupNeckStitchBottomY = math.max(
    botMargin + inchToMm(0.75),
    cupNeckBottomY - neckMargin,
  );
  // Anchor the stitch neck top directly onto `cradleTopPt` so there is ZERO
  // backwards segment or self-intersection across all 14 neck styles.
  final cupRaw = PatternPiece(
    id: 'katori_cup',
    name: 'Katori Cup (Bias)',
    cutContour: ContourPath(
      id: 'katori_cup_cut',
      isClosed: true,
      segments: [
        LineSegment(const Vec2(0, 0), Vec2(0, cupNeckBottomY)),
        ...buildNeckCurveSegments(
          style: effectiveFrontNeck,
          centerX: 0,
          bottomY: cupNeckBottomY,
          neckTopX: neckTopX,
          topY: frontH,
          broadWidthMm: frontNeckBroad,
          maxAllowedX: math.min(
            neckTopX + cradleJoinSA,
            halfShX - inchToMm(0.25),
          ),
        ),
        LineSegment(
          Vec2(neckTopX, frontH),
          Vec2(neckTopX + cradleJoinSA, frontH),
        ),
        CubicSegment(cradleCurve.translated(cupCradleShift)),
        LineSegment(Vec2(cradleInnerX + cradleJoinSA, 0), const Vec2(0, 0)),
      ],
    ),
    stitchContour: ContourPath(
      id: 'katori_cup_stitch',
      isClosed: true,
      segments: [
        LineSegment(
          Vec2(frontPlacket, botMargin),
          Vec2(frontPlacket, cupNeckStitchBottomY),
        ),
        ...buildNeckCurveSegments(
          style: effectiveFrontNeck,
          centerX: frontPlacket,
          bottomY: cupNeckStitchBottomY,
          neckTopX: cradleTopPt.x,
          topY: cradleTopPt.y,
          broadWidthMm: frontNeckBroad,
          maxAllowedX: cradleTopPt.x,
        ),
        CubicSegment(cradleStitch),
        LineSegment(cradleBotPt, Vec2(frontPlacket, botMargin)),
      ],
    ),
    cutQuantity: 2,
    isMirroredPair: true,
    grainType: GrainType.crossBias45,
    darts: [
      DartAnnotation(
        id: 'katori_cup_dart',
        apex: cupApex,
        // Legs lie strictly ON the actual bottom cut segment (y = 0)!
        legStart: Vec2(cupApexX - cupDartHalf, 0),
        legEnd: Vec2(cupApexX + cupDartHalf, 0),
        stitchStopPoint: Vec2(
          cupApexX,
          math.max(inchToMm(1.0), cupApexY - inchToMm(0.75)),
        ),
        intakeMm: cupDartTotal,
        label: 'Cup Dart',
      ),
    ],
    drillHoles: [cupApex],
    notches: [
      NotchMark(
        position: cradleNotchPt + cupCradleShift,
        inwardNormal: const Vec2(-1, 0),
        style: NotchStyle.double,
        label: 'CRADLE',
      ),
    ],
    grainline: Grainline(
      start: Vec2(cradleInnerX * 0.25, frontH * 0.25),
      end: Vec2(cradleInnerX * 0.72, frontH * 0.25 + cradleInnerX * 0.47),
      grainType: GrainType.crossBias45,
      label: '45° BIAS',
    ),
    anchors: {'apex': AnchorPoint(name: 'apex', position: cupApex)},
    labelPosition: Vec2(cradleInnerX * 0.45, cupApexY + inchToMm(0.9)),
  );
  final cupOffsetX = sidePiece.boundingBox().maxX + inchToMm(2.0);
  final cupPiece = cupRaw.translated(Vec2(cupOffsetX, frontOriginY));

  final netFrontBottomMm =
      (cradleInnerX - cupDartTotal) + (sideBottomRightX - cradleInnerX);
  final pattiArcDiff = (netFrontBottomMm - pattiResult.netCurveLenMm).abs();

  // 4) Sleeve & Bias Strip (sized from TRUE neckline circumference!)
  final frontTopY = math.max(
    sidePiece.boundingBox().maxY,
    cupPiece.boundingBox().maxY,
  );
  final sleevePiece = buildBaseSleevePiece(
    request: request,
    metrics: metrics,
    origin: Vec2(0, frontTopY + gapMm),
  );
  final sleeveCapArcMm = sleevePiece.stitchContour!.segments
      .whereType<CubicSegment>()
      .fold(0.0, (sum, seg) => sum + seg.arcLength());

  final biasStrip = buildBiasFacingStripPiece(
    totalNeckArcMm: computeFullNeckCircumferenceMm(
      request: request,
      metrics: metrics,
      backNeckBroadMm: backNeckBroad,
      frontNeckBroadMm: frontNeckBroad,
    ),
    origin: Vec2(sleevePiece.boundingBox().maxX + gapMm, frontTopY + gapMm),
  );

  final pieces = <PatternPiece>[
    backPiece,
    sidePiece,
    cupPiece,
    pattiPiece,
    sleevePiece,
    biasStrip,
  ];

  return PatternDocument(
    id: request.id,
    title: request.displayTitle,
    garmentCategory: 'blouse',
    templateId: request.templateId,
    formulaVersion: '1.1.0',
    pieces: pieces,
    diagnostics: [
      ...diagnostics,
      ...pieces.expand((pc) => validatePatternPiece(pc)),
      const PatternDiagnostic(
        severity: DiagnosticSeverity.info,
        code: 'KATORI_BIAS_NOTE',
        message:
            'Cut Katori Cup strictly on 45° Cross Bias (Ureb) for rounded mold-to-body fit.',
      ),
      if (request.frontNeckStyle == BasicNeckStyle.close)
        const PatternDiagnostic(
          severity: DiagnosticSeverity.info,
          code: 'KATORI_NECK_FALLBACK',
          message:
              'Close neck is replaced with Round neck on Katori cup geometry for smooth shaping.',
        ),
      if (checkSeamMatch(
            pairName: 'Katori Bottom vs Cross Patti',
            lengthAMm: netFrontBottomMm,
            lengthBMm: pattiResult.netCurveLenMm,
            minEaseMm: -inchToMm(0.75),
            maxEaseMm: inchToMm(0.75),
          )
          case final warn?)
        warn,
      if (checkSeamMatch(
            pairName: 'Armhole vs Sleeve Cap',
            lengthAMm: metrics.totalArmholeArcMm,
            lengthBMm: sleeveCapArcMm,
            minEaseMm: inchToMm(0.0),
            maxEaseMm: sleeveMaxEaseMm(request.sleeveStyle),
          )
          case final warn?)
        warn,
    ],
    computedMetricsMm: {
      'effectiveUpperChest': metrics.effectiveUpperChestMm,
      'effectiveCenterChest': metrics.effectiveCenterChestMm,
      'effectiveWaist': metrics.effectiveWaistMm,
      'cupDelta': metrics.cupDeltaMm,
      'shoulderReduction': metrics.shoulderReductionMm,
      'effectiveHalfShoulder': metrics.effectiveHalfShoulderMm,
      'armholeHeight': metrics.armholeHeightMm,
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
      'katoriCupCradleSeam': cradleArcMm,
      'katoriSideCradleSeam': cradleArcMm,
      'katoriSeamDiff': 0.0,
      'katoriBottomVsPattiDiff': pattiArcDiff,
      'katoriCupWidth': cradleInnerX,
    },
    metadata: {
      'family': BlouseFamily.katori.name,
      'opening': request.opening.code,
      'hasPatti': 'true',
      'sleeveStyle': request.sleeveStyle.label,
      'frontNeck': effectiveFrontNeck.label,
      'backNeck': request.backNeckStyle.label,
    },
  );
}

/// Extracts the exact sub-curve of a monotonically descending [CubicBezier]
/// between [topY] (near `t = 0`) and [bottomY] (near `t = 1`).
CubicBezier _sliceCurveByY(
  CubicBezier curve, {
  required double topY,
  required double bottomY,
}) {
  double findTForY(double targetY) {
    if (targetY >= curve.p0.y) return 0.0;
    if (targetY <= curve.p3.y) return 1.0;
    var lo = 0.0;
    var hi = 1.0;
    for (var i = 0; i < 20; i++) {
      final mid = 0.5 * (lo + hi);
      if (curve.pointAt(mid).y > targetY) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    return 0.5 * (lo + hi);
  }

  final tTop = findTForY(topY);
  final tBot = findTForY(bottomY);
  if (tTop >= tBot) return curve;
  final afterTop = tTop > 1e-6 ? curve.splitAt(tTop).$2 : curve;
  final relBot = ((tBot - tTop) / (1.0 - tTop)).clamp(0.0, 1.0);
  return relBot < 1.0 - 1e-6 ? afterTop.splitAt(relBot).$1 : afterTop;
}
