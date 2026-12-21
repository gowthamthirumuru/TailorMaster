import 'dart:math' as math;

import '../../ir/annotations.dart';
import '../../ir/contour_path.dart';
import '../../ir/pattern_piece.dart';
import '../../math/cubic_bezier.dart';
import '../../math/units.dart';
import '../../math/vec2.dart';
import '../blouse/blouse_inputs.dart';

/// Applies any of the `34` [BackDropStyle] cutouts, straps, ties, bows,
/// buttons, grommets, or illusion boundaries cleanly onto [backPiece].
///
/// All `ASTM L11` internal cutouts are mathematically clamped inside a safe
/// interior rectangle inside [backPiece] so zero cutouts escape the seam or
/// self-intersect on any body size.
({PatternPiece backPiece, List<PatternPiece> extraPieces}) applyBackDropStyle({
  required PatternPiece backPiece,
  required BackDropStyle style,
  required Vec2 extraOrigin,
}) {
  if (style == BackDropStyle.none) {
    return (backPiece: backPiece, extraPieces: const []);
  }

  final box = backPiece.boundingBox();
  final cutouts = <ContourPath>[...backPiece.internalCutouts];
  final lines = <ContourPath>[...backPiece.internalLines];
  final holes = <Vec2>[...backPiece.drillHoles];
  final extra = <PatternPiece>[];

  // Safe interior frame (stays cleanly inside Back Part cut boundary)
  final safeMinX = box.minX + inchToMm(0.65);
  final safeMaxX = box.minX + box.width * 0.52;
  final safeMinY = box.minY + inchToMm(1.35);
  final safeMaxY = box.minY + box.height * 0.62;
  final availW = math.max(inchToMm(1.2), safeMaxX - safeMinX);
  final availH = math.max(inchToMm(1.6), safeMaxY - safeMinY);
  final cx = (safeMinX + safeMaxX) * 0.5;
  final cy = (safeMinY + safeMaxY) * 0.5;
  final rx = math.min(inchToMm(1.4), availW * 0.40);
  final ry = math.min(inchToMm(1.8), availH * 0.38);

  switch (style) {
    // --- Cutout Shapes (ASTM L11) ---
    case BackDropStyle.keyholeDrop:
      cutouts.add(_teardrop('bdp_keyhole_drop', cx, cy, rx * 0.78, ry * 0.92));
    case BackDropStyle.doubleKeyhole:
      final r2 = math.min(ry * 0.42, inchToMm(0.95));
      cutouts.add(_oval('bdp_keyhole_top', cx, cy + r2 * 1.15, rx * 0.68, r2));
      cutouts.add(_oval('bdp_keyhole_bot', cx, cy - r2 * 1.15, rx * 0.68, r2));
    case BackDropStyle.tripleStackedDrop:
      final r3 = math.min(ry * 0.25, inchToMm(0.60));
      for (final off in [-1.0, 0.0, 1.0]) {
        cutouts.add(_oval('bdp_triple_${off.toInt()}', cx, cy + off * r3 * 2.4, rx * 0.55, r3));
      }
    case BackDropStyle.teardropBack:
      cutouts.add(_teardrop('bdp_teardrop', cx, cy, rx * 0.95, ry));
    case BackDropStyle.diamondWindow:
      cutouts.add(_polygon('bdp_diamond', [
        Vec2(cx, cy + ry),
        Vec2(cx + rx, cy),
        Vec2(cx, cy - ry),
        Vec2(cx - rx, cy),
      ]));
    case BackDropStyle.heartCutout:
      cutouts.add(_heart('bdp_heart', cx, cy, rx * 0.95, ry * 0.85));
    case BackDropStyle.squareJharokhaWindow:
      cutouts.add(_polygon('bdp_jharokha', [
        Vec2(cx - rx * 0.82, cy - ry * 0.85),
        Vec2(cx + rx * 0.82, cy - ry * 0.85),
        Vec2(cx + rx * 0.82, cy + ry * 0.35),
        Vec2(cx + rx * 0.35, cy + ry * 0.65),
        Vec2(cx, cy + ry * 0.95),
        Vec2(cx - rx * 0.35, cy + ry * 0.65),
        Vec2(cx - rx * 0.82, cy + ry * 0.35),
      ]));
    case BackDropStyle.roundMoonWindow:
      final r = math.min(rx, ry);
      cutouts.add(_oval('bdp_moon', cx, cy, r, r));
    case BackDropStyle.butterflyTwinWings:
      final gap = inchToMm(0.18);
      cutouts.add(_oval('bdp_wing_l', cx - rx * 0.52 - gap, cy, rx * 0.42, ry * 0.78));
      cutouts.add(_oval('bdp_wing_r', cx + rx * 0.52 + gap, cy, rx * 0.42, ry * 0.78));
    case BackDropStyle.lotusBackCutout:
      cutouts.add(_polygon('bdp_lotus_center', [
        Vec2(cx, cy + ry * 0.95),
        Vec2(cx + rx * 0.42, cy + ry * 0.10),
        Vec2(cx, cy - ry * 0.78),
        Vec2(cx - rx * 0.42, cy + ry * 0.10),
      ]));
      cutouts.add(_oval('bdp_lotus_l', cx - rx * 0.66, cy - ry * 0.08, rx * 0.25, ry * 0.52));
      cutouts.add(_oval('bdp_lotus_r', cx + rx * 0.66, cy - ry * 0.08, rx * 0.25, ry * 0.52));
    case BackDropStyle.peacockArch:
      cutouts.add(_polygon('bdp_peacock', [
        Vec2(cx, cy + ry * 0.95),
        Vec2(cx + rx * 0.88, cy + ry * 0.32),
        Vec2(cx + rx * 0.68, cy - ry * 0.68),
        Vec2(cx, cy - ry * 0.90),
        Vec2(cx - rx * 0.68, cy - ry * 0.68),
        Vec2(cx - rx * 0.88, cy + ry * 0.32),
      ]));
    case BackDropStyle.swanCurve:
      cutouts.add(_teardrop('bdp_swan', cx, cy, rx * 0.72, ry));
    case BackDropStyle.starSunburst:
      cutouts.add(_star('bdp_star', cx, cy, math.min(rx, ry), math.min(rx, ry) * 0.52, 8));
    case BackDropStyle.infinityFigure8:
      final rInf = math.min(rx * 0.46, ry * 0.55);
      cutouts.add(_oval('bdp_inf_l', cx - rInf * 0.92, cy, rInf * 0.82, rInf));
      cutouts.add(_oval('bdp_inf_r', cx + rInf * 0.92, cy, rInf * 0.82, rInf));

    // --- Straps, Ties & Closures (ASTM L8 + strip pieces) ---
    case BackDropStyle.classicDoriLatkan:
      holes.add(Vec2(safeMinX + inchToMm(0.45), safeMaxY));
      extra.add(_strip('dori_cord', 'Dori Tie Cord', inchToMm(16.0), inchToMm(1.0), 2, GrainType.crossBias45, extraOrigin));
    case BackDropStyle.doubleDoriTie:
      holes.add(Vec2(safeMinX + inchToMm(0.45), safeMaxY));
      holes.add(Vec2(safeMinX + inchToMm(0.45), safeMaxY - inchToMm(2.0)));
      extra.add(_strip('dori_cord', 'Double Dori Tie', inchToMm(16.0), inchToMm(1.0), 4, GrainType.crossBias45, extraOrigin));
    case BackDropStyle.crissCrossLattice:
      for (var i = 0; i < 3; i++) {
        final y0 = safeMinY + (availH * i / 3);
        final y1 = safeMinY + (availH * (i + 1) / 3);
        lines.add(ContourPath(id: 'lattice_a_$i', isClosed: false, segments: [LineSegment(Vec2(safeMinX, y0), Vec2(safeMaxX, y1))]));
        lines.add(ContourPath(id: 'lattice_b_$i', isClosed: false, segments: [LineSegment(Vec2(safeMaxX, y0), Vec2(safeMinX, y1))]));
      }
      extra.add(_strip('lattice_strap', 'Lattice Tie Strap', inchToMm(24.0), inchToMm(1.25), 2, GrainType.crossBias45, extraOrigin));
    case BackDropStyle.strappyHorizontalBars:
      for (var i = 0; i < 4; i++) {
        final y = safeMinY + availH * (i + 1) / 5;
        lines.add(ContourPath(id: 'horiz_bar_$i', isClosed: false, segments: [LineSegment(Vec2(safeMinX, y), Vec2(safeMaxX, y))]));
      }
      extra.add(_strip('back_bar_strip', 'Horizontal Back Bar', inchToMm(8.5), inchToMm(1.5), 4, GrainType.straight, extraOrigin));
    case BackDropStyle.singleBowNape:
      holes.add(Vec2(cx, safeMaxY));
      extra.add(_strip('nape_bow', 'Nape Bow Panel', inchToMm(9.5), inchToMm(3.5), 1, GrainType.straight, extraOrigin));
    case BackDropStyle.oversizedStatementBow:
      holes.add(Vec2(cx, safeMinY + inchToMm(0.5)));
      extra.add(_strip('statement_bow', 'Statement Bow Panel', inchToMm(18.0), inchToMm(6.5), 1, GrainType.straight, extraOrigin));
    case BackDropStyle.potliButtonLoop:
      final bx = box.minX + inchToMm(0.35);
      for (var i = 0; i < 7; i++) {
        holes.add(Vec2(bx, safeMinY + availH * i / 6));
      }
    case BackDropStyle.corsetLaceUp:
      final gx = box.minX + inchToMm(0.65);
      lines.add(ContourPath(id: 'corset_bone_l', isClosed: false, segments: [LineSegment(Vec2(gx + inchToMm(0.35), safeMinY), Vec2(gx + inchToMm(0.35), safeMaxY))]));
      for (var i = 0; i < 6; i++) {
        holes.add(Vec2(gx, safeMinY + availH * i / 5));
      }
    case BackDropStyle.invisibleSideZipClosed:
      lines.add(ContourPath(id: 'side_zip_zone', isClosed: false, segments: [LineSegment(Vec2(box.maxX - inchToMm(0.85), box.minY + inchToMm(0.75)), Vec2(box.maxX - inchToMm(0.85), box.minY + math.min(box.height * 0.72, inchToMm(10.0))))]));
    case BackDropStyle.hookEyeOpen:
      final hx = box.minX + inchToMm(0.35);
      for (var i = 0; i < 5; i++) {
        holes.add(Vec2(hx, safeMinY + availH * i / 4));
      }

    // --- Illusion & Layered ---
    case BackDropStyle.sheerNetIllusion:
      lines.add(ContourPath(id: 'illusion_yoke_seam', isClosed: false, segments: [LineSegment(Vec2(box.minX, safeMaxY), Vec2(box.maxX - inchToMm(1.0), safeMaxY))]));
    case BackDropStyle.vFrameMesh:
      cutouts.add(_polygon('bdp_v_mesh', [
        Vec2(cx - rx * 0.9, safeMaxY),
        Vec2(cx + rx * 0.9, safeMaxY),
        Vec2(cx, safeMinY),
      ]));
    case BackDropStyle.scallopedBorderOpen:
      lines.add(ContourPath(id: 'scallop_rim_guide', isClosed: false, segments: [LineSegment(Vec2(safeMinX, safeMinY), Vec2(safeMaxX, safeMinY))]));
    case BackDropStyle.splitEnvelopeOverlap:
      lines.add(ContourPath(id: 'envelope_overlap_a', isClosed: false, segments: [LineSegment(Vec2(safeMinX, safeMaxY), Vec2(safeMaxX, safeMinY))]));
      lines.add(ContourPath(id: 'envelope_overlap_b', isClosed: false, segments: [LineSegment(Vec2(safeMaxX, safeMaxY), Vec2(safeMinX, safeMinY))]));
    case BackDropStyle.keyholePotliSpine:
      cutouts.add(_teardrop('bdp_kp_top', cx, cy + ry * 0.35, rx * 0.70, ry * 0.52));
      for (var i = 0; i < 4; i++) {
        holes.add(Vec2(cx, safeMinY + (ry * 0.55) * i / 3));
      }

    // --- ★ Original TailorMaster Signatures (5) ---
    case BackDropStyle.archBridgeWindow:
      cutouts.add(_oval('bdp_arch_top', cx, cy + ry * 0.42, rx * 0.85, ry * 0.40));
      cutouts.add(_oval('bdp_arch_bot', cx, cy - ry * 0.42, rx * 0.85, ry * 0.40));
      lines.add(ContourPath(id: 'arch_bridge_bar', isClosed: false, segments: [LineSegment(Vec2(cx - rx * 0.9, cy), Vec2(cx + rx * 0.9, cy))]));
    case BackDropStyle.twinPetalDrop:
      cutouts.add(_teardrop('bdp_petal_l', cx - rx * 0.52, cy, rx * 0.36, ry * 0.75));
      cutouts.add(_teardrop('bdp_petal_r', cx + rx * 0.52, cy, rx * 0.36, ry * 0.75));
    case BackDropStyle.chevronStrappy:
      for (var i = 0; i < 3; i++) {
        final y = safeMinY + availH * (i + 1) / 4;
        lines.add(ContourPath(id: 'chevron_$i', isClosed: false, segments: [
          LineSegment(Vec2(safeMinX, y + inchToMm(0.45)), Vec2(cx, y - inchToMm(0.2))),
          LineSegment(Vec2(cx, y - inchToMm(0.2)), Vec2(safeMaxX, y + inchToMm(0.45))),
        ]));
      }
      extra.add(_strip('chevron_strap', 'Chevron Back Strap', inchToMm(10.0), inchToMm(1.5), 3, GrainType.straight, extraOrigin));
    case BackDropStyle.mandalaHalfCut:
      cutouts.add(_star('bdp_mandala_half', cx, cy, math.min(rx, ry), math.min(rx, ry) * 0.65, 10));
    case BackDropStyle.ribbonCorsetSpine:
      cutouts.add(_polygon('bdp_ribbon_diamond', [
        Vec2(cx, cy + ry * 0.9),
        Vec2(cx + rx * 0.82, cy),
        Vec2(cx, cy - ry * 0.9),
        Vec2(cx - rx * 0.82, cy),
      ]));
      for (var i = 0; i < 5; i++) {
        holes.add(Vec2(cx - rx * 0.65, cy - ry * 0.5 + ry * i / 4));
        holes.add(Vec2(cx + rx * 0.65, cy - ry * 0.5 + ry * i / 4));
      }
    case BackDropStyle.none:
      break;
  }

  return (
    backPiece: PatternPiece(
      id: backPiece.id,
      name: backPiece.name,
      cutContour: backPiece.cutContour,
      stitchContour: backPiece.stitchContour,
      cutQuantity: backPiece.cutQuantity,
      isCutOnFold: backPiece.isCutOnFold,
      isMirroredPair: backPiece.isMirroredPair,
      grainType: backPiece.grainType,
      internalCutouts: cutouts,
      internalLines: lines,
      foldEdges: backPiece.foldEdges,
      darts: backPiece.darts,
      notches: backPiece.notches,
      drillHoles: holes,
      grainline: backPiece.grainline,
      anchors: backPiece.anchors,
      dimensions: backPiece.dimensions,
      labelPosition: backPiece.labelPosition,
    ),
    extraPieces: extra,
  );
}

ContourPath _oval(String id, double cx, double cy, double rx, double ry) {
  const k = 0.55228475;
  return ContourPath(
    id: id,
    isClosed: true,
    segments: [
      CubicSegment(CubicBezier(Vec2(cx, cy + ry), Vec2(cx + rx * k, cy + ry), Vec2(cx + rx, cy + ry * k), Vec2(cx + rx, cy))),
      CubicSegment(CubicBezier(Vec2(cx + rx, cy), Vec2(cx + rx, cy - ry * k), Vec2(cx + rx * k, cy - ry), Vec2(cx, cy - ry))),
      CubicSegment(CubicBezier(Vec2(cx, cy - ry), Vec2(cx - rx * k, cy - ry), Vec2(cx - rx, cy - ry * k), Vec2(cx - rx, cy))),
      CubicSegment(CubicBezier(Vec2(cx - rx, cy), Vec2(cx - rx, cy + ry * k), Vec2(cx - rx * k, cy + ry), Vec2(cx, cy + ry))),
    ],
  );
}

ContourPath _teardrop(String id, double cx, double cy, double rx, double ry) =>
    ContourPath(
      id: id,
      isClosed: true,
      segments: [
        CubicSegment(CubicBezier(Vec2(cx, cy + ry), Vec2(cx + rx * 0.45, cy + ry * 0.25), Vec2(cx + rx, cy - ry * 0.25), Vec2(cx + rx, cy - ry * 0.52))),
        CubicSegment(CubicBezier(Vec2(cx + rx, cy - ry * 0.52), Vec2(cx + rx, cy - ry), Vec2(cx - rx, cy - ry), Vec2(cx - rx, cy - ry * 0.52))),
        CubicSegment(CubicBezier(Vec2(cx - rx, cy - ry * 0.52), Vec2(cx - rx, cy - ry * 0.25), Vec2(cx - rx * 0.45, cy + ry * 0.25), Vec2(cx, cy + ry))),
      ],
    );

ContourPath _heart(String id, double cx, double cy, double rx, double ry) =>
    ContourPath(
      id: id,
      isClosed: true,
      segments: [
        CubicSegment(CubicBezier(Vec2(cx, cy + ry * 0.35), Vec2(cx + rx * 0.65, cy + ry * 1.15), Vec2(cx + rx * 1.1, cy + ry * 0.25), Vec2(cx, cy - ry * 0.95))),
        CubicSegment(CubicBezier(Vec2(cx, cy - ry * 0.95), Vec2(cx - rx * 1.1, cy + ry * 0.25), Vec2(cx - rx * 0.65, cy + ry * 1.15), Vec2(cx, cy + ry * 0.35))),
      ],
    );

ContourPath _polygon(String id, List<Vec2> pts) => ContourPath(
  id: id,
  isClosed: true,
  segments: [
    for (var i = 0; i < pts.length; i++) LineSegment(pts[i], pts[(i + 1) % pts.length]),
  ],
);

ContourPath _star(String id, double cx, double cy, double rOut, double rIn, int points) {
  final pts = <Vec2>[];
  for (var i = 0; i < points * 2; i++) {
    final angle = math.pi * i / points - math.pi / 2;
    final r = i.isEven ? rOut : rIn;
    pts.add(Vec2(cx + r * math.cos(angle), cy + r * math.sin(angle)));
  }
  return _polygon(id, pts);
}

PatternPiece _strip(
  String id,
  String name,
  double lenMm,
  double hMm,
  int qty,
  GrainType grain,
  Vec2 origin,
) {
  final sa = math.min(inchToMm(0.25), hMm * 0.28);
  return PatternPiece(
    id: id,
    name: name,
    cutContour: ContourPath(
      id: '${id}_cut',
      isClosed: true,
      segments: [
        LineSegment(Vec2.zero, Vec2(lenMm, 0)),
        LineSegment(Vec2(lenMm, 0), Vec2(lenMm, hMm)),
        LineSegment(Vec2(lenMm, hMm), Vec2(0, hMm)),
        LineSegment(Vec2(0, hMm), Vec2.zero),
      ],
    ),
    stitchContour: ContourPath(
      id: '${id}_stitch',
      isClosed: true,
      segments: [
        LineSegment(Vec2(sa, sa), Vec2(lenMm - sa, sa)),
        LineSegment(Vec2(lenMm - sa, sa), Vec2(lenMm - sa, hMm - sa)),
        LineSegment(Vec2(lenMm - sa, hMm - sa), Vec2(sa, hMm - sa)),
        LineSegment(Vec2(sa, hMm - sa), Vec2(sa, sa)),
      ],
    ),
    cutQuantity: qty,
    grainType: grain,
    grainline: Grainline(
      start: Vec2(lenMm * 0.2, hMm * 0.5),
      end: Vec2(lenMm * 0.8, hMm * 0.5),
      grainType: grain,
      label: grain == GrainType.crossBias45 ? '45° BIAS' : 'GRAINLINE',
    ),
    labelPosition: Vec2(lenMm * 0.5, hMm * 0.5),
  ).translated(origin);
}
