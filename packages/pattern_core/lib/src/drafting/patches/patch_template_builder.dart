import 'dart:math' as math;

import '../../ir/annotations.dart';
import '../../ir/contour_path.dart';
import '../../ir/pattern_piece.dart';
import '../../math/cubic_bezier.dart';
import '../../math/units.dart';
import '../../math/vec2.dart';
import '../blouse/blouse_inputs.dart';

/// Generates cuttable appliqué/yoke/border template [PatternPiece]s for all
/// `26` [PatchStyle] designs scaled directly to the drafted bodice metrics.
List<PatternPiece> buildPatchTemplatePieces({
  required PatchStyle style,
  required double neckSpanMm,
  required double neckDepthMm,
  required double waistQuarterMm,
  required Vec2 origin,
}) {
  if (style == PatchStyle.none) return const [];

  final w = math.max(inchToMm(3.5), neckSpanMm * 1.45);
  final h = math.max(inchToMm(2.0), math.min(inchToMm(6.5), neckDepthMm * 0.72));

  return switch (style) {
    PatchStyle.model1VMedallion => [
      _polyPiece('patch_model_1', style.label, [
        Vec2(0, h), Vec2(w * 0.28, h), Vec2(w * 0.5, h * 0.35),
        Vec2(w * 0.72, h), Vec2(w, h), Vec2(w * 0.5, 0),
      ], 1, origin),
    ],
    PatchStyle.model2CradleArch => [
      _ovalPatch('patch_model_2', style.label, w * 0.5, h * 0.5, w * 0.45, h * 0.42, 1, origin),
    ],
    PatchStyle.pipedNeckBand ||
    PatchStyle.doublePipingTrim ||
    PatchStyle.zariWovenKathBorder ||
    PatchStyle.ruffleEdgeTrim => [
      _rectPatch(
        'patch_${style.name}',
        style.label,
        math.max(inchToMm(14.0), waistQuarterMm * 2.5),
        style == PatchStyle.doublePipingTrim ? inchToMm(1.25) : inchToMm(2.0),
        1,
        style == PatchStyle.pipedNeckBand || style == PatchStyle.doublePipingTrim
            ? GrainType.crossBias45
            : GrainType.straight,
        origin,
      ),
    ],
    PatchStyle.scallopedBorderPatch => [
      _scallopedStrip('patch_scallop_border', style.label, math.max(inchToMm(12.0), waistQuarterMm * 2.0), inchToMm(2.25), origin),
    ],
    PatchStyle.templeGopuramPatch => [
      _polyPiece('patch_temple_gopuram', style.label, [
        Vec2(0, 0), Vec2(inchToMm(2.6), 0), Vec2(inchToMm(2.6), inchToMm(0.7)),
        Vec2(inchToMm(2.0), inchToMm(0.7)), Vec2(inchToMm(2.0), inchToMm(1.4)),
        Vec2(inchToMm(1.3), inchToMm(2.35)), Vec2(inchToMm(0.6), inchToMm(1.4)),
        Vec2(inchToMm(0.6), inchToMm(0.7)), Vec2(0, inchToMm(0.7)),
      ], 5, origin),
    ],
    PatchStyle.contrastUCollarPatch ||
    PatchStyle.maggamAariFrame ||
    PatchStyle.mirrorAblaClusterBorder ||
    PatchStyle.dualToneSignatureFrame => [
      _uFramePiece(
        'patch_${style.name}',
        style.label,
        w,
        math.max(inchToMm(4.0), h),
        style == PatchStyle.dualToneSignatureFrame ? inchToMm(1.85) : inchToMm(1.45),
        origin,
      ),
    ],
    PatchStyle.contrastUpperYoke => [
      _rectPatch('patch_upper_yoke', style.label, math.max(inchToMm(8.5), waistQuarterMm + inchToMm(1.5)), inchToMm(3.25), 2, GrainType.straight, origin),
    ],
    PatchStyle.contrastMidriffBelt => [
      _rectPatch('patch_midriff_belt', style.label, math.max(inchToMm(9.5), waistQuarterMm + inchToMm(2.0)), inchToMm(3.0), 2, GrainType.straight, origin),
    ],
    PatchStyle.sideWingPanelPatch => [
      _polyPiece('patch_side_wing', style.label, [
        Vec2(0, 0), Vec2(inchToMm(3.8), 0), Vec2(inchToMm(4.6), inchToMm(6.8)), Vec2(inchToMm(0.8), inchToMm(6.8)),
      ], 2, origin),
    ],
    PatchStyle.chevronVStripPatch => [
      _polyPiece('patch_chevron_v', style.label, [
        Vec2(0, inchToMm(2.6)), Vec2(inchToMm(1.4), inchToMm(2.6)), Vec2(inchToMm(3.2), inchToMm(0.8)),
        Vec2(inchToMm(5.0), inchToMm(2.6)), Vec2(inchToMm(6.4), inchToMm(2.6)), Vec2(inchToMm(3.2), 0),
      ], 2, origin),
    ],
    PatchStyle.diamondMosaicPatch => [
      _polyPiece('patch_diamond_tile', style.label, [
        Vec2(inchToMm(1.25), inchToMm(2.8)), Vec2(inchToMm(2.5), inchToMm(1.4)),
        Vec2(inchToMm(1.25), 0), Vec2(0, inchToMm(1.4)),
      ], 6, origin),
    ],
    PatchStyle.hexagonHoneycombPatch => [
      _hexPiece('patch_hex_tile', style.label, inchToMm(1.2), 6, origin),
    ],
    PatchStyle.verticalSpinePanel => [
      _rectPatch('patch_vertical_spine', style.label, inchToMm(2.5), math.max(inchToMm(8.5), neckDepthMm + inchToMm(2.0)), 1, GrainType.straight, origin),
    ],
    PatchStyle.cutworkLaceInsert => [
      _rectPatch('patch_cutwork_lace', style.label, math.max(inchToMm(8.0), waistQuarterMm), inchToMm(2.5), 2, GrainType.straight, origin),
    ],
    PatchStyle.pleatedFanInsert => [
      _polyPiece('patch_pleated_fan', style.label, [
        Vec2(inchToMm(2.5), 0), Vec2(inchToMm(5.0), inchToMm(3.2)), Vec2(inchToMm(2.5), inchToMm(4.0)), Vec2(0, inchToMm(3.2)),
      ], 1, origin),
    ],
    PatchStyle.teardropCenterMedallion ||
    PatchStyle.lotusAppliqueBack ||
    PatchStyle.peacockCrestFrame => [
      _ovalPatch('patch_${style.name}', style.label, inchToMm(2.2), inchToMm(2.7), inchToMm(1.85), inchToMm(2.4), 1, origin),
    ],
    PatchStyle.tasselLatkanAnchorTab => [
      _rectPatch('patch_latkan_tab', style.label, inchToMm(1.5), inchToMm(1.75), 4, GrainType.straight, origin),
    ],
    PatchStyle.twinShoulderEpaulettes => [
      _polyPiece('patch_epaulette', style.label, [
        Vec2(0, 0), Vec2(inchToMm(3.5), 0), Vec2(inchToMm(4.1), inchToMm(0.95)),
        Vec2(inchToMm(3.5), inchToMm(1.9)), Vec2(0, inchToMm(1.9)),
      ], 2, origin),
    ],
    PatchStyle.none => const [],
  };
}

PatternPiece _rectPatch(
  String id,
  String name,
  double w,
  double h,
  int qty,
  GrainType grain,
  Vec2 origin,
) {
  final sa = math.min(inchToMm(0.25), math.min(w, h) * 0.25);
  return PatternPiece(
    id: id,
    name: name,
    cutContour: ContourPath(
      id: '${id}_cut',
      isClosed: true,
      segments: [
        LineSegment(Vec2.zero, Vec2(w, 0)),
        LineSegment(Vec2(w, 0), Vec2(w, h)),
        LineSegment(Vec2(w, h), Vec2(0, h)),
        LineSegment(Vec2(0, h), Vec2.zero),
      ],
    ),
    stitchContour: ContourPath(
      id: '${id}_stitch',
      isClosed: true,
      segments: [
        LineSegment(Vec2(sa, sa), Vec2(w - sa, sa)),
        LineSegment(Vec2(w - sa, sa), Vec2(w - sa, h - sa)),
        LineSegment(Vec2(w - sa, h - sa), Vec2(sa, h - sa)),
        LineSegment(Vec2(sa, h - sa), Vec2(sa, sa)),
      ],
    ),
    cutQuantity: qty,
    grainType: grain,
    grainline: Grainline(
      start: Vec2(w * 0.2, h * 0.5),
      end: Vec2(w * 0.8, h * 0.5),
      grainType: grain,
      label: grain == GrainType.crossBias45 ? '45° BIAS' : 'GRAINLINE',
    ),
    labelPosition: Vec2(w * 0.5, h * 0.5),
  ).translated(origin);
}

PatternPiece _polyPiece(String id, String name, List<Vec2> pts, int qty, Vec2 origin) {
  final cx = pts.fold(0.0, (s, p) => s + p.x) / pts.length;
  final cy = pts.fold(0.0, (s, p) => s + p.y) / pts.length;
  return PatternPiece(
    id: id,
    name: name,
    cutContour: ContourPath(
      id: '${id}_cut',
      isClosed: true,
      segments: [
        for (var i = 0; i < pts.length; i++) LineSegment(pts[i], pts[(i + 1) % pts.length]),
      ],
    ),
    cutQuantity: qty,
    labelPosition: Vec2(cx, cy),
  ).translated(origin);
}

PatternPiece _ovalPatch(String id, String name, double cx, double cy, double rx, double ry, int qty, Vec2 origin) {
  const k = 0.55228475;
  return PatternPiece(
    id: id,
    name: name,
    cutContour: ContourPath(
      id: '${id}_cut',
      isClosed: true,
      segments: [
        CubicSegment(CubicBezier(Vec2(cx, cy + ry), Vec2(cx + rx * k, cy + ry), Vec2(cx + rx, cy + ry * k), Vec2(cx + rx, cy))),
        CubicSegment(CubicBezier(Vec2(cx + rx, cy), Vec2(cx + rx, cy - ry * k), Vec2(cx + rx * k, cy - ry), Vec2(cx, cy - ry))),
        CubicSegment(CubicBezier(Vec2(cx, cy - ry), Vec2(cx - rx * k, cy - ry), Vec2(cx - rx, cy - ry * k), Vec2(cx - rx, cy))),
        CubicSegment(CubicBezier(Vec2(cx - rx, cy), Vec2(cx - rx, cy + ry * k), Vec2(cx - rx * k, cy + ry), Vec2(cx, cy + ry))),
      ],
    ),
    cutQuantity: qty,
    labelPosition: Vec2(cx, cy),
  ).translated(origin);
}

PatternPiece _hexPiece(String id, String name, double r, int qty, Vec2 origin) => _polyPiece(
  id,
  name,
  [
    for (var i = 0; i < 6; i++)
      Vec2(r + r * math.cos(math.pi * i / 3), r + r * math.sin(math.pi * i / 3)),
  ],
  qty,
  origin,
);

PatternPiece _scallopedStrip(String id, String name, double w, double h, Vec2 origin) {
  const lobes = 6;
  final segs = <PathSegment>[LineSegment(Vec2.zero, Vec2(w, 0)), LineSegment(Vec2(w, 0), Vec2(w, h))];
  final step = w / lobes;
  for (var i = lobes - 1; i >= 0; i--) {
    final x1 = (i + 1) * step;
    final x0 = i * step;
    segs.add(
      CubicSegment(
        CubicBezier(
          Vec2(x1, h),
          Vec2(x1 - step * 0.25, h + inchToMm(0.45)),
          Vec2(x0 + step * 0.25, h + inchToMm(0.45)),
          Vec2(x0, h),
        ),
      ),
    );
  }
  segs.add(LineSegment(Vec2(0, h), Vec2.zero));
  return PatternPiece(
    id: id,
    name: name,
    cutContour: ContourPath(id: '${id}_cut', isClosed: true, segments: segs),
    cutQuantity: 1,
    labelPosition: Vec2(w * 0.5, h * 0.5),
  ).translated(origin);
}

PatternPiece _uFramePiece(String id, String name, double w, double h, double bandMm, Vec2 origin) {
  final outer = [
    Vec2(0, h),
    Vec2(bandMm, h),
    Vec2(bandMm, bandMm * 1.1),
    Vec2(w - bandMm, bandMm * 1.1),
    Vec2(w - bandMm, h),
    Vec2(w, h),
    Vec2(w, 0),
    Vec2(0, 0),
  ];
  return _polyPiece(id, name, outer, 1, origin);
}
