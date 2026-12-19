import 'dart:math' as math;

import 'package:pattern_core/pattern_core.dart';
import 'package:test/test.dart';

void main() {
  group('Vec2', () {
    test('supports core arithmetic, rotation, and mirror', () {
      const a = Vec2(3, 4);
      const b = Vec2(1, -2);
      expect(a + b, const Vec2(4, 2));
      expect(a - b, const Vec2(2, 6));
      expect(a.length, closeTo(5.0, 1e-9));
      expect(a.dot(b), -5.0);
      expect(a.cross(b), -10.0);
      expect(a.normalized().length, closeTo(1.0, 1e-9));
      expect(
        const Vec2(1, 0).rotate(math.pi / 2).approxEquals(const Vec2(0, 1)),
        isTrue,
      );
      expect(const Vec2(2, 5).mirrorX(0), const Vec2(-2, 5));
    });
  });

  group('CubicBezier', () {
    // Classic circular quadrant approximation constant k = 4*(sqrt(2)-1)/3
    const k = 0.5522847498307936;
    const r = 100.0;
    const quarterCircle = CubicBezier(
      Vec2(r, 0),
      Vec2(r, r * k),
      Vec2(r * k, r),
      Vec2(0, r),
    );

    test('arcLength matches quarter circle within 0.05 mm', () {
      const expected = 0.5 * math.pi * r;
      expect(quarterCircle.arcLength(subdivisions: 8), closeTo(expected, 0.05));
    });

    test('De Casteljau split preserves endpoints and total length', () {
      final (left, right) = quarterCircle.splitAt(0.37);
      expect(left.p0, quarterCircle.p0);
      expect(right.p3, quarterCircle.p3);
      expect(left.p3.approxEquals(right.p0, tolerance: 1e-9), isTrue);
      expect(
        left.arcLength() + right.arcLength(),
        closeTo(quarterCircle.arcLength(), 1e-3),
      );
    });

    test('parameterAtLength finds midpoint t=0.5 on symmetric arc', () {
      final halfLen = quarterCircle.arcLength() / 2.0;
      final t = quarterCircle.parameterAtLength(halfLen);
      expect(t, closeTo(0.5, 1e-3));
    });

    test('flatten stays within requested chord deviation', () {
      final pts = quarterCircle.flatten(maxErrorMm: 0.1);
      expect(pts.first, quarterCircle.p0);
      expect(pts.last, quarterCircle.p3);
      expect(pts.length, greaterThan(4));
      // Every flattened vertex lies very close to true circle radius r.
      for (final p in pts) {
        expect(p.length, closeTo(r, 0.3));
      }
    });
  });

  group('polygon_ops', () {
    const rect = [Vec2(0, 0), Vec2(100, 0), Vec2(100, 50), Vec2(0, 50)];

    test('computes signed area, winding, centroid, and containment', () {
      expect(signedArea(rect), closeTo(5000.0, 1e-6));
      expect(isCounterClockwise(rect), isTrue);
      expect(polygonCentroid(rect).approxEquals(const Vec2(50, 25)), isTrue);
      expect(pointInPolygon(const Vec2(20, 20), rect), isTrue);
      expect(pointInPolygon(const Vec2(120, 20), rect), isFalse);
    });

    test('detects bowtie self-intersection and accepts simple polygon', () {
      const bowtie = [Vec2(0, 0), Vec2(100, 100), Vec2(100, 0), Vec2(0, 100)];
      expect(findFirstSelfIntersection(rect), isNull);
      expect(findFirstSelfIntersection(bowtie), isNotNull);
    });
  });

  group('offset_curve', () {
    test('offsets CCW rectangle outward by uniform seam allowance', () {
      const rect = [Vec2(0, 0), Vec2(100, 0), Vec2(100, 50), Vec2(0, 50)];
      final out = offsetClosedPolygon(rect, uniformDistance: 10.0);
      final box = BoundingBox.fromPoints(out);
      expect(box.minX, closeTo(-10, 1e-6));
      expect(box.minY, closeTo(-10, 1e-6));
      expect(box.maxX, closeTo(110, 1e-6));
      expect(box.maxY, closeTo(60, 1e-6));
    });

    test('supports non-uniform per-edge blouse seam allowances (CCW & CW)', () {
      // Bottom=12.7mm, Right(side)=50.8mm, Top(shoulder)=12.7mm, Left(fold)=0mm
      const ccw = [Vec2(0, 0), Vec2(200, 0), Vec2(200, 300), Vec2(0, 300)];
      const distsCcw = [12.7, 50.8, 12.7, 0.0];
      final outCcw = offsetClosedPolygon(ccw, perEdgeDistances: distsCcw);
      final boxCcw = BoundingBox.fromPoints(outCcw);
      expect(boxCcw.minX, closeTo(0.0, 1e-6));
      expect(boxCcw.maxX, closeTo(250.8, 1e-6));
      expect(boxCcw.minY, closeTo(-12.7, 1e-6));
      expect(boxCcw.maxY, closeTo(312.7, 1e-6));

      // Same rectangle reversed to CW with matching edge distances.
      const cw = [Vec2(0, 300), Vec2(200, 300), Vec2(200, 0), Vec2(0, 0)];
      const distsCw = [12.7, 50.8, 12.7, 0.0];
      final outCw = offsetClosedPolygon(cw, perEdgeDistances: distsCw);
      final boxCw = BoundingBox.fromPoints(outCw);
      expect(boxCw.minX, closeTo(0.0, 1e-6));
      expect(boxCw.maxX, closeTo(250.8, 1e-6));
      expect(boxCw.minY, closeTo(-12.7, 1e-6));
      expect(boxCw.maxY, closeTo(312.7, 1e-6));
    });

    test('offsets open polyline without exploding sharp corners', () {
      const poly = [Vec2(0, 0), Vec2(50, 0), Vec2(50, 50)];
      final out = offsetOpenPolyline(poly, 10.0);
      expect(out.length, 3);
      expect(out.first.approxEquals(const Vec2(0, -10)), isTrue);
      expect(out.last.approxEquals(const Vec2(60, 50)), isTrue);
    });
  });

  group('solvers', () {
    test('solveMonotonicBisection converges tightly', () {
      final root = solveMonotonicBisection(
        min: 0,
        max: 10,
        target: 49.0,
        evaluate: (x) => x * x,
        tolerance: 1e-5,
      );
      expect(root, closeTo(7.0, 1e-4));
    });

    test('computeDartFoldPeak lifts peak outward along dart centerline', () {
      final peak = computeDartFoldPeak(
        apex: const Vec2(100, 100),
        legStart: const Vec2(75, 0),
        legEnd: const Vec2(125, 0),
        edgeBefore: const Vec2(0, 10),
        edgeAfter: const Vec2(200, 10),
      );
      expect(peak.x, closeTo(100, 1e-6));
      expect(peak.y, lessThan(0.0));
    });
  });

  group('Homography3x3', () {
    test('recovers exact skewed quad projection and inverse', () {
      const src = [Vec2(0, 0), Vec2(200, 0), Vec2(200, 150), Vec2(0, 150)];
      const dst = [
        Vec2(120, 80),
        Vec2(940, 110),
        Vec2(1020, 720),
        Vec2(60, 690),
      ];

      final h = Homography3x3.fromFourPoints(src, dst);
      final hInv = h.inverse();
      for (var i = 0; i < 4; i++) {
        expect(
          h.transform(src[i]).approxEquals(dst[i], tolerance: 1e-5),
          isTrue,
        );
        expect(
          hInv.transform(dst[i]).approxEquals(src[i], tolerance: 1e-5),
          isTrue,
        );
      }

      // 4x4 column-major export for Flutter Matrix4 has length 16.
      final mat4 = h.toColumnMajor4x4();
      expect(mat4.length, 16);
      expect(mat4[15], closeTo(1.0, 1e-9));
    });

    test('throws on collinear degenerate calibration points', () {
      const bad = [Vec2(0, 0), Vec2(10, 0), Vec2(20, 0), Vec2(30, 0)];
      const dst = [Vec2(0, 0), Vec2(100, 0), Vec2(100, 100), Vec2(0, 100)];
      expect(() => Homography3x3.fromFourPoints(bad, dst), throwsArgumentError);
    });
  });
}
