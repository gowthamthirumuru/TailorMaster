import 'dart:math' as math;

import 'package:meta/meta.dart';

/// Immutable 2D vector / point in millimeters (Cartesian: +X right, +Y up).
@immutable
class Vec2 {
  const Vec2(this.x, this.y);

  static const Vec2 zero = Vec2(0, 0);

  final double x;
  final double y;

  Vec2 operator +(Vec2 other) => Vec2(x + other.x, y + other.y);

  Vec2 operator -(Vec2 other) => Vec2(x - other.x, y - other.y);

  Vec2 operator -() => Vec2(-x, -y);

  Vec2 operator *(double scalar) => Vec2(x * scalar, y * scalar);

  Vec2 operator /(double scalar) => Vec2(x / scalar, y / scalar);

  double dot(Vec2 other) => x * other.x + y * other.y;

  /// 2D scalar cross product (z-component of 3D cross product).
  double cross(Vec2 other) => x * other.y - y * other.x;

  double get lengthSquared => x * x + y * y;

  double get length => math.sqrt(lengthSquared);

  double distanceTo(Vec2 other) => (this - other).length;

  double distanceSquaredTo(Vec2 other) => (this - other).lengthSquared;

  bool get isFinite => x.isFinite && y.isFinite;

  /// Unit vector in the same direction, or [Vec2.zero] when degenerate.
  Vec2 normalized({double epsilon = 1e-12}) {
    final len = length;
    if (len <= epsilon || !len.isFinite) return Vec2.zero;
    return Vec2(x / len, y / len);
  }

  /// Perpendicular rotated +90° (counter-clockwise / left of travel).
  Vec2 get perpLeft => Vec2(-y, x);

  /// Perpendicular rotated -90° (clockwise / right of travel).
  Vec2 get perpRight => Vec2(y, -x);

  Vec2 lerp(Vec2 other, double t) =>
      Vec2(x + (other.x - x) * t, y + (other.y - y) * t);

  Vec2 rotate(double radians) {
    final c = math.cos(radians);
    final s = math.sin(radians);
    return Vec2(x * c - y * s, x * s + y * c);
  }

  Vec2 rotateAround(Vec2 pivot, double radians) =>
      pivot + (this - pivot).rotate(radians);

  Vec2 mirrorX(double axisX) => Vec2(2 * axisX - x, y);

  Vec2 mirrorY(double axisY) => Vec2(x, 2 * axisY - y);

  bool approxEquals(Vec2 other, {double tolerance = 1e-6}) =>
      distanceTo(other) <= tolerance;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Vec2 &&
          runtimeType == other.runtimeType &&
          x == other.x &&
          y == other.y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'Vec2(${x.toStringAsFixed(3)}, ${y.toStringAsFixed(3)})';
}
