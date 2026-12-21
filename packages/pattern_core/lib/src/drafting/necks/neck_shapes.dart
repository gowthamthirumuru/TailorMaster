import 'dart:math' as math;

import '../../ir/contour_path.dart';
import '../../math/cubic_bezier.dart';
import '../../math/vec2.dart';
import '../blouse/blouse_inputs.dart';
import 'extended_neck_shapes.dart';

/// Builds neckline segments traveling from center-line bottom `(centerX, bottomY)`
/// up to shoulder-neck top `(neckTopX, topY)` with smooth 90° horizontal entry
/// at the fold/center edge where traditional curves expect it (preventing a
/// sharp "beak" on unfolded pieces).
///
/// All bulge widths are computed relative to [centerX] (never absolute `0`) so
/// front-open/back-open placket offsets never skew or self-intersect curves.
/// Pass [maxAllowedX] to prevent decorative curves (`matka`, `pan`, `uDeep`)
/// from pushing into the shoulder/armhole seam.
List<PathSegment> buildNeckCurveSegments({
  required BasicNeckStyle style,
  required double centerX,
  required double bottomY,
  required double neckTopX,
  required double topY,
  required double broadWidthMm,
  double? maxAllowedX,
}) {
  final start = Vec2(centerX, bottomY);
  final end = Vec2(neckTopX, topY);
  final depth = math.max(1.0, topY - bottomY);
  final rawSpan = math.max(neckTopX - centerX, broadWidthMm);
  final maxSpan = maxAllowedX != null
      ? math.max(neckTopX - centerX, maxAllowedX - centerX)
      : rawSpan;
  final span = math.min(rawSpan, maxSpan);
  final maxX = centerX + span;
  final neckW = math.max(1.0, neckTopX - centerX);

  return switch (style) {
    BasicNeckStyle.round || BasicNeckStyle.close || BasicNeckStyle.boat => [
      CubicSegment(
        CubicBezier(
          start,
          Vec2(centerX + span * 0.72, bottomY),
          Vec2(neckTopX + (maxX - neckTopX) * 0.25, bottomY + depth * 0.28),
          end,
        ),
      ),
    ],
    BasicNeckStyle.uDeep => [
      CubicSegment(
        CubicBezier(
          start,
          Vec2(centerX + span * 0.85, bottomY),
          Vec2(maxX, bottomY + depth * 0.30),
          Vec2(neckTopX + (maxX - neckTopX) * 0.15, bottomY + depth * 0.58),
        ),
      ),
      LineSegment(
        Vec2(neckTopX + (maxX - neckTopX) * 0.15, bottomY + depth * 0.58),
        end,
      ),
    ],
    BasicNeckStyle.vNeck => [LineSegment(start, end)],
    BasicNeckStyle.curvedV => [
      CubicSegment(
        CubicBezier(
          start,
          Vec2(centerX + neckW * 0.35, bottomY + depth * 0.15),
          Vec2(neckTopX - neckW * 0.08, bottomY + depth * 0.65),
          end,
        ),
      ),
    ],
    BasicNeckStyle.square => [
      LineSegment(start, Vec2(neckTopX, bottomY)),
      LineSegment(Vec2(neckTopX, bottomY), end),
    ],
    BasicNeckStyle.roundSquare => [
      LineSegment(
        start,
        Vec2(neckTopX - math.min(20.0, neckW * 0.35), bottomY),
      ),
      CubicSegment(
        CubicBezier(
          Vec2(neckTopX - math.min(20.0, neckW * 0.35), bottomY),
          Vec2(neckTopX, bottomY),
          Vec2(neckTopX, bottomY),
          Vec2(neckTopX, bottomY + math.min(20.0, depth * 0.25)),
        ),
      ),
      LineSegment(Vec2(neckTopX, bottomY + math.min(20.0, depth * 0.25)), end),
    ],
    BasicNeckStyle.sweetheart => [
      CubicSegment(
        CubicBezier(
          start,
          Vec2(centerX + span * 0.42, bottomY + depth * 0.22),
          Vec2(centerX + span * 0.92, bottomY + depth * 0.14),
          Vec2(neckTopX + (maxX - neckTopX) * 0.18, bottomY + depth * 0.46),
        ),
      ),
      LineSegment(
        Vec2(neckTopX + (maxX - neckTopX) * 0.18, bottomY + depth * 0.46),
        end,
      ),
    ],
    BasicNeckStyle.matka => [
      CubicSegment(
        CubicBezier(
          start,
          Vec2(centerX + span * 0.92, bottomY),
          Vec2(
            math.min(maxAllowedX ?? double.infinity, maxX + span * 0.18),
            bottomY + depth * 0.36,
          ),
          Vec2(neckTopX + (maxX - neckTopX) * 0.08, bottomY + depth * 0.68),
        ),
      ),
      CubicSegment(
        CubicBezier(
          Vec2(neckTopX + (maxX - neckTopX) * 0.08, bottomY + depth * 0.68),
          Vec2(neckTopX - neckW * 0.08, bottomY + depth * 0.84),
          Vec2(neckTopX, bottomY + depth * 0.92),
          end,
        ),
      ),
    ],
    BasicNeckStyle.pan => [
      CubicSegment(
        CubicBezier(
          start,
          Vec2(centerX + span * 0.55, bottomY + depth * 0.05),
          Vec2(
            math.min(maxAllowedX ?? double.infinity, centerX + span * 1.04),
            bottomY + depth * 0.32,
          ),
          Vec2(
            math.min(maxAllowedX ?? double.infinity, centerX + span * 0.98),
            bottomY + depth * 0.62,
          ),
        ),
      ),
      CubicSegment(
        CubicBezier(
          Vec2(
            math.min(maxAllowedX ?? double.infinity, centerX + span * 0.98),
            bottomY + depth * 0.62,
          ),
          Vec2(neckTopX + (maxX - neckTopX) * 0.25, bottomY + depth * 0.82),
          Vec2(neckTopX, bottomY + depth * 0.92),
          end,
        ),
      ),
    ],
    BasicNeckStyle.pentagon => [
      LineSegment(start, Vec2(neckTopX, bottomY + depth * 0.24)),
      LineSegment(Vec2(neckTopX, bottomY + depth * 0.24), end),
    ],
    BasicNeckStyle.glass => [
      LineSegment(start, Vec2(centerX + neckW * 0.72, bottomY)),
      LineSegment(
        Vec2(centerX + neckW * 0.72, bottomY),
        Vec2(neckTopX + (maxX - neckTopX) * 0.14, bottomY + depth * 0.42),
      ),
      LineSegment(
        Vec2(neckTopX + (maxX - neckTopX) * 0.14, bottomY + depth * 0.42),
        end,
      ),
    ],
    BasicNeckStyle.keyhole => [
      CubicSegment(
        CubicBezier(
          start,
          Vec2(centerX + span * 0.80, bottomY + depth * 0.04),
          Vec2(maxX, bottomY + depth * 0.30),
          Vec2(centerX + neckW * 0.82, bottomY + depth * 0.62),
        ),
      ),
      CubicSegment(
        CubicBezier(
          Vec2(centerX + neckW * 0.82, bottomY + depth * 0.62),
          Vec2(centerX + neckW * 0.88, bottomY + depth * 0.78),
          Vec2(centerX + neckW * 0.95, bottomY + depth * 0.90),
          end,
        ),
      ),
    ],
    _ => buildExtendedNeckSegments(
      style: style,
      centerX: centerX,
      bottomY: bottomY,
      neckTopX: neckTopX,
      topY: topY,
      span: span,
      maxX: maxX,
    ),
  };
}

/// Computes the exact arc length of a list of neckline [PathSegment]s.
double measureNeckArcMm(List<PathSegment> segments) =>
    segments.fold(0.0, (sum, seg) => sum + seg.arcLength());
