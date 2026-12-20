import 'dart:math' as math;

import 'vec2.dart';

/// Numerical root finder using bisection over `[min, max]`.
///
/// Assumes [evaluate] is monotonic across the bracket. Clamps cleanly to the
/// closest endpoint if [target] falls outside `[evaluate(min), evaluate(max)]`.
double solveMonotonicBisection({
  required double min,
  required double max,
  required double target,
  required double Function(double x) evaluate,
  double tolerance = 0.05,
  int maxIterations = 32,
}) {
  if (!min.isFinite || !max.isFinite || !target.isFinite) {
    throw ArgumentError('Bisection inputs must be finite.');
  }
  final vMin = evaluate(min);
  final vMax = evaluate(max);
  if (!vMin.isFinite || !vMax.isFinite) {
    return 0.5 * (min + max);
  }
  final increasing = vMax >= vMin;

  if (increasing) {
    if (target <= vMin) return min;
    if (target >= vMax) return max;
  } else {
    if (target >= vMin) return min;
    if (target <= vMax) return max;
  }

  var lo = min;
  var hi = max;
  for (var i = 0; i < maxIterations; i++) {
    final mid = 0.5 * (lo + hi);
    final val = evaluate(mid);
    if ((val - target).abs() <= tolerance) return mid;
    final goRight = increasing ? val < target : val > target;
    if (goRight) {
      lo = mid;
    } else {
      hi = mid;
    }
  }
  return 0.5 * (lo + hi);
}

/// Computes the outward "roof peak" point for a trued dart folded closed.
///
/// Mirrors physical paper drafting: reflect the midpoint between [legStart]
/// and [legEnd] across the chord connecting the seam edges flanking the dart
/// so closing the dart produces a smooth continuous outer seam line (no dip!).
Vec2 computeDartFoldPeak({
  required Vec2 apex,
  required Vec2 legStart,
  required Vec2 legEnd,
  required Vec2 edgeBefore,
  required Vec2 edgeAfter,
}) {
  final mid = legStart.lerp(legEnd, 0.5);
  final outward = (mid - apex).normalized();
  final chordMid = edgeBefore.lerp(edgeAfter, 0.5);
  final legLen = legStart.distanceTo(apex);
  // Compute perpendicular fold projection height above the chord line.
  final signedOffset = (mid - chordMid).dot(outward);
  final peakLift = math.max(0.0, signedOffset.abs() * 0.5);
  final baseOffset = math.min(peakLift, legLen * 0.2);
  return mid + outward * baseOffset;
}
