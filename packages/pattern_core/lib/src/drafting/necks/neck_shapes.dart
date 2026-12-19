import 'dart:math' as math;

import '../../ir/contour_path.dart';
import '../../math/cubic_bezier.dart';
import '../../math/vec2.dart';
import '../blouse/blouse_inputs.dart';

/// Builds neckline segments traveling from center-line bottom `(centerX, bottomY)`
/// up to shoulder-neck top `(neckTopX, topY)` with smooth 90° horizontal entry
/// at the fold/center edge (so unfolding never creates a sharp "beak").
List<PathSegment> buildNeckCurveSegments({
  required BasicNeckStyle style,
  required double centerX,
  required double bottomY,
  required double neckTopX,
  required double topY,
  required double broadWidthMm,
}) {
  final start = Vec2(centerX, bottomY);
  final end = Vec2(neckTopX, topY);
  final depth = math.max(1.0, topY - bottomY);
  final maxX = math.max(neckTopX, centerX + broadWidthMm);

  return switch (style) {
    BasicNeckStyle.round || BasicNeckStyle.close || BasicNeckStyle.boat => [
      CubicSegment(
        CubicBezier(
          start,
          Vec2(centerX + (maxX - centerX) * 0.72, bottomY),
          Vec2(neckTopX + (maxX - neckTopX) * 0.25, bottomY + depth * 0.28),
          end,
        ),
      ),
    ],
    BasicNeckStyle.uDeep => [
      CubicSegment(
        CubicBezier(
          start,
          Vec2(centerX + (maxX - centerX) * 0.85, bottomY),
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
          Vec2(centerX + (neckTopX - centerX) * 0.35, bottomY + depth * 0.15),
          Vec2(neckTopX - (neckTopX - centerX) * 0.08, bottomY + depth * 0.65),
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
        Vec2(neckTopX - math.min(20.0, (neckTopX - centerX) * 0.35), bottomY),
      ),
      CubicSegment(
        CubicBezier(
          Vec2(neckTopX - math.min(20.0, (neckTopX - centerX) * 0.35), bottomY),
          Vec2(neckTopX, bottomY),
          Vec2(neckTopX, bottomY),
          Vec2(neckTopX, bottomY + math.min(20.0, depth * 0.25)),
        ),
      ),
      LineSegment(Vec2(neckTopX, bottomY + math.min(20.0, depth * 0.25)), end),
    ],
  };
}
