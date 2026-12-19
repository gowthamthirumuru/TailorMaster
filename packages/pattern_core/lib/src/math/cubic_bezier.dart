import 'dart:math' as math;

import 'package:meta/meta.dart';

import 'polygon_ops.dart';
import 'vec2.dart';

/// Immutable cubic Bézier curve defined by endpoints [p0], [p3] and control
/// handles [p1], [p2] (in millimeters).
@immutable
class CubicBezier {
  const CubicBezier(this.p0, this.p1, this.p2, this.p3);

  final Vec2 p0;
  final Vec2 p1;
  final Vec2 p2;
  final Vec2 p3;

  // 5-point Gauss-Legendre nodes and weights on [0, 1].
  static const List<double> _glNodes = [
    0.04691007703066802,
    0.2307653449471585,
    0.5,
    0.7692346550528415,
    0.953089922969332,
  ];
  static const List<double> _glWeights = [
    0.11846344252809454,
    0.23931433524968324,
    0.28444444444444444,
    0.23931433524968324,
    0.11846344252809454,
  ];

  bool get isFinite => p0.isFinite && p1.isFinite && p2.isFinite && p3.isFinite;

  Vec2 pointAt(double t) {
    final mt = 1.0 - t;
    final mt2 = mt * mt;
    final t2 = t * t;
    return p0 * (mt2 * mt) +
        p1 * (3.0 * mt2 * t) +
        p2 * (3.0 * mt * t2) +
        p3 * (t2 * t);
  }

  Vec2 derivativeAt(double t) {
    final mt = 1.0 - t;
    return (p1 - p0) * (3.0 * mt * mt) +
        (p2 - p1) * (6.0 * mt * t) +
        (p3 - p2) * (3.0 * t * t);
  }

  Vec2 tangentAt(double t) {
    final d = derivativeAt(t);
    if (d.lengthSquared > 1e-18) return d.normalized();
    // Fallback for zero-derivative endpoints (coincident control handle).
    final chord = p3 - p0;
    return chord.normalized();
  }

  /// Unit normal pointing left (+90°) of travel direction.
  Vec2 leftNormalAt(double t) => tangentAt(t).perpLeft;

  /// Unit normal pointing right (-90°) of travel direction.
  Vec2 rightNormalAt(double t) => tangentAt(t).perpRight;

  /// Exact De Casteljau split at parameter [t] in `[0, 1]`.
  (CubicBezier left, CubicBezier right) splitAt(double t) {
    final p01 = p0.lerp(p1, t);
    final p12 = p1.lerp(p2, t);
    final p23 = p2.lerp(p3, t);
    final p012 = p01.lerp(p12, t);
    final p123 = p12.lerp(p23, t);
    final p0123 = p012.lerp(p123, t);
    return (
      CubicBezier(p0, p01, p012, p0123),
      CubicBezier(p0123, p123, p23, p3),
    );
  }

  /// Returns a reversed copy traveling from [p3] to [p0].
  CubicBezier reversed() => CubicBezier(p3, p2, p1, p0);

  /// Translates all four control points by [delta].
  CubicBezier translated(Vec2 delta) =>
      CubicBezier(p0 + delta, p1 + delta, p2 + delta, p3 + delta);

  CubicBezier rotated(double radians, {Vec2 pivot = Vec2.zero}) => CubicBezier(
    p0.rotateAround(pivot, radians),
    p1.rotateAround(pivot, radians),
    p2.rotateAround(pivot, radians),
    p3.rotateAround(pivot, radians),
  );

  CubicBezier mirroredX(double axisX) => CubicBezier(
    p0.mirrorX(axisX),
    p1.mirrorX(axisX),
    p2.mirrorX(axisX),
    p3.mirrorX(axisX),
  );

  /// High-precision arc length using subdivided 5-point Gauss-Legendre
  /// quadrature (sub-0.001 mm accuracy for typical garment curves).
  double arcLength({int subdivisions = 4}) {
    final n = math.max(1, subdivisions);
    final step = 1.0 / n;
    var sum = 0.0;
    for (var s = 0; s < n; s++) {
      final a = s * step;
      for (var i = 0; i < _glNodes.length; i++) {
        final t = a + _glNodes[i] * step;
        sum += _glWeights[i] * step * derivativeAt(t).length;
      }
    }
    return sum;
  }

  /// Finds parameter `t ∈ [0, 1]` whose arc length from [p0] equals
  /// [targetLengthMm] using bisection.
  double parameterAtLength(
    double targetLengthMm, {
    int iterations = 28,
    int subdivisions = 4,
  }) {
    if (targetLengthMm <= 0) return 0.0;
    final total = arcLength(subdivisions: subdivisions);
    if (targetLengthMm >= total) return 1.0;

    var lo = 0.0;
    var hi = 1.0;
    for (var i = 0; i < iterations; i++) {
      final mid = 0.5 * (lo + hi);
      final (left, _) = splitAt(mid);
      if (left.arcLength(subdivisions: subdivisions) < targetLengthMm) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    return 0.5 * (lo + hi);
  }

  /// Adaptive polyline flattening guaranteeing chord deviation `<= maxErrorMm`.
  ///
  /// Includes both [p0] and [p3].
  List<Vec2> flatten({double maxErrorMm = 0.1, int maxDepth = 10}) {
    final out = <Vec2>[p0];
    _flattenRecursive(this, maxErrorMm, 0, maxDepth, out);
    return out;
  }

  static void _flattenRecursive(
    CubicBezier c,
    double maxError,
    int depth,
    int maxDepth,
    List<Vec2> out,
  ) {
    final d1 = _pointToLineDistance(c.p1, c.p0, c.p3);
    final d2 = _pointToLineDistance(c.p2, c.p0, c.p3);
    if (depth >= maxDepth || (d1 <= maxError && d2 <= maxError)) {
      out.add(c.p3);
      return;
    }
    final (left, right) = c.splitAt(0.5);
    _flattenRecursive(left, maxError, depth + 1, maxDepth, out);
    _flattenRecursive(right, maxError, depth + 1, maxDepth, out);
  }

  static double _pointToLineDistance(Vec2 p, Vec2 a, Vec2 b) {
    final ab = b - a;
    final len = ab.length;
    if (len <= 1e-12) return p.distanceTo(a);
    return (p - a).cross(ab).abs() / len;
  }

  /// Tight bounding box via dense flattening (exact enough for CAD layout).
  BoundingBox boundingBox() =>
      BoundingBox.fromPoints(flatten(maxErrorMm: 0.25));

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CubicBezier &&
          p0 == other.p0 &&
          p1 == other.p1 &&
          p2 == other.p2 &&
          p3 == other.p3;

  @override
  int get hashCode => Object.hash(p0, p1, p2, p3);

  @override
  String toString() => 'CubicBezier($p0, $p1, $p2, $p3)';
}
