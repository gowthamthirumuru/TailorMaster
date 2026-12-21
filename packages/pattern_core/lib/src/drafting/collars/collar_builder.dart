import 'dart:math' as math;

import '../../ir/annotations.dart';
import '../../ir/contour_path.dart';
import '../../ir/pattern_piece.dart';
import '../../math/cubic_bezier.dart';
import '../../math/units.dart';
import '../../math/vec2.dart';
import '../blouse/blouse_inputs.dart';

/// Builds real parametric collar [PatternPiece]s for all `18` [CollarStyle]s
/// derived directly from the drafted bodice's measured half back-neck arc
/// ([backNeckArcMm]) and half front-neck arc ([frontNeckArcMm]).
List<PatternPiece> buildCollarPieces({
  required CollarStyle style,
  required double backNeckArcMm,
  required double frontNeckArcMm,
  required Vec2 origin,
}) {
  if (style == CollarStyle.none) return const [];

  final bn = math.max(inchToMm(2.5), backNeckArcMm);
  final fn = math.max(inchToMm(3.0), frontNeckArcMm);
  final halfLen = bn + fn;
  final sa = inchToMm(0.375);

  return switch (style) {
    CollarStyle.mandarinStand ||
    CollarStyle.nehruSplit ||
    CollarStyle.bandhgalaClosed ||
    CollarStyle.highTurtleMock ||
    CollarStyle.queenAnneStand => [
      _buildStandCollarPiece(
        id: 'collar_${style.name}',
        name: style.label,
        halfLengthMm: halfLen +
            (style == CollarStyle.bandhgalaClosed ? inchToMm(0.75) : 0.0),
        backArcMm: bn,
        standHeightMm: switch (style) {
          CollarStyle.mandarinStand => inchToMm(1.15),
          CollarStyle.nehruSplit => inchToMm(1.38),
          CollarStyle.bandhgalaClosed => inchToMm(1.65),
          CollarStyle.highTurtleMock => inchToMm(2.35),
          _ => inchToMm(1.9),
        },
        tipRiseMm: inchToMm(style == CollarStyle.queenAnneStand ? 0.25 : 0.45),
        sa: sa,
        origin: origin,
      ),
    ],
    CollarStyle.classicShirtPoint ||
    CollarStyle.cutawaySpreadShirt => [
      _buildStandCollarPiece(
        id: 'collar_stand',
        name: '${style.label} Stand',
        halfLengthMm: halfLen + inchToMm(0.75),
        backArcMm: bn,
        standHeightMm: inchToMm(1.15),
        tipRiseMm: inchToMm(0.4),
        sa: sa,
        origin: origin,
      ),
      _buildShirtFallPiece(
        id: 'collar_fall',
        name: '${style.label} Fall',
        halfLengthMm: halfLen,
        fallHeightMm: inchToMm(2.0),
        spreadOutMm: style == CollarStyle.cutawaySpreadShirt
            ? inchToMm(1.15)
            : inchToMm(0.55),
        sa: sa,
        origin: Vec2(origin.x, origin.y + inchToMm(3.25)),
      ),
    ],
    CollarStyle.peterPanRounded ||
    CollarStyle.flatBoatBand ||
    CollarStyle.scallopedFlat ||
    CollarStyle.capeletOverlay => [
      _buildCurvedFlatCollarPiece(
        id: 'collar_${style.name}',
        name: style.label,
        innerRadiusMm: math.max(inchToMm(2.6), (halfLen * 2.0) / (2.0 * math.pi)),
        widthMm: switch (style) {
          CollarStyle.flatBoatBand => inchToMm(1.35),
          CollarStyle.peterPanRounded => inchToMm(2.5),
          CollarStyle.scallopedFlat => inchToMm(2.65),
          _ => inchToMm(7.2),
        },
        scalloped: style == CollarStyle.scallopedFlat,
        sa: sa,
        origin: origin,
      ),
    ],
    CollarStyle.shawlRoll ||
    CollarStyle.notchedLapel ||
    CollarStyle.peakedLapel => [
      _buildLapelOrShawlPiece(
        id: 'collar_${style.name}',
        name: style.label,
        halfLengthMm: halfLen + inchToMm(1.5),
        backWidthMm: inchToMm(2.75),
        peakOutMm: style == CollarStyle.peakedLapel
            ? inchToMm(1.4)
            : style == CollarStyle.notchedLapel
                ? inchToMm(0.95)
                : inchToMm(0.5),
        sa: sa,
        origin: origin,
      ),
    ],
    CollarStyle.halterTieBand ||
    CollarStyle.pussyBowTieNeck ||
    CollarStyle.jabotRuffleCollar ||
    CollarStyle.asymmetricWrapCollar => [
      _buildTieOrBandPiece(
        id: 'collar_${style.name}',
        name: style.label,
        lengthMm: switch (style) {
          CollarStyle.halterTieBand => halfLen * 2.0 + inchToMm(18.0),
          CollarStyle.pussyBowTieNeck => inchToMm(32.0),
          CollarStyle.jabotRuffleCollar => halfLen * 2.2,
          _ => halfLen + inchToMm(3.5),
        },
        widthMm: switch (style) {
          CollarStyle.halterTieBand => inchToMm(1.5),
          CollarStyle.pussyBowTieNeck => inchToMm(3.0),
          CollarStyle.jabotRuffleCollar => inchToMm(2.25),
          _ => inchToMm(1.8),
        },
        isBias: style == CollarStyle.pussyBowTieNeck,
        sa: sa,
        origin: origin,
      ),
    ],
    CollarStyle.none => const [],
  };
}

PatternPiece _buildStandCollarPiece({
  required String id,
  required String name,
  required double halfLengthMm,
  required double backArcMm,
  required double standHeightMm,
  required double tipRiseMm,
  required double sa,
  required Vec2 origin,
}) {
  final w = halfLengthMm + sa;
  final h = standHeightMm + 2 * sa;
  final bot = CubicBezier(
    Vec2(0, sa),
    Vec2(halfLengthMm * 0.45, sa),
    Vec2(halfLengthMm * 0.78, sa + tipRiseMm * 0.6),
    Vec2(w, sa + tipRiseMm),
  );
  final top = CubicBezier(
    Vec2(w, sa + tipRiseMm + standHeightMm),
    Vec2(halfLengthMm * 0.78, sa + tipRiseMm * 0.6 + standHeightMm),
    Vec2(halfLengthMm * 0.45, h - sa),
    Vec2(0, h - sa),
  );
  final cut = ContourPath(
    id: '${id}_cut',
    isClosed: true,
    segments: [
      LineSegment(Vec2.zero, Vec2(w, tipRiseMm)),
      LineSegment(Vec2(w, tipRiseMm), Vec2(w, tipRiseMm + h)),
      LineSegment(Vec2(w, tipRiseMm + h), Vec2(0, h)),
      LineSegment(Vec2(0, h), Vec2.zero),
    ],
  );
  final stitch = ContourPath(
    id: '${id}_stitch',
    isClosed: true,
    segments: [
      CubicSegment(bot),
      LineSegment(bot.p3, top.p0),
      CubicSegment(top),
      LineSegment(top.p3, bot.p0),
    ],
  );
  return PatternPiece(
    id: id,
    name: name,
    cutContour: cut,
    stitchContour: stitch,
    cutQuantity: 2,
    isCutOnFold: true,
    foldEdges: [FoldEdge(start: Vec2.zero, end: Vec2(0, h))],
    notches: [
      NotchMark(
        position: Vec2(math.min(w - sa, backArcMm), sa),
        inwardNormal: const Vec2(0, 1),
        style: NotchStyle.single,
        label: 'SH',
      ),
    ],
    grainline: Grainline(
      start: Vec2(w * 0.25, h * 0.5),
      end: Vec2(w * 0.75, h * 0.5 + tipRiseMm * 0.4),
      label: 'GRAINLINE',
    ),
    labelPosition: Vec2(w * 0.48, h * 0.5),
  ).translated(origin);
}

PatternPiece _buildShirtFallPiece({
  required String id,
  required String name,
  required double halfLengthMm,
  required double fallHeightMm,
  required double spreadOutMm,
  required double sa,
  required Vec2 origin,
}) {
  final w = halfLengthMm + sa;
  final h = fallHeightMm + 2 * sa;
  final cut = ContourPath(
    id: '${id}_cut',
    isClosed: true,
    segments: [
      LineSegment(Vec2.zero, Vec2(w, 0)),
      LineSegment(Vec2(w, 0), Vec2(w + spreadOutMm, h)),
      LineSegment(Vec2(w + spreadOutMm, h), Vec2(0, h)),
      LineSegment(Vec2(0, h), Vec2.zero),
    ],
  );
  final stitch = ContourPath(
    id: '${id}_stitch',
    isClosed: true,
    segments: [
      LineSegment(Vec2(0, sa), Vec2(halfLengthMm, sa)),
      LineSegment(Vec2(halfLengthMm, sa), Vec2(halfLengthMm + spreadOutMm, h - sa)),
      LineSegment(Vec2(halfLengthMm + spreadOutMm, h - sa), Vec2(0, h - sa)),
      LineSegment(Vec2(0, h - sa), Vec2(0, sa)),
    ],
  );
  return PatternPiece(
    id: id,
    name: name,
    cutContour: cut,
    stitchContour: stitch,
    cutQuantity: 2,
    isCutOnFold: true,
    foldEdges: [FoldEdge(start: Vec2.zero, end: Vec2(0, h))],
    grainline: Grainline(
      start: Vec2(w * 0.25, h * 0.5),
      end: Vec2(w * 0.75, h * 0.5),
      label: 'GRAINLINE',
    ),
    labelPosition: Vec2(w * 0.5, h * 0.5),
  ).translated(origin);
}

PatternPiece _buildCurvedFlatCollarPiece({
  required String id,
  required String name,
  required double innerRadiusMm,
  required double widthMm,
  required bool scalloped,
  required double sa,
  required Vec2 origin,
}) {
  // Concave neck opening MUST subtract SA so stitching back by +SA hits exact neck arc!
  final cutInR = math.max(inchToMm(1.5), innerRadiusMm - sa);
  final cutOutR = innerRadiusMm + widthMm + sa;
  final stitchOutR = innerRadiusMm + widthMm;
  const steps = 20;
  final outerPts = <Vec2>[];
  final stitchOutPts = <Vec2>[];
  for (var i = 0; i <= steps; i++) {
    final t = math.pi * i / steps;
    final bump = scalloped ? inchToMm(0.24) * math.sin(t * 6).abs() : 0.0;
    outerPts.add(Vec2((cutOutR + bump) * math.cos(t), (cutOutR + bump) * math.sin(t)));
    stitchOutPts.add(Vec2((stitchOutR + bump) * math.cos(t), (stitchOutR + bump) * math.sin(t)));
  }
  final innerPts = [
    for (var i = steps; i >= 0; i--)
      Vec2(
        cutInR * math.cos(math.pi * i / steps),
        cutInR * math.sin(math.pi * i / steps),
      ),
  ];
  final stitchInPts = [
    for (var i = steps; i >= 0; i--)
      Vec2(
        innerRadiusMm * math.cos(math.pi * i / steps),
        innerRadiusMm * math.sin(math.pi * i / steps),
      ),
  ];
  final segs = <PathSegment>[
    for (var i = 0; i < outerPts.length - 1; i++)
      LineSegment(outerPts[i], outerPts[i + 1]),
    LineSegment(outerPts.last, innerPts.first),
    for (var i = 0; i < innerPts.length - 1; i++)
      LineSegment(innerPts[i], innerPts[i + 1]),
    LineSegment(innerPts.last, outerPts.first),
  ];
  final stitchSegs = <PathSegment>[
    for (var i = 0; i < stitchOutPts.length - 1; i++)
      LineSegment(stitchOutPts[i], stitchOutPts[i + 1]),
    LineSegment(stitchOutPts.last, stitchInPts.first),
    for (var i = 0; i < stitchInPts.length - 1; i++)
      LineSegment(stitchInPts[i], stitchInPts[i + 1]),
    LineSegment(stitchInPts.last, stitchOutPts.first),
  ];
  final shift = Vec2(cutOutR + inchToMm(0.4), 0);
  final shifted = ContourPath(id: '${id}_cut', isClosed: true, segments: segs)
      .translated(shift);
  final shiftedStitch = ContourPath(
    id: '${id}_stitch',
    isClosed: true,
    segments: stitchSegs,
  ).translated(shift);
  return PatternPiece(
    id: id,
    name: name,
    cutContour: shifted,
    stitchContour: shiftedStitch,
    cutQuantity: 2,
    isCutOnFold: true,
    foldEdges: [
      FoldEdge(
        start: Vec2(inchToMm(0.4), 0),
        end: Vec2(cutOutR - cutInR + inchToMm(0.4), 0),
      ),
    ],
    grainline: Grainline(
      start: Vec2(cutOutR + inchToMm(0.4), innerRadiusMm + inchToMm(0.3)),
      end: Vec2(cutOutR + inchToMm(0.4), stitchOutR - inchToMm(0.3)),
      label: 'CB GRAIN',
    ),
    labelPosition: Vec2(cutOutR + inchToMm(0.4), (innerRadiusMm + stitchOutR) * 0.5),
  ).translated(origin);
}

PatternPiece _buildLapelOrShawlPiece({
  required String id,
  required String name,
  required double halfLengthMm,
  required double backWidthMm,
  required double peakOutMm,
  required double sa,
  required Vec2 origin,
}) {
  final w = halfLengthMm + sa;
  final h = backWidthMm + 2 * sa;
  final cut = ContourPath(
    id: '${id}_cut',
    isClosed: true,
    segments: [
      LineSegment(Vec2.zero, Vec2(w, 0)),
      LineSegment(Vec2(w, 0), Vec2(w + peakOutMm, h * 0.65)),
      LineSegment(Vec2(w + peakOutMm, h * 0.65), Vec2(w * 0.55, h)),
      LineSegment(Vec2(w * 0.55, h), Vec2(0, h)),
      LineSegment(Vec2(0, h), Vec2.zero),
    ],
  );
  final stitch = ContourPath(
    id: '${id}_stitch',
    isClosed: true,
    segments: [
      LineSegment(Vec2(sa, sa), Vec2(halfLengthMm, sa)),
      LineSegment(Vec2(halfLengthMm, sa), Vec2(halfLengthMm + peakOutMm, h * 0.65)),
      LineSegment(Vec2(halfLengthMm + peakOutMm, h * 0.65), Vec2(w * 0.55, h - sa)),
      LineSegment(Vec2(w * 0.55, h - sa), Vec2(sa, h - sa)),
      LineSegment(Vec2(sa, h - sa), Vec2(sa, sa)),
    ],
  );
  return PatternPiece(
    id: id,
    name: name,
    cutContour: cut,
    stitchContour: stitch,
    cutQuantity: 2,
    isMirroredPair: true,
    internalLines: [
      ContourPath(
        id: 'collar_roll_line',
        isClosed: false,
        segments: [LineSegment(Vec2(sa, h * 0.32), Vec2(halfLengthMm, h * 0.15))],
      ),
    ],
    grainline: Grainline(
      start: Vec2(w * 0.25, h * 0.5),
      end: Vec2(w * 0.72, h * 0.5),
      label: 'GRAINLINE',
    ),
    labelPosition: Vec2(w * 0.45, h * 0.5),
  ).translated(origin);
}

PatternPiece _buildTieOrBandPiece({
  required String id,
  required String name,
  required double lengthMm,
  required double widthMm,
  required bool isBias,
  required double sa,
  required Vec2 origin,
}) {
  final w = lengthMm + 2 * sa;
  final h = widthMm + 2 * sa;
  final cut = ContourPath(
    id: '${id}_cut',
    isClosed: true,
    segments: [
      LineSegment(Vec2.zero, Vec2(w, 0)),
      LineSegment(Vec2(w, 0), Vec2(w, h)),
      LineSegment(Vec2(w, h), Vec2(0, h)),
      LineSegment(Vec2(0, h), Vec2.zero),
    ],
  );
  final stitch = ContourPath(
    id: '${id}_stitch',
    isClosed: true,
    segments: [
      LineSegment(Vec2(sa, sa), Vec2(w - sa, sa)),
      LineSegment(Vec2(w - sa, sa), Vec2(w - sa, h - sa)),
      LineSegment(Vec2(w - sa, h - sa), Vec2(sa, h - sa)),
      LineSegment(Vec2(sa, h - sa), Vec2(sa, sa)),
    ],
  );
  return PatternPiece(
    id: id,
    name: name,
    cutContour: cut,
    stitchContour: stitch,
    cutQuantity: 1,
    grainType: isBias ? GrainType.crossBias45 : GrainType.straight,
    grainline: Grainline(
      start: Vec2(w * 0.15, h * 0.5),
      end: Vec2(w * 0.85, h * 0.5),
      grainType: isBias ? GrainType.crossBias45 : GrainType.straight,
      label: isBias ? '45° BIAS' : 'GRAINLINE',
    ),
    labelPosition: Vec2(w * 0.5, h * 0.5),
  ).translated(origin);
}
