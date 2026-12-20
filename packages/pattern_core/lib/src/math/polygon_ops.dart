import 'dart:math' as math;

import 'package:meta/meta.dart';

import 'vec2.dart';

/// Axis-aligned 2D bounding box in millimeters.
@immutable
class BoundingBox {
  const BoundingBox({
    required this.minX,
    required this.minY,
    required this.maxX,
    required this.maxY,
  });

  factory BoundingBox.fromPoints(Iterable<Vec2> points) {
    final it = points.iterator;
    if (!it.moveNext()) {
      return const BoundingBox(minX: 0, minY: 0, maxX: 0, maxY: 0);
    }
    var minX = it.current.x;
    var maxX = it.current.x;
    var minY = it.current.y;
    var maxY = it.current.y;
    while (it.moveNext()) {
      final p = it.current;
      if (p.x < minX) minX = p.x;
      if (p.x > maxX) maxX = p.x;
      if (p.y < minY) minY = p.y;
      if (p.y > maxY) maxY = p.y;
    }
    return BoundingBox(minX: minX, minY: minY, maxX: maxX, maxY: maxY);
  }

  final double minX;
  final double minY;
  final double maxX;
  final double maxY;

  double get width => maxX - minX;

  double get height => maxY - minY;

  Vec2 get center => Vec2(0.5 * (minX + maxX), 0.5 * (minY + maxY));

  Vec2 get bottomLeft => Vec2(minX, minY);

  Vec2 get topRight => Vec2(maxX, maxY);

  bool get isFinite =>
      minX.isFinite && minY.isFinite && maxX.isFinite && maxY.isFinite;

  BoundingBox union(BoundingBox other) => BoundingBox(
    minX: math.min(minX, other.minX),
    minY: math.min(minY, other.minY),
    maxX: math.max(maxX, other.maxX),
    maxY: math.max(maxY, other.maxY),
  );

  BoundingBox expand(double margin) => BoundingBox(
    minX: minX - margin,
    minY: minY - margin,
    maxX: maxX + margin,
    maxY: maxY + margin,
  );

  bool containsPoint(Vec2 p, {double tolerance = 0.0}) =>
      p.x >= minX - tolerance &&
      p.x <= maxX + tolerance &&
      p.y >= minY - tolerance &&
      p.y <= maxY + tolerance;

  bool intersects(BoundingBox other) =>
      minX <= other.maxX &&
      maxX >= other.minX &&
      minY <= other.maxY &&
      maxY >= other.minY;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BoundingBox &&
          minX == other.minX &&
          minY == other.minY &&
          maxX == other.maxX &&
          maxY == other.maxY;

  @override
  int get hashCode => Object.hash(minX, minY, maxX, maxY);

  @override
  String toString() =>
      'BoundingBox([${minX.toStringAsFixed(2)}, ${minY.toStringAsFixed(2)}] → '
      '[${maxX.toStringAsFixed(2)}, ${maxY.toStringAsFixed(2)}])';
}

/// Computes signed area of a closed polygon (positive = CCW, negative = CW).
double signedArea(List<Vec2> points) {
  final n = points.length;
  if (n < 3) return 0.0;
  var sum = 0.0;
  for (var i = 0; i < n; i++) {
    final a = points[i];
    final b = points[(i + 1) % n];
    sum += a.cross(b);
  }
  return 0.5 * sum;
}

/// Returns `true` if polygon vertices wind counter-clockwise.
bool isCounterClockwise(List<Vec2> points) => signedArea(points) > 0.0;

/// Returns polygon vertices guaranteed to wind counter-clockwise.
List<Vec2> ensureCounterClockwise(List<Vec2> points) =>
    isCounterClockwise(points)
    ? List<Vec2>.of(points)
    : points.reversed.toList();

/// Computes area centroid of a simple closed polygon.
Vec2 polygonCentroid(List<Vec2> points) {
  final n = points.length;
  if (n == 0) return Vec2.zero;
  final a = signedArea(points);
  if (a.abs() < 1e-9) {
    var sx = 0.0;
    var sy = 0.0;
    for (final p in points) {
      sx += p.x;
      sy += p.y;
    }
    return Vec2(sx / n, sy / n);
  }
  var cx = 0.0;
  var cy = 0.0;
  for (var i = 0; i < n; i++) {
    final p0 = points[i];
    final p1 = points[(i + 1) % n];
    final cross = p0.cross(p1);
    cx += (p0.x + p1.x) * cross;
    cy += (p0.y + p1.y) * cross;
  }
  final factor = 1.0 / (6.0 * a);
  return Vec2(cx * factor, cy * factor);
}

/// Total Euclidean length of a polyline.
double polylineLength(List<Vec2> points, {bool closed = false}) {
  if (points.length < 2) return 0.0;
  var total = 0.0;
  for (var i = 0; i < points.length - 1; i++) {
    total += points[i].distanceTo(points[i + 1]);
  }
  if (closed) {
    total += points.last.distanceTo(points.first);
  }
  return total;
}

/// Returns `true` if [points] start and end within [toleranceMm].
bool isClosedLoop(List<Vec2> points, {double toleranceMm = 0.1}) =>
    points.length >= 3 && points.first.distanceTo(points.last) <= toleranceMm;

/// Ray-casting point-in-polygon check (handles concave garment shapes).
bool pointInPolygon(Vec2 p, List<Vec2> polygon) {
  final n = polygon.length;
  if (n < 3) return false;
  var inside = false;
  for (var i = 0, j = n - 1; i < n; j = i++) {
    final pi = polygon[i];
    final pj = polygon[j];
    final intersects =
        ((pi.y > p.y) != (pj.y > p.y)) &&
        (p.x < (pj.x - pi.x) * (p.y - pi.y) / (pj.y - pi.y) + pi.x);
    if (intersects) inside = !inside;
  }
  return inside;
}

/// Infinite line-line intersection between `(a1, a2)` and `(b1, b2)`.
///
/// Returns `null` when lines are parallel or degenerate.
Vec2? lineIntersection(
  Vec2 a1,
  Vec2 a2,
  Vec2 b1,
  Vec2 b2, {
  double epsilon = 1e-9,
}) {
  final r = a2 - a1;
  final s = b2 - b1;
  final denom = r.cross(s);
  if (denom.abs() <= epsilon) return null;
  final t = (b1 - a1).cross(s) / denom;
  return a1 + r * t;
}

/// Finite segment-segment intersection test.
///
/// Returns the intersection point if segments cross strictly inside (or touch
/// within `[0, 1]`), otherwise `null`.
Vec2? segmentIntersection(
  Vec2 a1,
  Vec2 a2,
  Vec2 b1,
  Vec2 b2, {
  double epsilon = 1e-9,
}) {
  final r = a2 - a1;
  final s = b2 - b1;
  final denom = r.cross(s);
  if (denom.abs() <= epsilon) return null;
  final qp = b1 - a1;
  final t = qp.cross(s) / denom;
  final u = qp.cross(r) / denom;
  if (t >= -epsilon &&
      t <= 1.0 + epsilon &&
      u >= -epsilon &&
      u <= 1.0 + epsilon) {
    return a1 + r * t;
  }
  return null;
}

/// Detects non-adjacent self-intersections (including collinear overlaps) in a
/// closed polygon.
///
/// Returns the first offending intersection/overlap point if found, or `null`
/// when the polygon is simple (valid for cutting/plotting).
Vec2? findFirstSelfIntersection(
  List<Vec2> points, {
  double minEdgeLengthMm = 0.05,
}) {
  // Remove closing duplicate vertex if present.
  final clean = <Vec2>[];
  for (final p in points) {
    if (clean.isEmpty || clean.last.distanceTo(p) >= minEdgeLengthMm) {
      clean.add(p);
    }
  }
  if (clean.length > 2 &&
      clean.first.distanceTo(clean.last) < minEdgeLengthMm) {
    clean.removeLast();
  }
  final n = clean.length;
  if (n < 4) return null;

  for (var i = 0; i < n; i++) {
    final a1 = clean[i];
    final a2 = clean[(i + 1) % n];
    for (var j = i + 2; j < n; j++) {
      // Skip adjacent wrapping edge (n-1, 0) when i == 0.
      if (i == 0 && j == n - 1) continue;
      final b1 = clean[j];
      final b2 = clean[(j + 1) % n];
      final hit = segmentIntersection(a1, a2, b1, b2);
      if (hit != null) return hit;

      final overlap = _collinearOverlapPoint(a1, a2, b1, b2);
      if (overlap != null) return overlap;
    }
  }
  return null;
}

Vec2? _collinearOverlapPoint(Vec2 a1, Vec2 a2, Vec2 b1, Vec2 b2) {
  final r = a2 - a1;
  final s = b2 - b1;
  final rLen = r.length;
  final sLen = s.length;
  if (rLen < 1e-6 || sLen < 1e-6) return null;
  final scale = math.max(rLen, sLen);
  if (r.cross(s).abs() > scale * 1e-4) return null;
  // Perpendicular distance from b1 to line (a1, a2).
  if ((b1 - a1).cross(r).abs() / rLen > 1e-3) return null;

  // Project onto dominant axis of r.
  final useX = r.x.abs() >= r.y.abs();
  final aLo = math.min(useX ? a1.x : a1.y, useX ? a2.x : a2.y);
  final aHi = math.max(useX ? a1.x : a1.y, useX ? a2.x : a2.y);
  final bLo = math.min(useX ? b1.x : b1.y, useX ? b2.x : b2.y);
  final bHi = math.max(useX ? b1.x : b1.y, useX ? b2.x : b2.y);
  final lo = math.max(aLo, bLo);
  final hi = math.min(aHi, bHi);
  if (hi - lo > 1e-3) {
    final mid = 0.5 * (lo + hi);
    final t = useX ? (mid - a1.x) / r.x : (mid - a1.y) / r.y;
    return a1 + r * t;
  }
  return null;
}
