import 'dart:math' as math;

import '../../ir/annotations.dart';
import '../../ir/contour_path.dart';
import '../../ir/pattern_piece.dart';
import '../../math/cubic_bezier.dart';
import '../../math/units.dart';
import '../../math/vec2.dart';
import '../blouse/blouse_helpers.dart';
import '../blouse/blouse_inputs.dart';
import 'sleeve_base.dart';

/// Parametric shaping profile for all `42` sleeve styles.
class SleeveShapeSpec {
  const SleeveShapeSpec({
    this.capLiftIn = 0.0,
    this.crownSpreadIn = 0.0,
    this.hemFlareFactor = 1.0,
    this.cuffHeightIn = 0.0,
    this.cuffLabel,
    this.hasMidBand = false,
    this.hasColdShoulderCutout = false,
    this.hasKeyholeCutout = false,
    this.hasMaggamFrame = false,
    this.hasPleatGuides = false,
    this.pleatCount = 0,
    this.hasForearmSlit = false,
    this.hasRuffleTiers = 0,
    this.isCircularFlounce = false,
    this.isCape = false,
    this.isBiasStrapOnly = false,
    this.isSingleDrape = false,
    this.isRaglan = false,
    this.isDolman = false,
  });

  final double capLiftIn;
  final double crownSpreadIn;
  final double hemFlareFactor;
  final double cuffHeightIn;
  final String? cuffLabel;
  final bool hasMidBand;
  final bool hasColdShoulderCutout;
  final bool hasKeyholeCutout;
  final bool hasMaggamFrame;
  final bool hasPleatGuides;
  final int pleatCount;
  final bool hasForearmSlit;
  final int hasRuffleTiers;
  final bool isCircularFlounce;
  final bool isCape;
  final bool isBiasStrapOnly;
  final bool isSingleDrape;
  final bool isRaglan;
  final bool isDolman;
}

/// Returns the accurate tailoring profile for any of the `42` [BasicSleeveStyle]s.
SleeveShapeSpec sleeveSpecFor(BasicSleeveStyle style) => switch (style) {
  BasicSleeveStyle.sleeveless => const SleeveShapeSpec(isBiasStrapOnly: true),
  BasicSleeveStyle.spaghettiStrap => const SleeveShapeSpec(isBiasStrapOnly: true),
  BasicSleeveStyle.bell => const SleeveShapeSpec(hemFlareFactor: 1.55),
  BasicSleeveStyle.angel => const SleeveShapeSpec(hemFlareFactor: 1.48),
  BasicSleeveStyle.bishop => const SleeveShapeSpec(
    hemFlareFactor: 1.38, cuffHeightIn: 1.75, cuffLabel: 'Bishop Wrist Cuff',
  ),
  BasicSleeveStyle.puff => const SleeveShapeSpec(
    capLiftIn: 1.6, crownSpreadIn: 1.4, hemFlareFactor: 1.18,
  ),
  BasicSleeveStyle.elbowPuff => const SleeveShapeSpec(
    capLiftIn: 2.0, crownSpreadIn: 1.9, hemFlareFactor: 1.25, cuffHeightIn: 2.0, cuffLabel: 'Elbow Puff Band',
  ),
  BasicSleeveStyle.megaPuff => const SleeveShapeSpec(
    capLiftIn: 2.75, crownSpreadIn: 2.6, hemFlareFactor: 1.30, cuffHeightIn: 1.25, cuffLabel: 'Mega Puff Band',
  ),
  BasicSleeveStyle.doublePuff => const SleeveShapeSpec(
    capLiftIn: 2.0, crownSpreadIn: 2.0, hemFlareFactor: 1.28, hasMidBand: true, cuffHeightIn: 1.25, cuffLabel: 'Double Puff Mid/Cuff Band',
  ),
  BasicSleeveStyle.victorian => const SleeveShapeSpec(
    capLiftIn: 2.5, crownSpreadIn: 2.3, hemFlareFactor: 1.48, cuffHeightIn: 3.5, cuffLabel: 'Victorian Button Cuff',
  ),
  BasicSleeveStyle.legOfMutton => const SleeveShapeSpec(
    capLiftIn: 3.0, crownSpreadIn: 2.6, hemFlareFactor: 0.92,
  ),
  BasicSleeveStyle.juliet => const SleeveShapeSpec(
    capLiftIn: 2.0, crownSpreadIn: 1.9, hemFlareFactor: 0.96, hasMidBand: true,
  ),
  BasicSleeveStyle.balloonBulb => const SleeveShapeSpec(
    capLiftIn: 0.5, crownSpreadIn: 0.5, hemFlareFactor: 1.72, cuffHeightIn: 1.25, cuffLabel: 'Balloon Elastic Cuff',
  ),
  BasicSleeveStyle.lantern => const SleeveShapeSpec(
    capLiftIn: 0.4, crownSpreadIn: 1.6, hemFlareFactor: 1.42, hasMidBand: true, cuffHeightIn: 1.5, cuffLabel: 'Lantern Cuff Band',
  ),
  BasicSleeveStyle.plieguesAccordion => const SleeveShapeSpec(
    capLiftIn: 1.2, crownSpreadIn: 2.2, hemFlareFactor: 1.68, hasMidBand: true, hasPleatGuides: true, pleatCount: 5, cuffHeightIn: 2.5, cuffLabel: 'Pliegues Tall Cuff',
  ),
  BasicSleeveStyle.boxPleatCap => const SleeveShapeSpec(
    capLiftIn: 0.75, crownSpreadIn: 1.0, hasPleatGuides: true, pleatCount: 2,
  ),
  BasicSleeveStyle.shirtCuffed => const SleeveShapeSpec(
    hemFlareFactor: 1.08, hasForearmSlit: true, hasPleatGuides: true, pleatCount: 2, cuffHeightIn: 2.25, cuffLabel: 'Shirt Button Cuff',
  ),
  BasicSleeveStyle.gauntletForearm => const SleeveShapeSpec(
    hemFlareFactor: 0.95, cuffHeightIn: 5.5, cuffLabel: 'Gauntlet Forearm Cuff',
  ),
  BasicSleeveStyle.bowTieCuff => const SleeveShapeSpec(
    hasForearmSlit: true, cuffHeightIn: 1.0, cuffLabel: 'Bow Tie-Cuff Strip',
  ),
  BasicSleeveStyle.smockedElastic => const SleeveShapeSpec(
    hemFlareFactor: 1.55, hasPleatGuides: true, pleatCount: 4,
  ),
  BasicSleeveStyle.elbowBell => const SleeveShapeSpec(
    hemFlareFactor: 1.65,
  ),
  BasicSleeveStyle.doubleTieredBell => const SleeveShapeSpec(
    hemFlareFactor: 1.72, hasRuffleTiers: 2,
  ),
  BasicSleeveStyle.umbrellaCircular => const SleeveShapeSpec(
    isCircularFlounce: true,
  ),
  BasicSleeveStyle.flutterButterfly => const SleeveShapeSpec(
    hemFlareFactor: 1.62, capLiftIn: 0.3,
  ),
  BasicSleeveStyle.singleRuffleFrill => const SleeveShapeSpec(
    hasRuffleTiers: 1,
  ),
  BasicSleeveStyle.doubleMultiTierRuffle => const SleeveShapeSpec(
    hasRuffleTiers: 2,
  ),
  BasicSleeveStyle.petal => const SleeveShapeSpec(
    hemFlareFactor: 1.24, hasPleatGuides: true, pleatCount: 2,
  ),
  BasicSleeveStyle.tulip => const SleeveShapeSpec(
    hemFlareFactor: 1.32, hasPleatGuides: true, pleatCount: 2,
  ),
  BasicSleeveStyle.coldShoulder => const SleeveShapeSpec(
    hasColdShoulderCutout: true,
  ),
  BasicSleeveStyle.slitOpenForearm => const SleeveShapeSpec(
    hasForearmSlit: true,
  ),
  BasicSleeveStyle.keyholeSleeve => const SleeveShapeSpec(
    hasKeyholeCutout: true, cuffHeightIn: 1.25, cuffLabel: 'Keyhole Cuff Band',
  ),
  BasicSleeveStyle.oneShoulderDrape => const SleeveShapeSpec(
    isSingleDrape: true,
  ),
  BasicSleeveStyle.maggamFramedElbow => const SleeveShapeSpec(
    hasMaggamFrame: true,
  ),
  BasicSleeveStyle.capeMiniCloak => const SleeveShapeSpec(
    isCape: true,
  ),
  BasicSleeveStyle.dolmanBatwing => const SleeveShapeSpec(
    isDolman: true, hemFlareFactor: 1.35, crownSpreadIn: 1.8,
  ),
  BasicSleeveStyle.kimonoRaglan => const SleeveShapeSpec(
    isRaglan: true, capLiftIn: 0.75, crownSpreadIn: 0.6,
  ),
  _ => const SleeveShapeSpec(),
};

/// True when a sleeve uses slash-and-spread crown fullness (gathers/pleats)
/// that must be separated from ordinary set-in fit ease (`0.5"–0.75"`).
bool isGatheredSleeveCrown(BasicSleeveStyle style) {
  final spec = sleeveSpecFor(style);
  return spec.crownSpreadIn > 0.25 || spec.capLiftIn > 0.25;
}

/// Allowed `capArc - armholeArc` envelope: flat set-in sleeves stay within
/// `1.75"`, while puff/pleated/gathered crowns carry extra fullness to gather.
double sleeveMaxEaseMm(BasicSleeveStyle style) =>
    isGatheredSleeveCrown(style) ? inchToMm(12.0) : inchToMm(1.75);

/// Builds the full list of sleeve-related [PatternPiece]s for [request.sleeveStyle]
/// (`0–2` pieces: sleeve + optional cuff/band/flounce/drape/bias strip).
List<PatternPiece> buildSleevePieces({
  required BlouseDraftRequest request,
  required BlouseDerivedMetrics metrics,
  Vec2 origin = Vec2.zero,
}) {
  final style = request.sleeveStyle;
  final spec = sleeveSpecFor(style);

  if (spec.isBiasStrapOnly) {
    final isSpaghetti = style == BasicSleeveStyle.spaghettiStrap;
    final lenMm = isSpaghetti ? inchToMm(16.0) : math.max(inchToMm(14.0), metrics.totalArmholeArcMm + inchToMm(2.0));
    final hMm = isSpaghetti ? inchToMm(1.25) : inchToMm(1.5);
    return [
      _buildRectStripPiece(
        id: isSpaghetti ? 'spaghetti_strap' : 'armhole_bias_facing',
        name: isSpaghetti ? 'Spaghetti Strap Strip' : 'Armhole Bias Facing',
        widthMm: lenMm,
        heightMm: hMm,
        cutQty: 2,
        grainType: GrainType.crossBias45,
        origin: origin,
      ),
    ];
  }

  if (spec.isSingleDrape) {
    final anchorW = math.max(inchToMm(5.5), metrics.effectiveHalfShoulderMm * 1.15);
    return [
      _buildDrapeWaterfallPiece(
        anchorW: anchorW,
        dropLenMm: inchToMm(22.0),
        origin: origin,
      ),
    ];
  }

  if (spec.isCircularFlounce || spec.isCape) {
    final innerR = spec.isCape
        ? math.max(inchToMm(2.8), metrics.neckTopXMm * 0.95)
        : math.max(inchToMm(2.0), request.measurements.middleHandRoundMm / (2 * math.pi));
    final outerR = innerR + inchToMm(spec.isCape ? 9.5 : 6.0);
    return [
      _buildCircularFlouncePiece(
        id: spec.isCape ? 'cape_mini_cloak' : 'umbrella_flounce',
        name: style.label,
        innerRadiusMm: innerR,
        outerRadiusMm: outerR,
        cutQty: spec.isCape ? 1 : 2,
        origin: origin,
      ),
    ];
  }

  final primary = buildBaseSleevePiece(
    request: request,
    metrics: metrics,
    origin: origin,
  );
  final enriched = _annotateSleeveFeatures(primary, style, spec);
  final pieces = <PatternPiece>[enriched];

  // Companion cuff / band / ruffle strip
  final pBox = enriched.boundingBox();
  if (spec.cuffHeightIn > 0 && spec.cuffLabel != null) {
    // Bow Tie-Cuff needs extra ribbon tails (`+14"` = 7" per side) to actually tie a bow.
    final baseLen = math.max(inchToMm(7.5), request.measurements.sleeveRoundMm + inchToMm(1.0));
    final cuffLen = style == BasicSleeveStyle.bowTieCuff
        ? baseLen + inchToMm(14.0)
        : baseLen;
    pieces.add(
      _buildRectStripPiece(
        id: 'sleeve_cuff',
        name: spec.cuffLabel!,
        widthMm: cuffLen,
        heightMm: inchToMm(spec.cuffHeightIn) + inchToMm(0.75),
        cutQty: 2,
        grainType: GrainType.straight,
        origin: Vec2(pBox.maxX + inchToMm(1.25), origin.y),
      ),
    );
  } else if (spec.hasRuffleTiers > 0) {
    final ruffleLen = math.max(inchToMm(12.0), request.measurements.sleeveRoundMm * 1.9);
    pieces.add(
      _buildRectStripPiece(
        id: 'sleeve_ruffle_strip',
        name: '${style.label} Strip',
        widthMm: ruffleLen,
        heightMm: inchToMm(2.75),
        cutQty: 2 * spec.hasRuffleTiers,
        grainType: GrainType.straight,
        origin: Vec2(pBox.maxX + inchToMm(1.25), origin.y),
      ),
    );
  }

  return pieces;
}

PatternPiece _annotateSleeveFeatures(
  PatternPiece piece,
  BasicSleeveStyle style,
  SleeveShapeSpec spec,
) {
  final box = piece.boundingBox();
  final cx = (box.minX + box.maxX) / 2.0;
  final w = box.width;
  final h = box.height;
  final cutouts = <ContourPath>[...piece.internalCutouts];
  final lines = <ContourPath>[...piece.internalLines];
  final holes = <Vec2>[...piece.drillHoles];

  if (spec.hasColdShoulderCutout && h > inchToMm(5.0) && w > inchToMm(5.0)) {
    final rx = math.min(inchToMm(1.4), w * 0.16);
    final ry = math.min(inchToMm(1.05), h * 0.16);
    final cy = box.maxY - math.max(ry + inchToMm(1.25), h * 0.25);
    cutouts.add(_ovalCutout('cold_shoulder_cutout', cx, cy, rx, ry));
  }

  if (spec.hasKeyholeCutout && h > inchToMm(5.5) && w > inchToMm(4.5)) {
    final rx = math.min(inchToMm(0.85), w * 0.12);
    final ry = math.min(inchToMm(1.15), h * 0.16);
    final cy = box.minY + math.max(ry + inchToMm(1.5), h * 0.30);
    cutouts.add(_ovalCutout('sleeve_keyhole_cutout', cx, cy, rx, ry));
  }

  if (spec.hasMidBand) {
    final bandY = box.minY + h * 0.45;
    lines.add(
      ContourPath(
        id: 'mid_gather_band_line',
        isClosed: false,
        segments: [
          LineSegment(Vec2(cx - w * 0.32, bandY), Vec2(cx + w * 0.32, bandY)),
        ],
      ),
    );
  }

  if (spec.hasPleatGuides && spec.pleatCount > 0) {
    final count = spec.pleatCount;
    // Keep box-pleat cap folds centered strictly around the crown apex so guides
    // never poke out through the sloped shoulder cap, and keep Pliegues accordion
    // pleats strictly inside the lower lantern balloon below the elbow join.
    final spreadFrac = style == BasicSleeveStyle.boxPleatCap ? 0.16 : 0.42;
    final botPad = style == BasicSleeveStyle.plieguesAccordion
        ? math.min(inchToMm(0.75), h * 0.10)
        : math.min(inchToMm(1.0), h * 0.20);
    final topPad = style == BasicSleeveStyle.boxPleatCap
        ? math.min(inchToMm(0.75), h * 0.18)
        : style == BasicSleeveStyle.plieguesAccordion
            ? h * 0.57
            : style == BasicSleeveStyle.shirtCuffed
                ? math.max(h * 0.72, h - inchToMm(3.75))
                : math.min(inchToMm(2.0), h * 0.30);
    for (var i = 0; i < count; i++) {
      final frac = count == 1 ? 0.5 : i / (count - 1);
      final x = cx + (frac - 0.5) * (w * spreadFrac);
      lines.add(
        ContourPath(
          id: 'pleat_line_$i',
          isClosed: false,
          segments: [
            LineSegment(
              Vec2(x, box.minY + botPad),
              Vec2(x, box.maxY - topPad),
            ),
          ],
        ),
      );
    }
  }

  if (spec.hasForearmSlit) {
    final slitTop = box.minY +
        (style == BasicSleeveStyle.shirtCuffed
            ? math.min(h * 0.25, inchToMm(4.25))
            : style == BasicSleeveStyle.bowTieCuff
                ? math.min(h * 0.30, inchToMm(3.25))
                : math.min(h * 0.58, inchToMm(8.5)));
    lines.add(
      ContourPath(
        id: 'forearm_slit_guide',
        isClosed: false,
        segments: [
          LineSegment(
            Vec2(cx, box.minY + inchToMm(0.5)),
            Vec2(cx, slitTop),
          ),
        ],
      ),
    );
    holes.add(Vec2(cx, slitTop));
  }

  // Smocked elastic shirring row guides across lower forearm band
  if (style == BasicSleeveStyle.smockedElastic && h > inchToMm(5.0)) {
    for (var i = 0; i < 3; i++) {
      final rowY = box.minY + inchToMm(1.0 + i * 0.65);
      lines.add(
        ContourPath(
          id: 'smocking_row_$i',
          isClosed: false,
          segments: [
            LineSegment(Vec2(cx - w * 0.30, rowY), Vec2(cx + w * 0.30, rowY)),
          ],
        ),
      );
    }
  }

  if (spec.hasMaggamFrame && w > inchToMm(5.0) && h > inchToMm(5.0)) {
    final padX = w * 0.24;
    final yBot = box.minY + inchToMm(1.25);
    final yTop = box.maxY - inchToMm(2.25);
    if (yTop > yBot + inchToMm(1.5)) {
      lines.add(
        ContourPath(
          id: 'maggam_safe_frame',
          isClosed: true,
          segments: [
            LineSegment(Vec2(cx - padX, yBot), Vec2(cx + padX, yBot)),
            LineSegment(Vec2(cx + padX, yBot), Vec2(cx + padX * 0.85, yTop)),
            LineSegment(Vec2(cx + padX * 0.85, yTop), Vec2(cx - padX * 0.85, yTop)),
            LineSegment(Vec2(cx - padX * 0.85, yTop), Vec2(cx - padX, yBot)),
          ],
        ),
      );
    }
  }

  return PatternPiece(
    id: piece.id,
    name: piece.name,
    cutContour: piece.cutContour,
    stitchContour: piece.stitchContour,
    cutQuantity: piece.cutQuantity,
    isCutOnFold: piece.isCutOnFold,
    isMirroredPair: piece.isMirroredPair,
    grainType: piece.grainType,
    internalCutouts: cutouts,
    internalLines: lines,
    foldEdges: piece.foldEdges,
    darts: piece.darts,
    notches: piece.notches,
    drillHoles: holes,
    grainline: piece.grainline,
    anchors: piece.anchors,
    dimensions: piece.dimensions,
    labelPosition: piece.labelPosition,
  );
}

ContourPath _ovalCutout(String id, double cx, double cy, double rx, double ry) {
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

PatternPiece _buildRectStripPiece({
  required String id,
  required String name,
  required double widthMm,
  required double heightMm,
  required int cutQty,
  required GrainType grainType,
  required Vec2 origin,
}) {
  final sa = math.min(inchToMm(0.375), heightMm * 0.25);
  final cut = ContourPath(
    id: '${id}_cut',
    isClosed: true,
    segments: [
      LineSegment(Vec2.zero, Vec2(widthMm, 0)),
      LineSegment(Vec2(widthMm, 0), Vec2(widthMm, heightMm)),
      LineSegment(Vec2(widthMm, heightMm), Vec2(0, heightMm)),
      LineSegment(Vec2(0, heightMm), Vec2.zero),
    ],
  );
  final stitch = ContourPath(
    id: '${id}_stitch',
    isClosed: true,
    segments: [
      LineSegment(Vec2(sa, sa), Vec2(widthMm - sa, sa)),
      LineSegment(Vec2(widthMm - sa, sa), Vec2(widthMm - sa, heightMm - sa)),
      LineSegment(Vec2(widthMm - sa, heightMm - sa), Vec2(sa, heightMm - sa)),
      LineSegment(Vec2(sa, heightMm - sa), Vec2(sa, sa)),
    ],
  );
  return PatternPiece(
    id: id,
    name: name,
    cutContour: cut,
    stitchContour: stitch,
    cutQuantity: cutQty,
    grainType: grainType,
    grainline: Grainline(
      start: Vec2(widthMm * 0.2, heightMm * 0.5),
      end: Vec2(widthMm * 0.8, heightMm * 0.5),
      grainType: grainType,
      label: grainType == GrainType.crossBias45 ? '45° BIAS' : 'GRAINLINE',
    ),
    labelPosition: Vec2(widthMm * 0.5, heightMm * 0.5),
  ).translated(origin);
}

PatternPiece _buildDrapeWaterfallPiece({
  required double anchorW,
  required double dropLenMm,
  required Vec2 origin,
}) {
  final sa = inchToMm(0.375);
  final babyHem = inchToMm(0.25);
  final flareX = anchorW * 1.92;
  final tipY = inchToMm(3.5);
  final outerCut = CubicBezier(
    Vec2(anchorW, dropLenMm),
    Vec2(anchorW * 1.48, dropLenMm * 0.72),
    Vec2(flareX * 0.96, dropLenMm * 0.34),
    Vec2(flareX, tipY),
  );
  final outerStitch = CubicBezier(
    Vec2(anchorW - sa, dropLenMm - sa),
    Vec2(anchorW * 1.48 - babyHem, dropLenMm * 0.72 - babyHem),
    Vec2(flareX * 0.96 - babyHem, dropLenMm * 0.34 + babyHem),
    Vec2(flareX - babyHem * 1.2, tipY + babyHem * 0.8),
  );
  final cut = ContourPath(
    id: 'one_shoulder_drape_cut',
    isClosed: true,
    segments: [
      LineSegment(Vec2(0, dropLenMm), Vec2(anchorW, dropLenMm)),
      CubicSegment(outerCut),
      LineSegment(Vec2(flareX, tipY), Vec2(0, 0)),
      LineSegment(Vec2(0, 0), Vec2(0, dropLenMm)),
    ],
  );
  final stitch = ContourPath(
    id: 'one_shoulder_drape_stitch',
    isClosed: true,
    segments: [
      LineSegment(Vec2(sa, dropLenMm - sa), Vec2(anchorW - sa, dropLenMm - sa)),
      CubicSegment(outerStitch),
      LineSegment(
        Vec2(flareX - babyHem * 1.2, tipY + babyHem * 0.8),
        Vec2(sa, babyHem),
      ),
      LineSegment(Vec2(sa, babyHem), Vec2(sa, dropLenMm - sa)),
    ],
  );
  return PatternPiece(
    id: 'one_shoulder_drape',
    name: 'One-Shoulder Drape',
    cutContour: cut,
    stitchContour: stitch,
    cutQuantity: 1,
    grainType: GrainType.crossBias45,
    grainline: Grainline(
      start: Vec2(anchorW * 0.45, dropLenMm * 0.3),
      end: Vec2(anchorW * 0.9, dropLenMm * 0.72),
      grainType: GrainType.crossBias45,
      label: '45° BIAS',
    ),
    labelPosition: Vec2(anchorW * 0.65, dropLenMm * 0.55),
  ).translated(origin);
}

PatternPiece _buildCircularFlouncePiece({
  required String id,
  required String name,
  required double innerRadiusMm,
  required double outerRadiusMm,
  required int cutQty,
  required Vec2 origin,
}) {
  // Half-circle sector (π rad) cut on fold — subtract SA on the CONCAVE inner
  // opening (`cutInR = innerRadiusMm - sa`) so stitched opening matches exact
  // arm/neck circumference with zero stretching/looseness!
  final sa = inchToMm(0.375);
  final babyHem = inchToMm(0.25);
  final cutInR = math.max(inchToMm(0.5), innerRadiusMm - sa);
  final cutOutR = outerRadiusMm + babyHem;
  const steps = 24;

  ContourPath sector(String pathId, double inR, double outR) {
    final outerPts = [
      for (var i = 0; i <= steps; i++)
        Vec2(
          outR * math.cos(math.pi * i / steps),
          outR * math.sin(math.pi * i / steps),
        ),
    ];
    final innerPts = [
      for (var i = steps; i >= 0; i--)
        Vec2(
          inR * math.cos(math.pi * i / steps),
          inR * math.sin(math.pi * i / steps),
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
    return ContourPath(id: pathId, isClosed: true, segments: segs)
        .translated(Vec2(cutOutR, 0));
  }

  return PatternPiece(
    id: id,
    name: name,
    cutContour: sector('${id}_cut', cutInR, cutOutR),
    stitchContour: sector('${id}_stitch', innerRadiusMm, outerRadiusMm),
    cutQuantity: cutQty,
    isCutOnFold: true,
    grainType: GrainType.straight,
    foldEdges: [
      FoldEdge(
        start: Vec2(0, 0),
        end: Vec2(cutOutR - cutInR, 0),
      ),
    ],
    grainline: Grainline(
      start: Vec2(outerRadiusMm, innerRadiusMm + inchToMm(0.5)),
      end: Vec2(outerRadiusMm, outerRadiusMm - inchToMm(0.5)),
      label: 'COMPASS RADIUS',
    ),
    labelPosition: Vec2(outerRadiusMm, (innerRadiusMm + outerRadiusMm) * 0.5),
  ).translated(origin);
}
