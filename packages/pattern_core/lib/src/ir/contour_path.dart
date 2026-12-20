import 'package:meta/meta.dart';

import '../math/cubic_bezier.dart';
import '../math/polygon_ops.dart';
import '../math/vec2.dart';

/// Semantic CAD layers aligned with **ASTM D6673 / DXF-AAMA** standards.
enum PatternLayer {
  /// ASTM Layer 1: Closed outer cut perimeter (+ piece title text).
  cut(astmLayer: 1, name: 'CUT'),

  /// ASTM Layer 4: Alignment V-notches and slit-notches.
  notch(astmLayer: 4, name: 'NOTCH'),

  /// ASTM Layer 7: Grainline / 45° bias arrow.
  grain(astmLayer: 7, name: 'GRAIN'),

  /// ASTM Layer 8: Internal reference lines (fold lines, darts, pleats).
  internal(astmLayer: 8, name: 'INTERNAL'),

  /// ASTM Layer 11: Internal closed cutouts (pot necks, backdrops).
  cutout(astmLayer: 11, name: 'CUTOUT'),

  /// ASTM Layer 13: Drill holes / bust apex punch marks.
  drill(astmLayer: 13, name: 'DRILL'),

  /// ASTM Layer 14: True net stitching / seam line.
  stitch(astmLayer: 14, name: 'STITCH'),

  /// Non-ASTM helper layers for UI / Marking Guide / PDF rendering.
  fold(astmLayer: 8, name: 'FOLD'),
  dart(astmLayer: 8, name: 'DART'),
  text(astmLayer: 1, name: 'TEXT'),
  dimension(astmLayer: 8, name: 'DIM');

  const PatternLayer({required this.astmLayer, required this.name});

  /// Official ASTM D6673 numeric layer ID for DXF interoperability.
  final int astmLayer;

  /// Human-readable layer name used in SVG groups & UI layer toggles.
  final String name;
}

/// Sealed geometric primitive inside a [ContourPath].
@immutable
sealed class PathSegment {
  const PathSegment();

  Vec2 get start;
  Vec2 get end;
  bool get isFinite;

  double arcLength();
  List<Vec2> flatten({double maxErrorMm = 0.1});
  PathSegment translated(Vec2 delta);
  PathSegment rotated(double radians, {Vec2 pivot = Vec2.zero});
  PathSegment mirroredX(double axisX);
  PathSegment reversed();
}

@immutable
class LineSegment extends PathSegment {
  const LineSegment(this.start, this.end);

  @override
  final Vec2 start;

  @override
  final Vec2 end;

  @override
  bool get isFinite => start.isFinite && end.isFinite;

  @override
  double arcLength() => start.distanceTo(end);

  @override
  List<Vec2> flatten({double maxErrorMm = 0.1}) => [start, end];

  @override
  LineSegment translated(Vec2 delta) => LineSegment(start + delta, end + delta);

  @override
  LineSegment rotated(double radians, {Vec2 pivot = Vec2.zero}) => LineSegment(
    start.rotateAround(pivot, radians),
    end.rotateAround(pivot, radians),
  );

  @override
  LineSegment mirroredX(double axisX) =>
      LineSegment(start.mirrorX(axisX), end.mirrorX(axisX));

  @override
  LineSegment reversed() => LineSegment(end, start);
}

@immutable
class CubicSegment extends PathSegment {
  const CubicSegment(this.curve);

  final CubicBezier curve;

  @override
  Vec2 get start => curve.p0;

  @override
  Vec2 get end => curve.p3;

  @override
  bool get isFinite => curve.isFinite;

  @override
  double arcLength() => curve.arcLength();

  @override
  List<Vec2> flatten({double maxErrorMm = 0.1}) =>
      curve.flatten(maxErrorMm: maxErrorMm);

  @override
  CubicSegment translated(Vec2 delta) => CubicSegment(curve.translated(delta));

  @override
  CubicSegment rotated(double radians, {Vec2 pivot = Vec2.zero}) =>
      CubicSegment(curve.rotated(radians, pivot: pivot));

  @override
  CubicSegment mirroredX(double axisX) => CubicSegment(curve.mirroredX(axisX));

  @override
  CubicSegment reversed() => CubicSegment(curve.reversed());
}

/// Ordered sequence of line and cubic Bézier segments (in millimeters).
@immutable
class ContourPath {
  const ContourPath({required this.segments, this.isClosed = false, this.id});

  /// Builds a polyline contour from raw vertices.
  factory ContourPath.fromPoints(
    List<Vec2> points, {
    bool isClosed = false,
    String? id,
  }) {
    final segs = <PathSegment>[];
    for (var i = 0; i < points.length - 1; i++) {
      if (points[i].distanceTo(points[i + 1]) > 1e-9) {
        segs.add(LineSegment(points[i], points[i + 1]));
      }
    }
    if (isClosed &&
        points.length >= 2 &&
        points.last.distanceTo(points.first) > 1e-6) {
      segs.add(LineSegment(points.last, points.first));
    }
    return ContourPath(segments: segs, isClosed: isClosed, id: id);
  }

  final String? id;
  final List<PathSegment> segments;
  final bool isClosed;

  bool get isEmpty => segments.isEmpty;

  bool get isFinite => segments.every((s) => s.isFinite);

  Vec2 get start => segments.first.start;

  Vec2 get end => segments.last.end;

  /// Exact combined arc length across all line and cubic segments.
  double arcLength() => segments.fold(0.0, (sum, seg) => sum + seg.arcLength());

  /// Largest discontinuity gap between consecutive segments (mm).
  double maxInternalGapMm() {
    var maxGap = 0.0;
    for (var i = 0; i < segments.length - 1; i++) {
      final gap = segments[i].end.distanceTo(segments[i + 1].start);
      if (gap > maxGap) maxGap = gap;
    }
    return maxGap;
  }

  /// True when any consecutive segment pair fails to meet within [toleranceMm].
  bool hasInternalGaps({double toleranceMm = 0.1}) =>
      maxInternalGapMm() > toleranceMm;

  /// True if endpoints meet AND all consecutive segments connect within [toleranceMm].
  bool isGeometricallyClosed({double toleranceMm = 0.1}) =>
      segments.isNotEmpty &&
      start.distanceTo(end) <= toleranceMm &&
      !hasInternalGaps(toleranceMm: toleranceMm);

  /// Flattens contour to a continuous list of points without silently bridging
  /// disconnected internal gaps.
  List<Vec2> flatten({double maxErrorMm = 0.1}) {
    if (segments.isEmpty) return const [];
    final pts = <Vec2>[];
    for (final seg in segments) {
      final local = seg.flatten(maxErrorMm: maxErrorMm);
      if (pts.isEmpty) {
        pts.addAll(local);
      } else if (local.isNotEmpty && pts.last.distanceTo(local.first) <= 0.05) {
        pts.addAll(local.skip(1));
      } else {
        // Preserve discontinuity so validators/exporters do not mask a gap.
        pts.addAll(local);
      }
    }
    return pts;
  }

  double signedArea({double maxErrorMm = 0.25}) {
    final pts = flatten(maxErrorMm: maxErrorMm);
    return pts.length >= 3 ? _area(pts) : 0.0;
  }

  static double _area(List<Vec2> pts) {
    var sum = 0.0;
    for (var i = 0; i < pts.length; i++) {
      sum += pts[i].cross(pts[(i + 1) % pts.length]);
    }
    return 0.5 * sum;
  }

  BoundingBox boundingBox({double maxErrorMm = 0.25}) =>
      BoundingBox.fromPoints(flatten(maxErrorMm: maxErrorMm));

  ContourPath translated(Vec2 delta) => ContourPath(
    id: id,
    isClosed: isClosed,
    segments: segments.map((s) => s.translated(delta)).toList(growable: false),
  );

  ContourPath rotated(double radians, {Vec2 pivot = Vec2.zero}) => ContourPath(
    id: id,
    isClosed: isClosed,
    segments: segments
        .map((s) => s.rotated(radians, pivot: pivot))
        .toList(growable: false),
  );

  ContourPath mirroredX(double axisX) => ContourPath(
    id: id,
    isClosed: isClosed,
    segments: segments.map((s) => s.mirroredX(axisX)).toList(growable: false),
  );
}
