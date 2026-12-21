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

/// Parametric generator for the **Princess Cut Blouse** (`FO/BO` × `WP/WOP`).
///
/// Splits the Front bodice cleanly into two separate closed pieces:
/// - `princess_center`: Center Front panel with neck, center edge & princess curve
/// - `princess_side`: Side Front panel with matching curved seam, bust shaping & armhole
///
/// Enforces exact matching princess seam arc length (`|center - side| < 1.5 mm`)
/// and double apex alignment notches for effortless stitching!
PatternDocument draftPrincessBlouse(
  BlouseDraftRequest request, {
  String pattiId = 'cross_patti',
  String pattiName = 'Cross Patti',
  double? overrideHookSideHeightMm,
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

  // 2) Optional Cross Patti / Yoke Belt
  PatternPiece? pattiPiece;
  double pattiAvgNet = 0.0;
  if (request.hasPatti) {
    final pattiResult = buildSharedCrossPattiPiece(
      request: request,
      metrics: metrics,
      sideSeam: frontSideSeam,
      placket: frontPlacket,
      origin: Vec2(backBox.maxX + gapMm, inchToMm(1.5)),
      id: pattiId,
      name: pattiName,
      overrideHookSideHeightMm: overrideHookSideHeightMm,
    );
    pattiPiece = pattiResult.piece;
    pattiAvgNet = computePattiNetSideHeightMm(
      customization: c,
      overrideHookSideHeightMm: overrideHookSideHeightMm,
    );
  }

  // 3) Split Front -> Center Panel + Side Panel
  final frontTotalH = request.hasPatti
      ? math.max(
          m.lengthMm -
              pattiAvgNet +
              inchToMm(1.75) +
              metrics.extraFrontLengthMm,
          m.frontDartPointMm + inchToMm(3.75),
        )
      : (m.lengthMm + inchToMm(1.5) + metrics.extraFrontLengthMm);
  final topStitchY = frontTotalH - topMargin;
  final underarmY = math.max(
    inchToMm(4.5),
    frontTotalH - metrics.armholeHeightMm,
  );
  final neckBottomY = math.max(
    inchToMm(3.5),
    frontTotalH - metrics.effectiveFrontNeckDepthMm,
  );

  final neckTopX = metrics.neckTopXMm + frontPlacket;
  final halfShX = metrics.effectiveHalfShoulderMm + frontPlacket;
  final neckMargin = topMargin > 0
      ? math.min(inchToMm(0.25), topMargin * 0.6)
      : 0.0;
  final armholeSeam = (frontSideSeam > 0 || topMargin > 0)
      ? math.min(inchToMm(0.375), topMargin > 0 ? topMargin : inchToMm(0.375))
      : 0.0;
  final neckMaxX = math.max(neckTopX + neckMargin, halfShX - inchToMm(0.25));
  final chestStitchX =
      metrics.effectiveCenterChestMm / 4.0 + inchToMm(0.25) + frontPlacket;
  final apexX = metrics.apexOffsetXMm + frontPlacket;
  final apexY = safeClamp(
    topStitchY - m.frontDartPointMm,
    inchToMm(3.25),
    underarmY - inchToMm(0.4),
  );
  final dartGapHalf = safeClamp(
    inchToMm(0.95) + metrics.extraDartIntakeMm * 0.35,
    inchToMm(0.85),
    inchToMm(1.65),
  );
  // True waist math: center (apexX - placket) + side (waistTotal - (apexX + dartGapHalf))
  // == waist/4 EXACTLY (eliminates the previous +2.60" phantom waist bloat!).
  final waistTotalStitchW =
      metrics.effectiveWaistMm / 4.0 + dartGapHalf + frontPlacket;
  final chestCutX = chestStitchX + frontSideSeam;
  final waistCutX = waistTotalStitchW + frontSideSeam;

  final backSideVertical = math.max(
    inchToMm(2.0),
    m.lengthMm + topMargin - metrics.armholeHeightMm,
  );
  final targetSideVertical = request.hasPatti
      ? math.max(inchToMm(2.0), backSideVertical - pattiAvgNet)
      : backSideVertical;
  final sideWaistRise = math.max(
    0.0,
    underarmY - botMargin - targetSideVertical,
  );

  final frontArmhole = buildFrontArmholeBezier(
    halfShoulderX: halfShX + armholeSeam,
    shoulderTipY: frontTotalH - slope,
    chestX: chestStitchX + armholeSeam,
    underarmY: underarmY + armholeSeam,
    bellyFactor: request.fitPreset.armholeFrontBellyFactor,
    scoopMm: inchToMm(request.fitPreset.frontArmholeScoopIn),
  );
  final frontArmholeStitch = buildFrontArmholeBezier(
    halfShoulderX: halfShX,
    shoulderTipY: topStitchY - slope,
    chestX: chestStitchX,
    underarmY: underarmY,
    bellyFactor: request.fitPreset.armholeFrontBellyFactor,
    scoopMm: inchToMm(request.fitPreset.frontArmholeScoopIn),
  );

  final splitT = 0.50;
  final (armUpper, armLower) = frontArmhole.splitAt(splitT);
  final (armUpperStitch, armLowerStitch) = frontArmholeStitch.splitAt(splitT);
  final armSplitPt = armUpper.p3;
  final armSplitStitchPt = armUpperStitch.p3;

  // Shared princess seam curve from apex -> armhole midpoint (identical length!).
  final upperSeamCurve = CubicBezier(
    Vec2(apexX, apexY),
    Vec2(
      apexX + (armSplitPt.x - apexX) * 0.25,
      apexY + (armSplitPt.y - apexY) * 0.55,
    ),
    Vec2(armSplitPt.x - inchToMm(0.55), armSplitPt.y - inchToMm(0.45)),
    armSplitPt,
  );
  final upperSeamStitch = CubicBezier(
    Vec2(apexX, apexY),
    Vec2(
      apexX + (armSplitStitchPt.x - apexX) * 0.25,
      apexY + (armSplitStitchPt.y - apexY) * 0.55,
    ),
    Vec2(
      armSplitStitchPt.x - inchToMm(0.55),
      armSplitStitchPt.y - inchToMm(0.45),
    ),
    armSplitStitchPt,
  );
  final lowerCenterCurve = CubicBezier(
    Vec2(apexX, 0),
    Vec2(apexX, apexY * 0.38),
    Vec2(apexX, apexY * 0.72),
    Vec2(apexX, apexY),
  );
  final targetLowerLen = lowerCenterCurve.arcLength();
  // Guard lowerSideBaseX so narrow waists can never invert the side panel.
  final lowerSideBaseX = safeClamp(
    apexX + dartGapHalf,
    apexX + inchToMm(0.25),
    math.max(apexX + inchToMm(0.5), waistTotalStitchW - inchToMm(0.75)),
  );
  // Lift lowerSideBaseY subtly so the diagonal lower princess seam has the
  // EXACT same arc length as the vertical center seam (< 0.1 mm mismatch!).
  var yLo = 0.0;
  var yHi = math.min(inchToMm(1.0), apexY * 0.4);
  for (var iter = 0; iter < 20; iter++) {
    final yMid = 0.5 * (yLo + yHi);
    final candidate = CubicBezier(
      Vec2(lowerSideBaseX, yMid),
      Vec2(lowerSideBaseX - dartGapHalf * 0.2, yMid + (apexY - yMid) * 0.38),
      Vec2(apexX + dartGapHalf * 0.12, yMid + (apexY - yMid) * 0.72),
      Vec2(apexX, apexY),
    );
    if (candidate.arcLength() > targetLowerLen) {
      yLo = yMid;
    } else {
      yHi = yMid;
    }
  }
  final lowerSideBaseY = 0.5 * (yLo + yHi);
  final lowerSideCurve = CubicBezier(
    Vec2(lowerSideBaseX, lowerSideBaseY),
    Vec2(
      lowerSideBaseX - dartGapHalf * 0.2,
      lowerSideBaseY + (apexY - lowerSideBaseY) * 0.38,
    ),
    Vec2(
      apexX + dartGapHalf * 0.12,
      lowerSideBaseY + (apexY - lowerSideBaseY) * 0.72,
    ),
    Vec2(apexX, apexY),
  );

  // Add internal princess join seam allowance outward on each cut contour so
  // sewing at 3/8" never shrinks chest/waist circumference.
  final joinSA = frontSideSeam > 0 ? inchToMm(0.25) : 0.0;
  final centerJoinShift = Vec2(joinSA, 0);
  final sideJoinShift = Vec2(-joinSA, 0);

  final centerSeamArc =
      lowerCenterCurve.arcLength() + upperSeamCurve.arcLength();
  final sideSeamArc = lowerSideCurve.arcLength() + upperSeamCurve.arcLength();

  final neckStitchBottomY = math.max(
    botMargin + inchToMm(0.75),
    neckBottomY - neckMargin,
  );
  final neckStitchTopX = math.min(
    halfShX - inchToMm(0.2),
    neckTopX + neckMargin,
  );

  final frontOriginY = backBox.maxY + gapMm;
  final centerPieceRaw = PatternPiece(
    id: 'princess_center',
    name: 'Princess Center',
    cutContour: ContourPath(
      id: 'princess_center_cut',
      isClosed: true,
      segments: [
        LineSegment(const Vec2(0, 0), Vec2(0, neckBottomY)),
        ...buildNeckCurveSegments(
          style: request.frontNeckStyle,
          centerX: 0,
          bottomY: neckBottomY,
          neckTopX: neckTopX,
          topY: frontTotalH,
          broadWidthMm: frontNeckBroad + frontPlacket,
          maxAllowedX: neckMaxX,
        ),
        LineSegment(
          Vec2(neckTopX, frontTotalH),
          Vec2(halfShX + armholeSeam, frontTotalH - slope),
        ),
        CubicSegment(armUpper),
        LineSegment(armSplitPt, armSplitPt + centerJoinShift),
        CubicSegment(upperSeamCurve.translated(centerJoinShift).reversed()),
        CubicSegment(lowerCenterCurve.translated(centerJoinShift).reversed()),
        LineSegment(Vec2(apexX + joinSA, 0), const Vec2(0, 0)),
      ],
    ),
    stitchContour: ContourPath(
      id: 'princess_center_stitch',
      isClosed: true,
      segments: [
        LineSegment(
          Vec2(frontPlacket, botMargin),
          Vec2(frontPlacket, neckStitchBottomY),
        ),
        ...buildNeckCurveSegments(
          style: request.frontNeckStyle,
          centerX: frontPlacket,
          bottomY: neckStitchBottomY,
          neckTopX: neckStitchTopX,
          topY: topStitchY,
          broadWidthMm: frontNeckBroad + neckMargin,
          maxAllowedX: neckMaxX,
        ),
        LineSegment(
          Vec2(neckStitchTopX, topStitchY),
          Vec2(halfShX, topStitchY - slope),
        ),
        CubicSegment(armUpperStitch),
        CubicSegment(upperSeamStitch.reversed()),
        CubicSegment(
          CubicBezier(
            Vec2(apexX, botMargin),
            Vec2(apexX, botMargin + (apexY - botMargin) * 0.38),
            Vec2(apexX, botMargin + (apexY - botMargin) * 0.72),
            Vec2(apexX, apexY),
          ).reversed(),
        ),
        LineSegment(Vec2(apexX, botMargin), Vec2(frontPlacket, botMargin)),
      ],
    ),
    cutQuantity: isFrontOpen ? 2 : 1,
    isCutOnFold: !isFrontOpen,
    isMirroredPair: isFrontOpen,
    grainType: c.cutGrain,
    foldEdges: [
      if (!isFrontOpen)
        FoldEdge(start: const Vec2(0, 0), end: Vec2(0, neckBottomY)),
    ],
    drillHoles: [Vec2(apexX, apexY)],
    notches: [
      NotchMark(
        position: Vec2(apexX + joinSA, apexY),
        inwardNormal: const Vec2(-1, 0),
        style: NotchStyle.double,
        label: 'APEX',
      ),
    ],
    grainline: Grainline(
      start: Vec2(apexX * 0.45, inchToMm(1.5)),
      end: Vec2(
        apexX * 0.45,
        math.max(inchToMm(3.5), neckBottomY - inchToMm(0.75)),
      ),
      grainType: c.cutGrain,
      label: c.cutGrain == GrainType.crossBias45 ? '45° BIAS' : 'GRAINLINE',
    ),
    anchors: {'apex': AnchorPoint(name: 'apex', position: Vec2(apexX, apexY))},
    labelPosition: Vec2(apexX * 0.48, apexY + inchToMm(0.8)),
  );
  final centerPiece = centerPieceRaw.translated(Vec2(0, frontOriginY));

  final sideOffsetX = centerPiece.boundingBox().maxX + inchToMm(2.0);
  final sideBotY = math.max(lowerSideBaseY, sideWaistRise);
  final sidePieceRaw = PatternPiece(
    id: 'princess_side',
    name: 'Princess Side',
    cutContour: ContourPath(
      id: 'princess_side_cut',
      isClosed: true,
      segments: [
        CubicSegment(lowerSideCurve.translated(sideJoinShift)),
        CubicSegment(upperSeamCurve.translated(sideJoinShift)),
        LineSegment(armSplitPt + sideJoinShift, armSplitPt),
        CubicSegment(armLower),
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
          Vec2(waistCutX, sideBotY),
        ),
        LineSegment(
          Vec2(waistCutX, sideBotY),
          Vec2(lowerSideBaseX - joinSA, lowerSideBaseY),
        ),
      ],
    ),
    stitchContour: ContourPath(
      id: 'princess_side_stitch',
      isClosed: true,
      segments: [
        CubicSegment(
          CubicBezier(
            Vec2(lowerSideBaseX, lowerSideBaseY + botMargin),
            Vec2(
              lowerSideBaseX - dartGapHalf * 0.2,
              lowerSideBaseY +
                  botMargin +
                  (apexY - lowerSideBaseY - botMargin) * 0.38,
            ),
            Vec2(
              apexX + dartGapHalf * 0.12,
              lowerSideBaseY +
                  botMargin +
                  (apexY - lowerSideBaseY - botMargin) * 0.72,
            ),
            Vec2(apexX, apexY),
          ),
        ),
        CubicSegment(upperSeamStitch),
        CubicSegment(armLowerStitch),
        LineSegment(
          Vec2(chestStitchX, underarmY),
          Vec2(waistTotalStitchW, sideBotY + botMargin),
        ),
        LineSegment(
          Vec2(waistTotalStitchW, sideBotY + botMargin),
          Vec2(lowerSideBaseX, lowerSideBaseY + botMargin),
        ),
      ],
    ),
    cutQuantity: 2,
    isMirroredPair: true,
    grainType: c.cutGrain,
    notches: [
      NotchMark(
        position: Vec2(apexX - joinSA, apexY),
        inwardNormal: const Vec2(1, 0),
        style: NotchStyle.double,
        label: 'APEX',
      ),
      NotchMark(
        position: armLower.pointAt(0.45),
        inwardNormal: armLower.rightNormalAt(0.45),
        style: NotchStyle.single,
        label: 'F',
      ),
    ],
    grainline: Grainline(
      start: Vec2((apexX + chestStitchX) * 0.55, inchToMm(1.5)),
      end: Vec2((apexX + chestStitchX) * 0.55, underarmY - inchToMm(0.75)),
      grainType: c.cutGrain,
      label: c.cutGrain == GrainType.crossBias45 ? '45° BIAS' : 'GRAINLINE',
    ),
    anchors: {'apex': AnchorPoint(name: 'apex', position: Vec2(apexX, apexY))},
    labelPosition: Vec2((apexX + chestCutX) * 0.55, underarmY * 0.52),
  );
  final sideBox = sidePieceRaw.boundingBox();
  final sidePiece = sidePieceRaw.translated(
    Vec2(sideOffsetX - sideBox.minX, frontOriginY),
  );

  // 4) Sleeve placed above front panels
  final frontTopY = math.max(
    centerPiece.boundingBox().maxY,
    sidePiece.boundingBox().maxY,
  );
  final sleevePiece = buildBaseSleevePiece(
    request: request,
    metrics: metrics,
    origin: Vec2(0, frontTopY + gapMm),
  );
  final sleeveCapArcMm = sleevePiece.stitchContour!.segments
      .whereType<CubicSegment>()
      .fold(0.0, (sum, seg) => sum + seg.arcLength());

  // 5) Auto-calculated 45° bias neck facing strip sized from TRUE circumference!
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
    centerPiece,
    sidePiece,
    if (pattiPiece != null) pattiPiece,
    sleevePiece,
    biasStrip,
  ];

  return PatternDocument(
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
      'princessCenterSeam': centerSeamArc,
      'princessSideSeam': sideSeamArc,
      'princessSeamDiff': (centerSeamArc - sideSeamArc).abs(),
    },
    metadata: {
      'family': BlouseFamily.princess.name,
      'opening': request.opening.code,
      'hasPatti': request.hasPatti.toString(),
      'sleeveStyle': request.sleeveStyle.label,
      'frontNeck': request.frontNeckStyle.label,
      'backNeck': request.backNeckStyle.label,
    },
  );
}
