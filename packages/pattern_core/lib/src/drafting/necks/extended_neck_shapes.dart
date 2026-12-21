import 'dart:math' as math;

import '../../ir/contour_path.dart';
import '../../math/cubic_bezier.dart';
import '../../math/vec2.dart';
import '../blouse/blouse_inputs.dart';

/// Builds parametric contour segments for the 34 extended necklines
/// (`Pot 1..6`, `3-Point Curve`, `Scalloped`, `Temple Gopuram`, `Lotus Petal`,
/// `Hexagon/Diamond`, `Trapezoid`, `Inverted V`, `Cowl`, `Kite Arch`, etc.).
///
/// Every curve travels strictly from [start] `(centerX, bottomY)` upward to
/// [end] `(neckTopX, topY)` with `x ∈ [centerX, maxX]` and `y ∈ [bottomY, topY]`
/// guaranteeing closed, non-self-intersecting contours on all body sizes.
List<PathSegment> buildExtendedNeckSegments({
  required BasicNeckStyle style,
  required double centerX,
  required double bottomY,
  required double neckTopX,
  required double topY,
  required double span,
  required double maxX,
}) {
  final start = Vec2(centerX, bottomY);
  final end = Vec2(neckTopX, topY);
  final depth = math.max(1.0, topY - bottomY);
  final neckW = math.max(1.0, neckTopX - centerX);
  final cx = centerX;
  double clampX(double x) => x.clamp(cx, maxX).toDouble();
  double yAt(double t) => bottomY + depth * t;

  return switch (style) {
    // --- Classic extensions (3) ---
    BasicNeckStyle.wideU => [
      CubicSegment(
        CubicBezier(
          start,
          Vec2(clampX(cx + span * 0.94), bottomY),
          Vec2(maxX, yAt(0.28)),
          Vec2(clampX(neckTopX + (maxX - neckTopX) * 0.2), yAt(0.62)),
        ),
      ),
      LineSegment(
        Vec2(clampX(neckTopX + (maxX - neckTopX) * 0.2), yAt(0.62)),
        end,
      ),
    ],
    BasicNeckStyle.scoop => [
      CubicSegment(
        CubicBezier(
          start,
          Vec2(clampX(cx + span * 0.78), bottomY),
          Vec2(clampX(cx + span * 0.96), yAt(0.38)),
          end,
        ),
      ),
    ],
    BasicNeckStyle.jewelCrew => [
      CubicSegment(
        CubicBezier(
          start,
          Vec2(clampX(cx + neckW * 0.68), bottomY),
          Vec2(neckTopX, yAt(0.34)),
          end,
        ),
      ),
    ],

    // --- Square & Angular extensions (4) ---
    BasicNeckStyle.wideSquare => [
      LineSegment(start, Vec2(maxX, bottomY)),
      LineSegment(Vec2(maxX, bottomY), Vec2(maxX, yAt(0.55))),
      LineSegment(Vec2(maxX, yAt(0.55)), end),
    ],
    BasicNeckStyle.hexagonDiamond => [
      LineSegment(start, Vec2(clampX(cx + neckW * 0.45), bottomY)),
      LineSegment(
        Vec2(clampX(cx + neckW * 0.45), bottomY),
        Vec2(maxX, yAt(0.45)),
      ),
      LineSegment(Vec2(maxX, yAt(0.45)), end),
    ],
    BasicNeckStyle.trapezoid => [
      LineSegment(start, Vec2(clampX(cx + neckW * 0.56), bottomY)),
      LineSegment(Vec2(clampX(cx + neckW * 0.56), bottomY), end),
    ],
    BasicNeckStyle.invertedV => [
      LineSegment(start, Vec2(clampX(cx + neckW * 0.72), bottomY)),
      LineSegment(Vec2(clampX(cx + neckW * 0.72), bottomY), end),
    ],

    // --- Sweetheart & Romantic extensions (5) ---
    BasicNeckStyle.deepSweetheart => [
      CubicSegment(
        CubicBezier(
          start,
          Vec2(clampX(cx + span * 0.40), yAt(0.30)),
          Vec2(clampX(cx + span * 0.96), yAt(0.24)),
          Vec2(clampX(neckTopX + (maxX - neckTopX) * 0.16), yAt(0.52)),
        ),
      ),
      LineSegment(
        Vec2(clampX(neckTopX + (maxX - neckTopX) * 0.16), yAt(0.52)),
        end,
      ),
    ],
    BasicNeckStyle.threePointCurve => [
      CubicSegment(
        CubicBezier(
          start,
          Vec2(clampX(cx + neckW * 0.45), yAt(0.02)),
          Vec2(clampX(cx + neckW * 0.68), yAt(0.22)),
          Vec2(clampX(cx + span * 0.90), yAt(0.36)),
        ),
      ),
      LineSegment(Vec2(clampX(cx + span * 0.90), yAt(0.36)), end),
    ],
    BasicNeckStyle.plungeV => [
      CubicSegment(
        CubicBezier(
          start,
          Vec2(clampX(cx + neckW * 0.18), yAt(0.24)),
          Vec2(clampX(neckTopX - neckW * 0.14), yAt(0.72)),
          end,
        ),
      ),
    ],
    BasicNeckStyle.scallopedRound => _buildScallopedArc(
      start: start,
      end: end,
      cx: cx,
      span: span,
      maxX: maxX,
      bottomY: bottomY,
      depth: depth,
      lobes: 4,
      waveAmp: math.min(9.0, neckW * 0.11),
      sweetheartBias: 0.0,
    ),
    BasicNeckStyle.scallopedSweetheart => _buildScallopedArc(
      start: start,
      end: end,
      cx: cx,
      span: span,
      maxX: maxX,
      bottomY: bottomY,
      depth: depth,
      lobes: 4,
      waveAmp: math.min(9.0, neckW * 0.10),
      sweetheartBias: 0.18,
    ),

    // --- Pot / Matka / Pitcher Series (7: classic + Pot 1..6) ---
    BasicNeckStyle.potClassic => _potCurve(
      start: start, end: end, cx: cx, bottomY: bottomY, depth: depth,
      neckW: neckW, bellyX: maxX, baseFlatRatio: 0.25, pinchRatio: 0.80,
    ),
    BasicNeckStyle.potTearPoint => _potCurve(
      start: start, end: end, cx: cx, bottomY: bottomY, depth: depth,
      neckW: neckW, bellyX: maxX, baseFlatRatio: 0.04, pinchRatio: 0.78,
    ),
    BasicNeckStyle.potDiamondDrop => _chainPoints([
      start,
      Vec2(clampX(cx + span * 0.55), yAt(0.18)),
      Vec2(maxX, yAt(0.45)),
      Vec2(clampX(cx + neckW * 0.82), yAt(0.74)),
      end,
    ]),
    BasicNeckStyle.potPointedBase => _chainPoints([
      start,
      Vec2(clampX(cx + neckW * 0.35), yAt(0.08)),
      Vec2(maxX, yAt(0.38)),
      Vec2(clampX(cx + neckW * 0.86), yAt(0.72)),
      end,
    ]),
    BasicNeckStyle.potBellTriangle => [
      LineSegment(start, Vec2(maxX, bottomY)),
      CubicSegment(
        CubicBezier(
          Vec2(maxX, bottomY),
          Vec2(maxX, yAt(0.38)),
          Vec2(clampX(cx + neckW * 0.76), yAt(0.72)),
          end,
        ),
      ),
    ],
    BasicNeckStyle.potDomeSquare => [
      LineSegment(start, Vec2(clampX(cx + neckW * 0.90), bottomY)),
      LineSegment(Vec2(clampX(cx + neckW * 0.90), bottomY), Vec2(maxX, yAt(0.42))),
      CubicSegment(
        CubicBezier(
          Vec2(maxX, yAt(0.42)),
          Vec2(maxX, yAt(0.68)),
          Vec2(clampX(cx + neckW * 0.92), yAt(0.84)),
          end,
        ),
      ),
    ],
    BasicNeckStyle.potScallopedBase => [
      ..._buildScallopedBaseOnly(
        start: start,
        endX: clampX(cx + span * 0.86),
        yBase: bottomY,
        yLift: math.min(4.8, depth * 0.045),
        lobes: 3,
      ),
      CubicSegment(
        CubicBezier(
          Vec2(clampX(cx + span * 0.86), bottomY),
          Vec2(maxX, yAt(0.34)),
          Vec2(clampX(cx + neckW * 0.82), yAt(0.70)),
          end,
        ),
      ),
    ],

    // --- Leaf, Floral & Heritage extensions (6) ---
    BasicNeckStyle.doublePaan => [
      CubicSegment(
        CubicBezier(
          start,
          Vec2(clampX(cx + span * 0.82), yAt(0.06)),
          Vec2(maxX, yAt(0.28)),
          Vec2(clampX(cx + neckW * 0.86), yAt(0.50)),
        ),
      ),
      CubicSegment(
        CubicBezier(
          Vec2(clampX(cx + neckW * 0.86), yAt(0.50)),
          Vec2(maxX, yAt(0.68)),
          Vec2(clampX(cx + neckW * 0.96), yAt(0.88)),
          end,
        ),
      ),
    ],
    BasicNeckStyle.lotusPetal => _chainPoints([
      start,
      Vec2(clampX(cx + neckW * 0.35), yAt(0.06)),
      Vec2(clampX(cx + span * 0.72), yAt(0.16)),
      Vec2(maxX, yAt(0.38)),
      Vec2(clampX(cx + neckW * 0.84), yAt(0.70)),
      end,
    ]),
    BasicNeckStyle.templeGopuram => _chainPoints([
      start,
      Vec2(clampX(cx + neckW * 0.32), yAt(0.10)),
      Vec2(clampX(cx + neckW * 0.56), yAt(0.10)),
      Vec2(clampX(cx + neckW * 0.66), yAt(0.26)),
      Vec2(clampX(cx + neckW * 0.88), yAt(0.26)),
      Vec2(maxX, yAt(0.46)),
      Vec2(neckTopX, yAt(0.66)),
      end,
    ]),
    BasicNeckStyle.chokerHighBand => [
      CubicSegment(
        CubicBezier(
          start,
          Vec2(clampX(cx + neckW * 0.70), bottomY),
          Vec2(neckTopX, yAt(0.25)),
          end,
        ),
      ),
    ],
    BasicNeckStyle.cowlDraped => [
      CubicSegment(
        CubicBezier(
          start,
          Vec2(clampX(cx + span * 0.64), yAt(0.05)),
          Vec2(clampX(cx + span * 0.92), yAt(0.44)),
          end,
        ),
      ),
    ],
    BasicNeckStyle.asymmetricDiagonal => [
      CubicSegment(
        CubicBezier(
          start,
          Vec2(clampX(cx + neckW * 0.45), yAt(0.20)),
          Vec2(clampX(cx + neckW * 0.85), yAt(0.58)),
          end,
        ),
      ),
    ],

    // --- Keyhole & Fusion extensions (4) ---
    BasicNeckStyle.keyholeRound => [
      CubicSegment(
        CubicBezier(
          start,
          Vec2(clampX(cx + neckW * 0.92), bottomY),
          Vec2(clampX(cx + neckW * 0.95), yAt(0.42)),
          Vec2(clampX(cx + neckW * 0.84), yAt(0.66)),
        ),
      ),
      LineSegment(Vec2(clampX(cx + neckW * 0.84), yAt(0.66)), Vec2(neckTopX, yAt(0.76))),
      LineSegment(Vec2(neckTopX, yAt(0.76)), end),
    ],
    BasicNeckStyle.halterTaper => [
      LineSegment(start, Vec2(clampX(cx + neckW * 0.25), bottomY)),
      CubicSegment(
        CubicBezier(
          Vec2(clampX(cx + neckW * 0.25), bottomY),
          Vec2(clampX(cx + neckW * 0.50), yAt(0.40)),
          Vec2(clampX(cx + neckW * 0.82), yAt(0.76)),
          end,
        ),
      ),
    ],
    BasicNeckStyle.offShoulderStraight => [
      LineSegment(start, Vec2(maxX, yAt(0.06))),
      LineSegment(Vec2(maxX, yAt(0.06)), end),
    ],
    BasicNeckStyle.queenAnneFramed => _chainPoints([
      start,
      Vec2(clampX(cx + neckW * 0.52), yAt(0.22)),
      Vec2(maxX, yAt(0.32)),
      Vec2(maxX, yAt(0.68)),
      end,
    ]),

    // --- ★ Original TailorMaster Signatures (5) ---
    BasicNeckStyle.kiteArch => [
      CubicSegment(
        CubicBezier(
          start,
          Vec2(clampX(cx + span * 0.62), yAt(0.14)),
          Vec2(maxX, yAt(0.36)),
          Vec2(maxX, yAt(0.56)),
        ),
      ),
      LineSegment(Vec2(maxX, yAt(0.56)), end),
    ],
    BasicNeckStyle.crownScallop => _chainPoints([
      start,
      Vec2(clampX(cx + neckW * 0.34), yAt(0.04)),
      Vec2(clampX(cx + neckW * 0.62), yAt(0.10)),
      Vec2(clampX(cx + neckW * 0.88), yAt(0.22)),
      Vec2(maxX, yAt(0.36)),
      Vec2(neckTopX, yAt(0.68)),
      end,
    ]),
    BasicNeckStyle.ribbonPinch => [
      CubicSegment(
        CubicBezier(
          start,
          Vec2(maxX, yAt(0.08)),
          Vec2(maxX, yAt(0.42)),
          Vec2(clampX(cx + neckW * 0.98), yAt(0.54)),
        ),
      ),
      CubicSegment(
        CubicBezier(
          Vec2(clampX(cx + neckW * 0.98), yAt(0.54)),
          Vec2(maxX, yAt(0.72)),
          Vec2(neckTopX, yAt(0.88)),
          end,
        ),
      ),
    ],
    BasicNeckStyle.crescentSplit => [
      CubicSegment(
        CubicBezier(
          start,
          Vec2(clampX(cx + neckW * 0.86), bottomY),
          Vec2(maxX, yAt(0.24)),
          Vec2(clampX(cx + neckW * 0.88), yAt(0.48)),
        ),
      ),
      LineSegment(Vec2(clampX(cx + neckW * 0.88), yAt(0.48)), end),
    ],
    BasicNeckStyle.origamiVFold => _chainPoints([
      start,
      Vec2(clampX(cx + neckW * 0.62), yAt(0.22)),
      Vec2(clampX(cx + neckW * 0.84), yAt(0.48)),
      end,
    ]),

    // Handled directly in neck_shapes.dart
    _ => [LineSegment(start, end)],
  };
}

List<PathSegment> _chainPoints(List<Vec2> pts) => [
  for (var i = 0; i < pts.length - 1; i++) LineSegment(pts[i], pts[i + 1]),
];

List<PathSegment> _potCurve({
  required Vec2 start,
  required Vec2 end,
  required double cx,
  required double bottomY,
  required double depth,
  required double neckW,
  required double bellyX,
  required double baseFlatRatio,
  required double pinchRatio,
}) {
  final mid = Vec2(
    (cx + neckW * pinchRatio).clamp(cx, bellyX).toDouble(),
    bottomY + depth * 0.70,
  );
  return [
    CubicSegment(
      CubicBezier(
        start,
        Vec2((cx + (bellyX - cx) * math.max(0.55, baseFlatRatio + 0.45)).clamp(cx, bellyX).toDouble(), bottomY),
        Vec2(bellyX, bottomY + depth * 0.36),
        mid,
      ),
    ),
    CubicSegment(
      CubicBezier(
        mid,
        Vec2(math.min(end.x, mid.x), bottomY + depth * 0.84),
        Vec2(end.x, bottomY + depth * 0.92),
        end,
      ),
    ),
  ];
}

List<PathSegment> _buildScallopedBaseOnly({
  required Vec2 start,
  required double endX,
  required double yBase,
  required double yLift,
  required int lobes,
}) {
  final segs = <PathSegment>[];
  final step = (endX - start.x) / lobes;
  for (var i = 0; i < lobes; i++) {
    final x0 = start.x + step * i;
    final x1 = start.x + step * (i + 1);
    final p0 = Vec2(x0, yBase);
    final p1 = Vec2(x1, yBase);
    segs.add(
      CubicSegment(
        CubicBezier(
          p0,
          Vec2(x0 + step * 0.25, yBase + yLift),
          Vec2(x0 + step * 0.75, yBase + yLift),
          p1,
        ),
      ),
    );
  }
  return segs;
}

List<PathSegment> _buildScallopedArc({
  required Vec2 start,
  required Vec2 end,
  required double cx,
  required double span,
  required double maxX,
  required double bottomY,
  required double depth,
  required int lobes,
  required double waveAmp,
  required double sweetheartBias,
}) {
  final base = CubicBezier(
    start,
    Vec2((cx + span * 0.74).clamp(cx, maxX).toDouble(), bottomY + depth * sweetheartBias),
    Vec2(maxX, bottomY + depth * (0.28 + sweetheartBias * 0.5)),
    end,
  );
  final pts = <Vec2>[];
  final totalSteps = lobes * 2;
  for (var i = 0; i <= totalSteps; i++) {
    final t = i / totalSteps;
    final p = base.pointAt(t);
    if (i.isOdd && i < totalSteps) {
      final n = base.leftNormalAt(t);
      final bumped = p + n * waveAmp;
      pts.add(
        Vec2(
          bumped.x.clamp(cx, maxX).toDouble(),
          bumped.y.clamp(bottomY, bottomY + depth).toDouble(),
        ),
      );
    } else {
      pts.add(p);
    }
  }
  return _chainPoints(pts);
}
