import 'polygon_ops.dart';
import 'vec2.dart';

/// Parallel outward seam-allowance offset for polylines and closed polygons.
///
/// Positive [distance] offsets to the **right** of a CCW closed polygon
/// (i.e., **outward**). When passing per-edge distances, edge `i` connects
/// `points[i] -> points[(i + 1) % n]`.
List<Vec2> offsetClosedPolygon(
  List<Vec2> points, {
  double? uniformDistance,
  List<double>? perEdgeDistances,
  double miterLimit = 3.0,
  double minSegmentMm = 0.05,
}) {
  assert(
    (uniformDistance != null) ^ (perEdgeDistances != null),
    'Specify exactly one of uniformDistance or perEdgeDistances.',
  );

  // Strip consecutive duplicates and trailing duplicate of first point.
  final clean = <Vec2>[];
  final cleanDistances = <double>[];
  final rawCount = points.length;
  for (var i = 0; i < rawCount; i++) {
    final p = points[i];
    final d = uniformDistance ?? perEdgeDistances![i];
    if (clean.isEmpty || clean.last.distanceTo(p) >= minSegmentMm) {
      clean.add(p);
      cleanDistances.add(d);
    }
  }
  if (clean.length > 2 && clean.first.distanceTo(clean.last) < minSegmentMm) {
    clean.removeLast();
    cleanDistances.removeLast();
  }
  final n = clean.length;
  if (n < 3) return List<Vec2>.of(clean);

  // Ensure CCW winding so right-hand normal points strictly outward.
  final ccw = isCounterClockwise(clean);
  final verts = ccw ? clean : clean.reversed.toList();
  final dists = ccw
      ? cleanDistances
      : [for (var i = 0; i < n; i++) cleanDistances[(n - 2 - i + n) % n]];

  final out = <Vec2>[];
  for (var i = 0; i < n; i++) {
    final prevIdx = (i - 1 + n) % n;
    final nextIdx = (i + 1) % n;

    final pPrev = verts[prevIdx];
    final pCurr = verts[i];
    final pNext = verts[nextIdx];

    final dPrev = dists[prevIdx];
    final dCurr = dists[i];

    final nPrev = (pCurr - pPrev).normalized().perpRight;
    final nCurr = (pNext - pCurr).normalized().perpRight;

    final a1 = pPrev + nPrev * dPrev;
    final a2 = pCurr + nPrev * dPrev;
    final b1 = pCurr + nCurr * dCurr;
    final b2 = pNext + nCurr * dCurr;

    if ((dPrev - 0.0).abs() < 1e-6 && (dCurr - 0.0).abs() < 1e-6) {
      out.add(pCurr);
      continue;
    }

    final hit = lineIntersection(a1, a2, b1, b2);
    final maxAllow =
        (dPrev.abs() > dCurr.abs() ? dPrev.abs() : dCurr.abs()) * miterLimit;
    if (hit != null && hit.distanceTo(pCurr) <= maxAllow) {
      out.add(hit);
    } else {
      // Bevel fallback prevents extreme spikes on sharp acute angles (e.g. V-neck).
      out.add(a2);
      if (a2.distanceTo(b1) >= minSegmentMm) {
        out.add(b1);
      }
    }
  }

  return ccw ? out : out.reversed.toList();
}

/// Offsets an open polyline to its right side (+[distance]) or left (-[distance]).
List<Vec2> offsetOpenPolyline(
  List<Vec2> points,
  double distance, {
  double miterLimit = 3.0,
  double minSegmentMm = 0.05,
}) {
  final clean = <Vec2>[];
  for (final p in points) {
    if (clean.isEmpty || clean.last.distanceTo(p) >= minSegmentMm) {
      clean.add(p);
    }
  }
  final n = clean.length;
  if (n < 2 || distance.abs() < 1e-9) return List<Vec2>.of(clean);

  final out = <Vec2>[];
  final firstNormal = (clean[1] - clean[0]).normalized().perpRight;
  out.add(clean[0] + firstNormal * distance);

  for (var i = 1; i < n - 1; i++) {
    final nPrev = (clean[i] - clean[i - 1]).normalized().perpRight;
    final nCurr = (clean[i + 1] - clean[i]).normalized().perpRight;
    final a1 = clean[i - 1] + nPrev * distance;
    final a2 = clean[i] + nPrev * distance;
    final b1 = clean[i] + nCurr * distance;
    final b2 = clean[i + 1] + nCurr * distance;

    final hit = lineIntersection(a1, a2, b1, b2);
    if (hit != null &&
        hit.distanceTo(clean[i]) <= distance.abs() * miterLimit) {
      out.add(hit);
    } else {
      out.add(a2);
      if (a2.distanceTo(b1) >= minSegmentMm) {
        out.add(b1);
      }
    }
  }

  final lastNormal = (clean[n - 1] - clean[n - 2]).normalized().perpRight;
  out.add(clean[n - 1] + lastNormal * distance);
  return out;
}
