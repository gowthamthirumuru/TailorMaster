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
import 'blouse_parts.dart';

/// Parametric generator for the traditional **Katori Blouse** (always cut with
/// a **45° Cross-Bias `katori_cup`**, contoured `katori_side` cradle, and
/// doubled `cross_patti` waist belt!).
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

  // 3) Katori Side Panel (cradle piece)
  final frontH = math.max(
    m.lengthMm - inchToMm(2.0) + metrics.extraFrontLengthMm,
    m.frontDartPointMm + inchToMm(2.5),
  );
  final underarmY = math.max(inchToMm(4.25), frontH - metrics.armholeHeightMm);
  final neckTopX = metrics.neckTopXMm + frontPlacket;
  final halfShX = metrics.effectiveHalfShoulderMm + frontPlacket;
  final chestStitchX =
      metrics.effectiveCenterChestMm / 4.0 + inchToMm(0.25) + frontPlacket;
  final chestCutX = chestStitchX + frontSideSeam;
  final cupSizeMm =
      (metrics.effectiveCenterChestMm / 6.0 + metrics.cupDeltaMm * 0.25).clamp(
        inchToMm(4.75),
        inchToMm(7.5),
      );
  final cradleInnerX = (cupSizeMm * 0.65).clamp(
    neckTopX + inchToMm(0.25),
    chestStitchX - inchToMm(1.0),
  );

  final frontArmhole = buildFrontArmholeBezier(
    halfShoulderX: halfShX,
    shoulderTipY: frontH - slope,
    chestX: chestStitchX,
    underarmY: underarmY,
    bellyFactor: request.fitPreset.armholeFrontBellyFactor,
    scoopMm: inchToMm(request.fitPreset.frontArmholeScoopIn),
  );
  final cradleCurve = CubicBezier(
    Vec2(neckTopX, frontH),
    Vec2(cradleInnerX - inchToMm(0.25), frontH * 0.68),
    Vec2(cradleInnerX + inchToMm(0.45), frontH * 0.30),
    Vec2(cradleInnerX * 0.92, 0),
  );

  final frontOriginY = backBox.maxY + gapMm;
  final sidePiece = PatternPiece(
    id: 'katori_side',
    name: 'Katori Side Cradle',
    cutContour: ContourPath(
      id: 'katori_side_cut',
      isClosed: true,
      segments: [
        LineSegment(Vec2(neckTopX, frontH), Vec2(halfShX, frontH - slope)),
        CubicSegment(frontArmhole),
        LineSegment(Vec2(chestStitchX, underarmY), Vec2(chestCutX, underarmY)),
        LineSegment(
          Vec2(chestCutX, underarmY),
          Vec2(chestCutX - inchToMm(0.25), 0),
        ),
        LineSegment(
          Vec2(chestCutX - inchToMm(0.25), 0),
          Vec2(cradleInnerX * 0.92, 0),
        ),
        CubicSegment(cradleCurve.reversed()),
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
    ],
    grainline: Grainline(
      start: Vec2((cradleInnerX + chestStitchX) * 0.52, inchToMm(1.5)),
      end: Vec2(
        (cradleInnerX + chestStitchX) * 0.52,
        underarmY - inchToMm(0.5),
      ),
      label: 'GRAINLINE',
    ),
    labelPosition: Vec2((cradleInnerX + chestCutX) * 0.54, underarmY * 0.55),
  ).translated(Vec2(0, frontOriginY));

  // 4) Katori Cup (mandatory TRUE 45° CROSS BIAS with expanded bottom V-dart!)
  final cupW = cupSizeMm + inchToMm(2.0);
  final cupH = cupSizeMm + inchToMm(2.25);
  final cupApex = Vec2(cupW * 0.52, cupH * 0.34);
  final cupDartHalf = inchToMm(1.15) + metrics.extraDartIntakeMm * 0.35;
  final cupNeckTopX = cupW * 0.42;
  final cupNeckBottomY = cupH * 0.62;

  final cupRaw = PatternPiece(
    id: 'katori_cup',
    name: 'Katori Cup (Bias)',
    cutContour: ContourPath(
      id: 'katori_cup_cut',
      isClosed: true,
      segments: [
        LineSegment(Vec2(0, inchToMm(1.2)), Vec2(0, cupNeckBottomY)),
        ...buildNeckCurveSegments(
          style: request.frontNeckStyle == BasicNeckStyle.close
              ? BasicNeckStyle.round
              : request.frontNeckStyle,
          centerX: 0,
          bottomY: cupNeckBottomY,
          neckTopX: cupNeckTopX,
          topY: cupH,
          broadWidthMm: frontNeckBroad,
        ),
        CubicSegment(
          CubicBezier(
            Vec2(cupNeckTopX, cupH),
            Vec2(cupW * 0.88, cupH * 0.84),
            Vec2(cupW, cupH * 0.45),
            Vec2(cupW, inchToMm(1.35)),
          ),
        ),
        LineSegment(Vec2(cupW, inchToMm(1.35)), Vec2(cupApex.x, 0)),
        LineSegment(Vec2(cupApex.x, 0), Vec2(0, inchToMm(1.2))),
      ],
    ),
    cutQuantity: 2,
    isMirroredPair: true,
    grainType: GrainType.crossBias45,
    darts: [
      DartAnnotation(
        id: 'katori_cup_dart',
        apex: cupApex,
        legStart: Vec2(cupApex.x - cupDartHalf, inchToMm(0.6)),
        legEnd: Vec2(cupApex.x + cupDartHalf, inchToMm(0.6)),
        stitchStopPoint: Vec2(cupApex.x, cupApex.y - inchToMm(0.75)),
        intakeMm: cupDartHalf * 2.0,
        label: 'Cup Dart',
      ),
    ],
    drillHoles: [cupApex],
    grainline: Grainline(
      start: Vec2(cupW * 0.25, cupH * 0.28),
      end: Vec2(cupW * 0.72, cupH * 0.75),
      grainType: GrainType.crossBias45,
      label: '45° BIAS',
    ),
    anchors: {'apex': AnchorPoint(name: 'apex', position: cupApex)},
    labelPosition: Vec2(cupW * 0.5, cupH * 0.56),
  );
  final cupOffsetX = sidePiece.boundingBox().maxX + inchToMm(2.0);
  final cupPiece = cupRaw.translated(Vec2(cupOffsetX, frontOriginY));

  // 5) Sleeve & Bias Strip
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
    totalNeckArcMm:
        metrics.effectiveBackNeckDepthMm +
        metrics.effectiveFrontNeckDepthMm +
        inchToMm(4.0),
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
    formulaVersion: '1.0.0',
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
      'shoulderReduction': metrics.shoulderReductionMm,
      'effectiveHalfShoulder': metrics.effectiveHalfShoulderMm,
      'armholeHeight': metrics.armholeHeightMm,
      'totalArmholeArc': metrics.totalArmholeArcMm,
      'sleeveCapArc': sleeveCapArcMm,
      'sleeveCapEase': sleeveCapArcMm - metrics.totalArmholeArcMm,
      'katoriCupWidth': cupW,
    },
    metadata: {
      'family': BlouseFamily.katori.name,
      'opening': request.opening.code,
      'hasPatti': 'true',
      'sleeveStyle': request.sleeveStyle.label,
      'frontNeck': request.frontNeckStyle.label,
      'backNeck': request.backNeckStyle.label,
    },
  );
}
