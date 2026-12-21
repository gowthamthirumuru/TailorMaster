import 'dart:math' as math;

import 'package:meta/meta.dart';

import '../../math/cubic_bezier.dart';
import '../../math/solvers.dart';
import '../../math/units.dart';
import '../../math/vec2.dart';
import '../../validation/measurement_validator.dart';
import 'blouse_inputs.dart';

/// Clamps [value] into `[min(a, b), max(a, b)]` so inverted bounds can never
/// throw `ArgumentError` on extreme or adversarial inputs.
double safeClamp(double value, double a, double b) {
  final lo = math.min(a, b);
  final hi = math.max(a, b);
  return value.clamp(lo, hi).toDouble();
}

/// Derived geometric quantities shared across Back, Front, Cross Patti, and Sleeve
/// (analogous to FreeSewing's `Store`).
@immutable
class BlouseDerivedMetrics {
  const BlouseDerivedMetrics({
    required this.effectiveUpperChestMm,
    required this.effectiveCenterChestMm,
    required this.effectiveWaistMm,
    required this.cupDeltaMm,
    required this.extraFrontLengthMm,
    required this.extraDartIntakeMm,
    required this.shoulderReductionMm,
    required this.effectiveHalfShoulderMm,
    required this.neckTopXMm,
    required this.armholeHeightMm,
    required this.backArmholeArcMm,
    required this.frontArmholeArcMm,
    required this.totalArmholeArcMm,
    required this.apexOffsetXMm,
    required this.effectiveFrontNeckDepthMm,
    required this.effectiveBackNeckDepthMm,
  });

  final double effectiveUpperChestMm;
  final double effectiveCenterChestMm;
  final double effectiveWaistMm;
  final double cupDeltaMm;
  final double extraFrontLengthMm;
  final double extraDartIntakeMm;
  final double shoulderReductionMm;
  final double effectiveHalfShoulderMm;
  final double neckTopXMm;
  final double armholeHeightMm;
  final double backArmholeArcMm;
  final double frontArmholeArcMm;
  final double totalArmholeArcMm;
  final double apexOffsetXMm;
  final double effectiveFrontNeckDepthMm;
  final double effectiveBackNeckDepthMm;
}

/// Deep-neck shoulder reduction preventing strap slip (`kandha girna`).
///
/// Matches Indian master tailoring charts and the `Size 40` reference
/// (`15.5"/2 - 2.0" = 5.75"` for a `10"` deep back neck).
double computeShoulderReductionMm({
  required double backNeckDepthMm,
  required BasicNeckStyle backNeckStyle,
}) {
  if (backNeckStyle == BasicNeckStyle.close ||
      backNeckStyle == BasicNeckStyle.jewelCrew ||
      backNeckStyle == BasicNeckStyle.chokerHighBand) {
    return 0.0;
  }
  if (backNeckStyle == BasicNeckStyle.boat ||
      backNeckStyle == BasicNeckStyle.offShoulderStraight) {
    return inchToMm(0.25);
  }

  final depthIn = mmToInch(backNeckDepthMm);
  double reductionIn;
  if (depthIn <= 3.0) {
    reductionIn = 0.0;
  } else if (depthIn <= 4.0) {
    reductionIn = 0.25 * (depthIn - 3.0);
  } else if (depthIn <= 6.0) {
    reductionIn = 0.25 + 0.25 * (depthIn - 4.0);
  } else if (depthIn <= 8.0) {
    reductionIn = 0.75 + 0.25 * (depthIn - 6.0);
  } else if (depthIn <= 10.0) {
    reductionIn = 1.25 + 0.375 * (depthIn - 8.0);
  } else {
    reductionIn = math.min(2.25, 2.0 + 0.25 * (depthIn - 10.0));
  }
  return inchToMm(reductionIn);
}

/// Back armhole curve traveling from shoulder tip `(halfSh, topY)` down to
/// chest-side underarm `(chestX, underarmY)`.
CubicBezier buildBackArmholeBezier({
  required double halfShoulderX,
  required double shoulderTipY,
  required double chestX,
  required double underarmY,
  required double bellyFactor,
}) {
  final h = shoulderTipY - underarmY;
  final dx = chestX - halfShoulderX;
  return CubicBezier(
    Vec2(halfShoulderX, shoulderTipY),
    Vec2(halfShoulderX, underarmY + bellyFactor * h),
    Vec2(halfShoulderX + 0.25 * dx, underarmY),
    Vec2(chestX, underarmY),
  );
}

/// Front armhole curve scooped inward (`~0.5"`) to prevent armpit bunching.
CubicBezier buildFrontArmholeBezier({
  required double halfShoulderX,
  required double shoulderTipY,
  required double chestX,
  required double underarmY,
  required double bellyFactor,
  required double scoopMm,
}) {
  final h = shoulderTipY - underarmY;
  final dx = chestX - halfShoulderX;
  final maxScoop = math.min(scoopMm, math.max(4.0, dx * 0.28));
  return CubicBezier(
    Vec2(halfShoulderX, shoulderTipY),
    Vec2(halfShoulderX - maxScoop, underarmY + bellyFactor * h),
    Vec2(halfShoulderX + 0.15 * dx, underarmY),
    Vec2(chestX, underarmY),
  );
}

/// Computes all shared bodice metrics from [BlouseDraftRequest].
BlouseDerivedMetrics computeDerivedBlouseMetrics(BlouseDraftRequest req) {
  final m = req.measurements;
  final c = req.customization;
  final p = req.fitPreset;

  // Apply wearing ease ONLY for raw body measurements (never for stitched blouse!).
  final applyEase = m.source == MeasureSource.body;
  final paddedExtra = c.paddedCups ? inchToMm(0.5) : 0.0;
  final upperChest = m.upperChestMm + (applyEase ? p.upperChestEaseMm : 0.0);
  final centerChest =
      m.centerChestMm + (applyEase ? p.bustEaseMm : 0.0) + paddedExtra;
  final waist = m.waistMm + (applyEase ? p.waistEaseMm : 0.0);

  final cupDelta = math.max(0.0, centerChest - upperChest);
  final extraFrontLen = (cupDelta * 0.25).clamp(0.0, inchToMm(1.0));
  final extraDartIntake = (cupDelta * 0.25).clamp(0.0, inchToMm(1.0));

  // Neck depths override cleanly for Boat / Close neck silhouettes.
  final maxNeckDepth = math.max(inchToMm(1.5), m.lengthMm - inchToMm(1.5));
  final backNeckDepth = switch (req.backNeckStyle) {
    BasicNeckStyle.close ||
    BasicNeckStyle.jewelCrew ||
    BasicNeckStyle.chokerHighBand => safeClamp(
      m.backNeckDepthMm,
      inchToMm(1.0),
      inchToMm(2.5),
    ),
    BasicNeckStyle.boat || BasicNeckStyle.offShoulderStraight => safeClamp(
      m.backNeckDepthMm,
      inchToMm(1.0),
      inchToMm(4.0),
    ),
    _ => safeClamp(m.backNeckDepthMm, inchToMm(1.0), maxNeckDepth),
  };
  final frontNeckDepth = switch (req.frontNeckStyle) {
    BasicNeckStyle.close ||
    BasicNeckStyle.jewelCrew ||
    BasicNeckStyle.chokerHighBand => safeClamp(
      m.frontNeckDepthMm,
      inchToMm(1.0),
      inchToMm(3.0),
    ),
    BasicNeckStyle.boat || BasicNeckStyle.offShoulderStraight => safeClamp(
      m.frontNeckDepthMm,
      inchToMm(1.0),
      inchToMm(4.0),
    ),
    _ => safeClamp(m.frontNeckDepthMm, inchToMm(1.0), maxNeckDepth),
  };

  final rawHalfSh = m.fullShoulderMm / 2.0;
  final reduction = computeShoulderReductionMm(
    backNeckDepthMm: backNeckDepth,
    backNeckStyle: req.backNeckStyle,
  );
  final strapCutWidth = m.strapWidthMm + inchToMm(0.5);
  final minHalfSh = inchToMm(2.0) + strapCutWidth;
  final chestQuarter = upperChest / 4.0;
  // Ensure shoulder stays meaningfully inside chest quarter line (never crashes!).
  final shoulderLo = math.min(minHalfSh, chestQuarter - inchToMm(0.75));
  final shoulderHi = math.min(rawHalfSh, chestQuarter - inchToMm(0.5));
  final effectiveHalfSh = safeClamp(
    rawHalfSh - reduction,
    shoulderLo,
    shoulderHi,
  );
  final neckTopX = math.max(inchToMm(1.85), effectiveHalfSh - strapCutWidth);

  // Solve armhole height so total NET STITCH armhole arc (back + front,
  // excluding shoulder `topMargin`) matches target `armholeRoundMm`.
  final topMargin = c.topMarginMm ?? inchToMm(p.topMarginIn);
  final targetArmhole = m.armholeRoundMm;
  final chartEstimate = upperChest / 6.0 + inchToMm(0.75) + topMargin;
  final minH = math.max(
    inchToMm(4.5) + topMargin,
    chartEstimate - inchToMm(0.85),
  );
  final maxH = math.min(
    inchToMm(8.75) + topMargin,
    chartEstimate + inchToMm(1.0),
  );
  final slope = c.shoulderShape.slopeMm;
  final scoop = inchToMm(p.frontArmholeScoopIn);

  final solvedArmholeH = solveMonotonicBisection(
    min: minH,
    max: math.max(minH + inchToMm(0.5), maxH),
    target: targetArmhole,
    tolerance: 0.2,
    evaluate: (h) {
      final stitchTopY = h - topMargin - slope;
      final b = buildBackArmholeBezier(
        halfShoulderX: effectiveHalfSh,
        shoulderTipY: stitchTopY,
        chestX: chestQuarter,
        underarmY: 0,
        bellyFactor: p.armholeBackBellyFactor,
      );
      final f = buildFrontArmholeBezier(
        halfShoulderX: effectiveHalfSh,
        shoulderTipY: stitchTopY,
        chestX: chestQuarter,
        underarmY: 0,
        bellyFactor: p.armholeFrontBellyFactor,
        scoopMm: scoop,
      );
      return b.arcLength() + f.arcLength();
    },
  );

  final stitchTipY = solvedArmholeH - topMargin - slope;
  final backCurve = buildBackArmholeBezier(
    halfShoulderX: effectiveHalfSh,
    shoulderTipY: stitchTipY,
    chestX: chestQuarter,
    underarmY: 0,
    bellyFactor: p.armholeBackBellyFactor,
  );
  final frontCurve = buildFrontArmholeBezier(
    halfShoulderX: effectiveHalfSh,
    shoulderTipY: stitchTipY,
    chestX: chestQuarter,
    underarmY: 0,
    bellyFactor: p.armholeFrontBellyFactor,
    scoopMm: scoop,
  );
  final backArc = backCurve.arcLength();
  final frontArc = frontCurve.arcLength();

  final apexOffsetX =
      c.frontDartDistanceMm ??
      (centerChest / 10.0).clamp(inchToMm(2.75), inchToMm(4.75)).toDouble();

  return BlouseDerivedMetrics(
    effectiveUpperChestMm: upperChest,
    effectiveCenterChestMm: centerChest,
    effectiveWaistMm: waist,
    cupDeltaMm: cupDelta,
    extraFrontLengthMm: extraFrontLen,
    extraDartIntakeMm: extraDartIntake,
    shoulderReductionMm: rawHalfSh - effectiveHalfSh,
    effectiveHalfShoulderMm: effectiveHalfSh,
    neckTopXMm: neckTopX,
    armholeHeightMm: solvedArmholeH,
    backArmholeArcMm: backArc,
    frontArmholeArcMm: frontArc,
    totalArmholeArcMm: backArc + frontArc,
    apexOffsetXMm: apexOffsetX,
    effectiveFrontNeckDepthMm: frontNeckDepth,
    effectiveBackNeckDepthMm: backNeckDepth,
  );
}
