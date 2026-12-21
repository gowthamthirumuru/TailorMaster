import 'dart:math' as math;

import '../ir/contour_path.dart';
import '../math/tailor_fractions.dart';
import '../math/units.dart';
import '../math/vec2.dart';
import 'marking_models.dart';

/// Reference edge orientation used to measure perpendicular ruler offsets
/// when plotting curved seams with chalk and a measuring tape.
enum ReferenceAxis {
  /// Horizontal reference line (e.g. Top Shoulder line or Bicep baseline):
  /// `along` = horizontal distance from [origin], `offset` = vertical drop/rise.
  horizontal,

  /// Vertical reference line (e.g. Fold edge or vertical seam axis):
  /// `along` = vertical distance from [origin], `offset` = horizontal left/right.
  vertical,
}

/// Flattens a contiguous list of [PathSegment]s into a fine polyline
/// without duplicating shared join vertices.
List<Vec2> flattenSegments(
  List<PathSegment> segments, {
  double maxErrorMm = 0.25,
}) {
  if (segments.isEmpty) return const [];
  final out = <Vec2>[segments.first.start];
  for (final seg in segments) {
    final pts = seg.flatten(maxErrorMm: maxErrorMm);
    for (final p in pts) {
      if (p.distanceTo(out.last) > 1e-4) {
        out.add(p);
      }
    }
  }
  return out;
}

/// Returns cumulative arc length at every vertex in [polyline].
List<double> cumulativeArcLengths(List<Vec2> polyline) {
  if (polyline.isEmpty) return const [];
  final out = List<double>.filled(polyline.length, 0.0);
  for (var i = 1; i < polyline.length; i++) {
    out[i] = out[i - 1] + polyline[i].distanceTo(polyline[i - 1]);
  }
  return out;
}

/// Returns the total arc length of [segments].
double sumSegmentLengths(List<PathSegment> segments) =>
    segments.fold(0.0, (sum, s) => sum + s.arcLength());

/// Builds a clean open [ContourPath] from contiguous [segments].
ContourPath? pathFromSegments(
  List<PathSegment> segments, {
  String id = 'marking_subpath',
}) {
  if (segments.isEmpty) return null;
  return ContourPath(id: id, isClosed: false, segments: segments);
}

/// Samples exact, tape-measure-ready [CurvePlotPoint]s directly from a drafted
/// polyline curve relative to a straight reference axis starting at [refOrigin].
///
/// Guarantees:
/// - True sharp corners (`Δθ > 28°` on Square, Sweetheart, Matka, Pan, Pentagon,
///   Glass, Keyhole) are preserved and flagged with `isCornerVertex: true`.
/// - Adaptive refinement inserts max-error midpoints until polyline deviation
///   from the true curve is `<= precision.maxErrorMm` (capped at `precision.maxDots`).
List<CurvePlotPoint> sampleCurvePlotPoints({
  required String idPrefix,
  required List<Vec2> polyline,
  required Vec2 refOrigin,
  required ReferenceAxis axis,
  required String refAxisLabel,
  required String alongDirWord,
  required String offsetPosWord,
  required String offsetNegWord,
  required DisplayUnit unit,
  bool useFractions = false,
  MarkingPrecision precision = MarkingPrecision.standard,
  int? fixedInteriorCount,
  String tagPrefix = '',
  bool isSecondary = false,
  bool includeEndpoints = false,
}) {
  if (polyline.length < 2) return const [];
  // If the "curve" is a pure straight edge (e.g. V-Neck), subdivide into
  // evenly spaced straight-ruler guide points so users get exact marks.
  if (polyline.length == 2) {
    final p0 = polyline.first;
    final p1 = polyline.last;
    polyline = [
      p0,
      p0.lerp(p1, 0.25),
      p0.lerp(p1, 0.50),
      p0.lerp(p1, 0.75),
      p1,
    ];
  }
  final cumLen = cumulativeArcLengths(polyline);
  final totalLen = cumLen.last;
  if (totalLen < 2.0) return const [];

  final targetInterior = fixedInteriorCount ?? precision.interiorDots;
  final selectedIdx = <int>{};
  if (includeEndpoints) {
    selectedIdx.add(0);
    selectedIdx.add(polyline.length - 1);
  }

  // 1) Detect true sharp corners (Δθ > 28°) so designer necks keep every vertex.
  final cornerIndices = <int>[];
  for (var i = 1; i < polyline.length - 1; i++) {
    final prev = polyline[i] - polyline[i - 1];
    final next = polyline[i + 1] - polyline[i];
    if (prev.length < 0.8 || next.length < 0.8) continue;
    final cosA = (prev.normalized().dot(next.normalized())).clamp(-1.0, 1.0);
    final angleDeg = math.acos(cosA) * (180.0 / math.pi);
    if (angleDeg > 28.0) {
      cornerIndices.add(i);
    }
  }
  // Keep up to 3 most prominent corners well separated along the arc.
  for (final ci in cornerIndices) {
    if (selectedIdx.length >= precision.maxDots - 2) break;
    final farEnough = selectedIdx.every(
      (existing) => (cumLen[existing] - cumLen[ci]).abs() > totalLen * 0.10,
    );
    if (farEnough) selectedIdx.add(ci);
  }

  // 2) Add evenly spaced arc-length stations.
  for (var k = 1; k <= targetInterior; k++) {
    final targetS = totalLen * (k / (targetInterior + 1));
    final idx = _nearestArcIndex(cumLen, targetS);
    final farEnough = selectedIdx.every(
      (existing) => (cumLen[existing] - cumLen[idx]).abs() > totalLen * 0.08,
    );
    if (farEnough && idx > 0 && idx < polyline.length - 1) {
      selectedIdx.add(idx);
    }
  }

  // 3) Adaptive error refinement: ensure polyline through plotted dots stays
  // within `precision.maxErrorMm` of the true curve (up to `precision.maxDots`).
  final maxAllowed = math.max(precision.maxDots, selectedIdx.length);
  for (var pass = 0; pass < 4; pass++) {
    if (selectedIdx.length >= maxAllowed) break;
    final ordered = <int>{0, ...selectedIdx, polyline.length - 1}.toList()
      ..sort();
    var worstErr = 0.0;
    var worstIdx = -1;
    for (var s = 0; s < ordered.length - 1; s++) {
      final aIdx = ordered[s];
      final bIdx = ordered[s + 1];
      if (bIdx - aIdx < 2) continue;
      final aPt = polyline[aIdx];
      final bPt = polyline[bIdx];
      for (var i = aIdx + 1; i < bIdx; i++) {
        final d = _pointToSegmentDistance(polyline[i], aPt, bPt);
        if (d > worstErr) {
          worstErr = d;
          worstIdx = i;
        }
      }
    }
    if (worstErr <= precision.maxErrorMm || worstIdx < 0) break;
    selectedIdx.add(worstIdx);
  }

  final cornerSet = cornerIndices.toSet();
  final finalIndices = selectedIdx.toList()..sort();
  String fmt(double mm) =>
      formatDisplayMeasurement(mm, unit, useFractions: useFractions);

  final out = <CurvePlotPoint>[];
  for (var n = 0; n < finalIndices.length; n++) {
    final idx = finalIndices[n];
    final pt = polyline[idx];
    final isCorner = cornerSet.contains(idx);

    late final double alongSigned;
    late final double offsetSigned;
    late final Vec2 alongEnd;
    late final Vec2 leaderStart;
    if (axis == ReferenceAxis.horizontal) {
      alongSigned = pt.x - refOrigin.x;
      offsetSigned = pt.y - refOrigin.y;
      alongEnd = Vec2(pt.x, refOrigin.y);
      leaderStart = alongEnd;
    } else {
      alongSigned = pt.y - refOrigin.y;
      offsetSigned = pt.x - refOrigin.x;
      alongEnd = Vec2(refOrigin.x, pt.y);
      leaderStart = alongEnd;
    }

    final alongAbs = alongSigned.abs();
    final offsetAbs = offsetSigned.abs();
    final offsetDir = offsetSigned >= 0 ? offsetPosWord : offsetNegWord;
    final numTag = tagPrefix.isEmpty ? '${n + 1}' : '$tagPrefix${n + 1}';

    out.add(
      CurvePlotPoint(
        id: '$idPrefix:dot${n + 1}',
        index: n + 1,
        position: pt,
        refAxisLabel: refAxisLabel,
        alongLabel: '$alongDirWord ${fmt(alongAbs)}',
        offsetLabel: offsetAbs < 0.8
            ? 'On line'
            : '$offsetDir ${fmt(offsetAbs)}',
        alongDistanceMm: alongAbs,
        offsetDistanceMm: offsetAbs,
        alongStart: refOrigin,
        alongEnd: alongEnd,
        leaderStart: leaderStart,
        leaderEnd: pt,
        tag: numTag,
        isCornerVertex: isCorner,
        isSecondary: isSecondary,
      ),
    );
  }
  return out;
}

/// Computes the exact intersection between the ray `corner + t * dir (t > 0)`
/// and the closest segment of [polyline] (used for true 45° armhole & neck
/// corner diagonal ticks instead of guessed `1.0"` constants!).
DiagonalGuide? findDiagonalCurveHit({
  required Vec2 corner,
  required String cornerLabel,
  required Vec2 rayDirection,
  required List<Vec2> polyline,
  double maxDistanceMm = 120.0,
}) {
  if (polyline.length < 2 || rayDirection.length < 1e-6) return null;
  final dir = rayDirection.normalized();

  var bestT = double.infinity;
  Vec2? bestPt;

  for (var i = 0; i < polyline.length - 1; i++) {
    final p = polyline[i];
    final q = polyline[i + 1];
    final seg = q - p;
    final denom = dir.cross(seg);
    if (denom.abs() < 1e-9) continue;
    final qp = p - corner;
    final t = qp.cross(seg) / denom;
    final u = qp.cross(dir) / denom;
    if (t > 1.5 && t <= maxDistanceMm && u >= -1e-4 && u <= 1.0001) {
      if (t < bestT) {
        bestT = t;
        bestPt = corner + dir * t;
      }
    }
  }

  if (bestPt == null || !bestT.isFinite) return null;
  return DiagonalGuide(
    corner: corner,
    cornerLabel: cornerLabel,
    curvePoint: bestPt,
    distanceMm: bestT,
  );
}

/// Measures max perpendicular distance between [polyline] and the piecewise
/// polyline formed by connecting [dots] (plus curve endpoints).
/// Used directly by automated accuracy tests.
double maxCurvePlotErrorMm(List<Vec2> polyline, List<CurvePlotPoint> dots) {
  if (polyline.length < 2) return 0.0;
  final keyPts = <Vec2>[
    polyline.first,
    for (final d in dots) d.position,
    polyline.last,
  ];
  var maxErr = 0.0;
  for (final p in polyline) {
    var best = double.infinity;
    for (var i = 0; i < keyPts.length - 1; i++) {
      final d = _pointToSegmentDistance(p, keyPts[i], keyPts[i + 1]);
      if (d < best) best = d;
    }
    if (best > maxErr) maxErr = best;
  }
  return maxErr;
}

int _nearestArcIndex(List<double> cumLen, double target) {
  var bestIdx = 0;
  var bestDiff = double.infinity;
  for (var i = 0; i < cumLen.length; i++) {
    final diff = (cumLen[i] - target).abs();
    if (diff < bestDiff) {
      bestDiff = diff;
      bestIdx = i;
    }
  }
  return bestIdx;
}

double _pointToSegmentDistance(Vec2 pt, Vec2 a, Vec2 b) {
  final ab = b - a;
  final lenSq = ab.x * ab.x + ab.y * ab.y;
  if (lenSq < 1e-9) return pt.distanceTo(a);
  final t = (((pt.x - a.x) * ab.x + (pt.y - a.y) * ab.y) / lenSq).clamp(
    0.0,
    1.0,
  );
  return pt.distanceTo(Vec2(a.x + ab.x * t, a.y + ab.y * t));
}
