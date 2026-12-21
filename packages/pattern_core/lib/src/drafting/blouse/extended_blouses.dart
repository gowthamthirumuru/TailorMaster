import 'dart:math' as math;

import '../../ir/annotations.dart';
import '../../ir/contour_path.dart';
import '../../ir/pattern_document.dart';
import '../../ir/pattern_piece.dart';
import '../../math/cubic_bezier.dart';
import '../../math/units.dart';
import '../../math/vec2.dart';
import '../../validation/geometry_validator.dart';
import 'blouse_inputs.dart';
import 'double_katori_blouse.dart';
import 'four_dart_blouse.dart';
import 'katori_blouse.dart';
import 'modern_neck_blouses.dart';
import 'princess_blouse.dart';
import 'sabyasachi_blouse.dart';
import 'shoulder_princess_blouse.dart';
import 'structured_blouses.dart';
import 'three_dart_blouse.dart';

/// Dispatches any of the `22` extended blouse families & `5` ★ signatures
/// onto real base parametric blocks plus family-specific true contoured
/// builders, boning rails, eyelets, yokes, bias grain rules, and peplum skirts.
PatternDocument draftExtendedBlouse(BlouseDraftRequest request) {
  // Route dedicated true-contour multi-panel / neck-altering builders directly.
  switch (request.family) {
    case BlouseFamily.doubleKatori:
      return draftDoubleKatoriBlouse(request);
    case BlouseFamily.doubleYokeKatori:
      return draftDoubleKatoriBlouse(request, includeUpperShoulderYoke: true);
    case BlouseFamily.shoulderPrincess:
      return draftShoulderPrincessBlouse(request);
    case BlouseFamily.corsetBustier:
    case BlouseFamily.angrakhaWrap:
    case BlouseFamily.longlineJacket:
      return draftStructuredBlouse(request);
    case BlouseFamily.halterCholi:
    case BlouseFamily.offShoulderBardot:
    case BlouseFamily.oneShoulderAsymmetric:
    case BlouseFamily.tubeStrapless:
      return draftModernNeckBlouse(request);
    default:
      break;
  }

  final m = request.measurements;
  final c = request.customization;

  // Base block selection + targeted parametric customization overrides.
  final baseReq = switch (request.family) {
    BlouseFamily.crossCutThreeDart => _cloneReq(
      request,
      family: BlouseFamily.threeDart,
      customization: c.copyWith(cutGrain: GrainType.crossBias45),
    ),
    BlouseFamily.straightCutFourDart => _cloneReq(
      request,
      family: BlouseFamily.fourDart,
      customization: c.copyWith(cutGrain: GrainType.straight),
    ),
    BlouseFamily.madrasiBelt => _cloneReq(
      request,
      family: BlouseFamily.threeDart,
      hasPatti: true,
      customization: c.copyWith(
        pattiHookSideHeightMm: c.pattiHookSideHeightMm ?? inchToMm(4.5),
        pattiStitchSideHeightMm: c.pattiStitchSideHeightMm ?? inchToMm(1.25),
      ),
    ),
    BlouseFamily.keralaPlain => _cloneReq(
      request,
      family: BlouseFamily.threeDart,
      hasPatti: false,
    ),
    BlouseFamily.shoulderPrincess ||
    BlouseFamily.triPanelBustier ||
    BlouseFamily.corsetBustier ||
    BlouseFamily.peplum ||
    BlouseFamily.longlineJacket ||
    BlouseFamily.halterCholi ||
    BlouseFamily.offShoulderBardot ||
    BlouseFamily.oneShoulderAsymmetric ||
    BlouseFamily.tubeStrapless ||
    BlouseFamily.lotusPanelPrincess ||
    BlouseFamily.sculptedSweetheartBustier ||
    BlouseFamily.splitBackCorsetCholi => _cloneReq(
      request,
      family: BlouseFamily.princess,
      customization: (request.family == BlouseFamily.paddedBraCut ||
              request.family == BlouseFamily.tubeStrapless ||
              request.family == BlouseFamily.sculptedSweetheartBustier ||
              request.family == BlouseFamily.triPanelBustier)
          ? c.copyWith(paddedCups: true)
          : c,
    ),
    BlouseFamily.paddedBraCut => _cloneReq(
      request,
      family: BlouseFamily.princess,
      customization: c.copyWith(paddedCups: true),
    ),
    BlouseFamily.doubleKatori ||
    BlouseFamily.doubleYokeKatori => _cloneReq(
      request,
      family: BlouseFamily.katori,
      hasPatti: true,
    ),
    BlouseFamily.angrakhaWrap ||
    BlouseFamily.tieBackCholi => _cloneReq(
      request,
      family: BlouseFamily.threeDart,
      hasPatti: false,
    ),
    BlouseFamily.asymmetricPleatedSabyasachi => _cloneReq(
      request,
      family: BlouseFamily.sabyasachi,
      hasPatti: true,
      customization: c.copyWith(paddedCups: true),
    ),
    _ => request,
  };

  final baseDoc = switch (baseReq.family) {
    BlouseFamily.threeDart => draftThreeDartBlouse(baseReq),
    BlouseFamily.fourDart => draftFourDartBlouse(baseReq),
    BlouseFamily.princess => draftPrincessBlouse(baseReq),
    BlouseFamily.katori => draftKatoriBlouse(baseReq),
    BlouseFamily.sabyasachi => draftSabyasachiBlouse(baseReq),
    _ => draftThreeDartBlouse(baseReq),
  };

  // Compute safe right-hand staging origin excluding long horizontal bias_strip
  // so extra designer panels nest compactly alongside the blouse pieces.
  var maxRight = 0.0;
  for (final p in baseDoc.pieces) {
    if (p.id == 'bias_strip') continue;
    maxRight = math.max(maxRight, p.boundingBox().maxX);
  }
  var extraX = maxRight + inchToMm(1.5);
  Vec2 nextOrigin(double w) {
    final o = Vec2(extraX, inchToMm(1.5));
    extraX += w + inchToMm(1.25);
    return o;
  }

  final pieces = <PatternPiece>[];
  final extraPieces = <PatternPiece>[];

  for (final piece in baseDoc.pieces) {
    pieces.add(_enrichPieceForFamily(piece, request.family));
  }

  // Family-specific additional structural pieces (real cuttable contours!).
  switch (request.family) {
    case BlouseFamily.doubleKatori:
    case BlouseFamily.doubleYokeKatori:
      final kW = math.max(inchToMm(5.5), m.centerChestMm / 6.0 + inchToMm(2.0));
      extraPieces.add(
        _rectPiece(
          'lower_katori_cradle',
          'Lower Katori Cradle',
          kW,
          inchToMm(2.75),
          2,
          GrainType.straight,
          nextOrigin(kW),
        ),
      );
      if (request.family == BlouseFamily.doubleYokeKatori) {
        final yW = math.max(inchToMm(7.5), m.upperChestMm / 4.0);
        extraPieces.add(
          _rectPiece(
            'upper_shoulder_yoke',
            'Contrast Upper Yoke',
            yW,
            inchToMm(2.6),
            2,
            GrainType.straight,
            nextOrigin(yW),
          ),
        );
      }
    case BlouseFamily.peplum:
      final pepLen = request.peplumLengthMm ?? inchToMm(6.5);
      final rWaist = math.max(inchToMm(3.5), m.waistMm / (2.0 * math.pi));
      final peplumPiece = _buildPeplumHalfCircle(
        innerR: rWaist,
        outerR: rWaist + pepLen,
        origin: nextOrigin((rWaist + pepLen) * 2.0),
      );
      extraPieces.add(peplumPiece);
    case BlouseFamily.longlineJacket:
      final extMm = request.jacketExtensionMm ?? inchToMm(3.5);
      extraPieces.add(
        _rectPiece(
          'jacket_front_facing',
          'Jacket Front Facing',
          inchToMm(2.5),
          m.lengthMm + extMm,
          2,
          GrainType.straight,
          nextOrigin(inchToMm(2.5)),
        ),
      );
    case BlouseFamily.corsetBustier:
    case BlouseFamily.splitBackCorsetCholi:
      extraPieces.add(
        _rectPiece(
          'corset_modesty_panel',
          'Modesty / Lacing Panel',
          inchToMm(4.0),
          math.max(inchToMm(7.0), m.lengthMm * 0.65),
          1,
          GrainType.straight,
          nextOrigin(inchToMm(4.0)),
        ),
      );
      if (request.family == BlouseFamily.splitBackCorsetCholi) {
        final yW = math.max(inchToMm(6.0), m.fullShoulderMm / 2.0);
        extraPieces.add(
          _contouredYokePiece(
            id: 'split_back_upper_yoke',
            name: 'Upper Nape Button Yoke',
            width: yW,
            height: inchToMm(3.0),
            neckDropMm: inchToMm(1.15),
            qty: 2,
            origin: nextOrigin(yW),
          ),
        );
      }
    case BlouseFamily.angrakhaWrap:
      final wrapW = math.max(inchToMm(7.5), m.centerChestMm / 4.0 + inchToMm(2.5));
      extraPieces.add(
        _rectPiece(
          'angrakha_overlap_flap',
          'Outer Wrap Overlap Flap',
          wrapW,
          math.max(inchToMm(10.0), m.lengthMm * 0.85),
          1,
          GrainType.straight,
          nextOrigin(wrapW),
        ),
      );
    case BlouseFamily.tieBackCholi:
      extraPieces.add(
        _taperedTiePiece(
          id: 'choli_tie_strap',
          name: 'Tie-Back Choli Dori',
          lengthMm: inchToMm(18.0),
          baseWidthMm: inchToMm(1.5),
          tipWidthMm: inchToMm(0.95),
          qty: 4,
          origin: nextOrigin(inchToMm(18.0)),
        ),
      );
    case BlouseFamily.offShoulderBardot:
      final bandLen = math.max(inchToMm(9.0), m.middleHandRoundMm + inchToMm(1.5));
      extraPieces.add(
        _rectPiece(
          'bardot_bicep_band',
          'Off-Shoulder Bicep Band',
          bandLen,
          inchToMm(2.5),
          2,
          GrainType.straight,
          nextOrigin(bandLen),
        ),
      );
    case BlouseFamily.asymmetricPleatedSabyasachi:
      final dW = math.max(inchToMm(7.0), m.centerChestMm / 4.0 + inchToMm(1.5));
      extraPieces.add(
        _contouredDrapePiece(
          id: 'asymmetric_pleat_drape',
          name: 'Pleated Drape Overlay',
          width: dW,
          height: math.max(inchToMm(8.5), m.lengthMm * 0.72),
          origin: nextOrigin(dW),
        ),
      );
    default:
      break;
  }

  final allPieces = [...pieces, ...extraPieces];
  return PatternDocument(
    id: request.id,
    title: request.displayTitle,
    garmentCategory: 'blouse',
    templateId: request.templateId,
    formulaVersion: '2.0.0',
    pieces: allPieces,
    diagnostics: [
      ...baseDoc.diagnostics.where((d) => d.field == null || !allPieces.any((p) => p.id == d.field)),
      ...allPieces.expand((pc) => validatePatternPiece(pc)),
    ],
    computedMetricsMm: baseDoc.computedMetricsMm,
    metadata: {
      ...baseDoc.metadata,
      'family': request.family.name,
      'catalogFamilyLabel': request.family.label,
      if (request.peplumLengthMm != null)
        'peplumLengthMm': request.peplumLengthMm!.toStringAsFixed(1),
      if (request.jacketExtensionMm != null)
        'jacketExtensionMm': request.jacketExtensionMm!.toStringAsFixed(1),
    },
  );
}

PatternPiece _enrichPieceForFamily(PatternPiece piece, BlouseFamily family) {
  final box = piece.boundingBox();
  final lines = <ContourPath>[...piece.internalLines];
  final holes = <Vec2>[...piece.drillHoles];
  var cutQty = piece.cutQuantity;
  var onFold = piece.isCutOnFold;

  final isFront = piece.id.contains('front') ||
      piece.id.contains('center_front') ||
      piece.id == 'princess_center' ||
      piece.id == 'princess_side';
  final isBack = piece.id == 'back';

  // Asymmetric unfolded warning: never mirror-cut on fold.
  if (isFront &&
      (family == BlouseFamily.angrakhaWrap ||
          family == BlouseFamily.oneShoulderAsymmetric)) {
    cutQty = 1;
    onFold = false;
  }

  // Vertical boning channels & grommet marks.
  if ((isFront || isBack) &&
      (family == BlouseFamily.triPanelBustier ||
          family == BlouseFamily.corsetBustier ||
          family == BlouseFamily.tubeStrapless ||
          family == BlouseFamily.sculptedSweetheartBustier ||
          family == BlouseFamily.splitBackCorsetCholi)) {
    for (final frac in [0.28, 0.56]) {
      final bx = box.minX + box.width * frac;
      lines.add(
        ContourPath(
          id: 'boning_rail_${piece.id}_${(frac * 100).round()}',
          isClosed: false,
          segments: [
            LineSegment(
              Vec2(bx, box.minY + inchToMm(1.0)),
              Vec2(bx, box.minY + math.min(box.height * 0.66, inchToMm(7.5))),
            ),
          ],
        ),
      );
    }
    if (isBack &&
        (family == BlouseFamily.corsetBustier ||
            family == BlouseFamily.splitBackCorsetCholi)) {
      final gx = box.minX + inchToMm(0.6);
      for (var i = 0; i < 5; i++) {
        holes.add(Vec2(gx, box.minY + inchToMm(1.5) + i * inchToMm(0.95)));
      }
    }
  }

  // Woven gold Kasavu zari border datum lines on Kerala Plain (Back, Front & Sleeve hem).
  if (family == BlouseFamily.keralaPlain &&
      (isBack || isFront || piece.id.contains('sleeve'))) {
    final sBox = piece.stitchContour?.boundingBox() ?? box;
    final yOff = piece.id.contains('sleeve') ? inchToMm(0.75) : inchToMm(1.0);
    var x0 = sBox.minX;
    var x1 = sBox.maxX;
    var datumY = sBox.minY + math.min(yOff, sBox.height * 0.35);
    // Clamp sleeve zari datum exactly inside tapered side seams at datumY.
    if (piece.id.contains('sleeve') && piece.stitchContour != null) {
      final hits = <double>[];
      for (final seg in piece.stitchContour!.segments.whereType<LineSegment>()) {
        final minSy = math.min(seg.start.y, seg.end.y);
        final maxSy = math.max(seg.start.y, seg.end.y);
        if (maxSy - minSy > 1e-3 && datumY >= minSy && datumY <= maxSy) {
          final t = (datumY - seg.start.y) / (seg.end.y - seg.start.y);
          hits.add(seg.start.x + (seg.end.x - seg.start.x) * t);
        }
      }
      if (hits.length >= 2) {
        hits.sort();
        x0 = hits.first;
        x1 = hits.last;
      }
    }
    lines.add(
      ContourPath(
        id: 'zari_border_datum_${piece.id}',
        isClosed: false,
        segments: [LineSegment(Vec2(x0, datumY), Vec2(x1, datumY))],
      ),
    );
  }

  // Off-shoulder 8–12 cm drop datum line.
  if ((isFront || isBack) && family == BlouseFamily.offShoulderBardot) {
    final dropY = box.maxY - inchToMm(3.4);
    lines.add(
      ContourPath(
        id: 'bardot_grip_line_${piece.id}',
        isClosed: false,
        segments: [
          LineSegment(Vec2(box.minX + inchToMm(0.5), dropY), Vec2(box.maxX - inchToMm(1.5), dropY)),
        ],
      ),
    );
  }

  // Shoulder-princess seam cue line.
  if (isFront && family == BlouseFamily.shoulderPrincess) {
    lines.add(
      ContourPath(
        id: 'shoulder_princess_guide',
        isClosed: false,
        segments: [
          LineSegment(
            Vec2(box.minX + box.width * 0.45, box.minY + inchToMm(0.75)),
            Vec2(box.minX + box.width * 0.48, box.maxY - inchToMm(0.75)),
          ),
        ],
      ),
    );
  }

  // True curved Lotus petal piping seam strictly on center front panel.
  if (piece.id == 'princess_center' && family == BlouseFamily.lotusPanelPrincess) {
    final sBox = piece.stitchContour?.boundingBox() ?? box;
    final p0 = Vec2(sBox.minX + inchToMm(0.1), sBox.minY + inchToMm(0.15));
    final p3 = Vec2(sBox.maxX - inchToMm(0.15), sBox.minY + math.min(sBox.height * 0.42, inchToMm(4.2)));
    final lotusCurve = CubicBezier(
      p0,
      Vec2(p0.x + sBox.width * 0.42, p0.y + (p3.y - p0.y) * 0.85),
      Vec2(p3.x - sBox.width * 0.25, p3.y + inchToMm(0.6)),
      p3,
    );
    lines.add(
      ContourPath(
        id: 'lotus_piping_guide',
        isClosed: false,
        segments: [CubicSegment(lotusCurve)],
      ),
    );
  }

  return PatternPiece(
    id: piece.id,
    name: piece.name,
    cutContour: piece.cutContour,
    stitchContour: piece.stitchContour,
    cutQuantity: cutQty,
    isCutOnFold: onFold,
    isMirroredPair: piece.isMirroredPair,
    grainType: piece.grainType,
    internalCutouts: piece.internalCutouts,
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

BlouseDraftRequest _cloneReq(
  BlouseDraftRequest req, {
  required BlouseFamily family,
  bool? hasPatti,
  BlouseCustomization? customization,
}) => BlouseDraftRequest(
  id: req.id,
  title: req.title,
  measurements: req.measurements,
  family: family,
  opening: req.opening,
  hasPatti: hasPatti ?? req.hasPatti,
  sleeveStyle: req.sleeveStyle,
  frontNeckStyle: req.frontNeckStyle,
  backNeckStyle: req.backNeckStyle,
  collarStyle: req.collarStyle,
  backDropStyle: req.backDropStyle,
  patchStyle: req.patchStyle,
  peplumLengthMm: req.peplumLengthMm,
  jacketExtensionMm: req.jacketExtensionMm,
  customization: customization ?? req.customization,
  fitPreset: req.fitPreset,
);

PatternPiece _rectPiece(
  String id,
  String name,
  double w,
  double h,
  int qty,
  GrainType grain,
  Vec2 origin,
) {
  final sa = math.min(inchToMm(0.375), math.min(w, h) * 0.2);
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

PatternPiece _contouredYokePiece({
  required String id,
  required String name,
  required double width,
  required double height,
  required double neckDropMm,
  required int qty,
  required Vec2 origin,
}) {
  final sa = math.min(inchToMm(0.375), math.min(width, height) * 0.18);
  final shoulderDrop = inchToMm(0.35);
  final cut = ContourPath(
    id: '${id}_cut',
    isClosed: true,
    segments: [
      // Bottom contoured join edge (gentle arch over upper back blades)
      CubicSegment(
        CubicBezier(
          Vec2.zero,
          Vec2(width * 0.35, inchToMm(0.28)),
          Vec2(width * 0.65, inchToMm(0.28)),
          Vec2(width, 0),
        ),
      ),
      LineSegment(Vec2(width, 0), Vec2(width, height - shoulderDrop)),
      // Sloped shoulder top + curved nape neckline scoop
      LineSegment(
        Vec2(width, height - shoulderDrop),
        Vec2(width * 0.52, height),
      ),
      CubicSegment(
        CubicBezier(
          Vec2(width * 0.52, height),
          Vec2(width * 0.32, height - neckDropMm * 0.85),
          Vec2(width * 0.12, height - neckDropMm),
          Vec2(0, height - neckDropMm),
        ),
      ),
      LineSegment(Vec2(0, height - neckDropMm), Vec2.zero),
    ],
  );
  final stTopR = height - shoulderDrop - sa;
  final stNeckL = math.max(sa + inchToMm(0.4), height - neckDropMm - sa);
  final stitch = ContourPath(
    id: '${id}_stitch',
    isClosed: true,
    segments: [
      LineSegment(Vec2(sa, sa), Vec2(width - sa, sa)),
      LineSegment(Vec2(width - sa, sa), Vec2(width - sa, stTopR)),
      LineSegment(Vec2(width - sa, stTopR), Vec2(width * 0.52, height - sa)),
      LineSegment(Vec2(width * 0.52, height - sa), Vec2(sa, stNeckL)),
      LineSegment(Vec2(sa, stNeckL), Vec2(sa, sa)),
    ],
  );
  return PatternPiece(
    id: id,
    name: name,
    cutContour: cut,
    stitchContour: stitch,
    cutQuantity: qty,
    isMirroredPair: qty == 2,
    grainType: GrainType.straight,
    grainline: Grainline(
      start: Vec2(width * 0.25, height * 0.36),
      end: Vec2(width * 0.78, height * 0.36),
      label: 'GRAINLINE',
    ),
    labelPosition: Vec2(width * 0.52, height * 0.42),
  ).translated(origin);
}

PatternPiece _contouredDrapePiece({
  required String id,
  required String name,
  required double width,
  required double height,
  required Vec2 origin,
}) {
  final sa = inchToMm(0.375);
  final topNarrow = width * 0.56;
  final cut = ContourPath(
    id: '${id}_cut',
    isClosed: true,
    segments: [
      LineSegment(Vec2.zero, Vec2(width, 0)),
      CubicSegment(
        CubicBezier(
          Vec2(width, 0),
          Vec2(width * 0.96, height * 0.48),
          Vec2(topNarrow + inchToMm(0.6), height * 0.78),
          Vec2(topNarrow, height),
        ),
      ),
      LineSegment(Vec2(topNarrow, height), Vec2(0, height * 0.88)),
      LineSegment(Vec2(0, height * 0.88), Vec2.zero),
    ],
  );
  final stitch = ContourPath(
    id: '${id}_stitch',
    isClosed: true,
    segments: [
      LineSegment(Vec2(sa, sa), Vec2(width - sa, sa)),
      CubicSegment(
        CubicBezier(
          Vec2(width - sa, sa),
          Vec2(width * 0.96 - sa, height * 0.48),
          Vec2(topNarrow + inchToMm(0.6) - sa, height * 0.78),
          Vec2(topNarrow - sa, height - sa),
        ),
      ),
      LineSegment(
        Vec2(topNarrow - sa, height - sa),
        Vec2(sa, height * 0.88 - sa),
      ),
      LineSegment(Vec2(sa, height * 0.88 - sa), Vec2(sa, sa)),
    ],
  );
  return PatternPiece(
    id: id,
    name: name,
    cutContour: cut,
    stitchContour: stitch,
    cutQuantity: 1,
    grainType: GrainType.crossBias45,
    internalLines: [
      for (final frac in [0.30, 0.52, 0.74])
        ContourPath(
          id: '${id}_pleat_${(frac * 100).round()}',
          isClosed: false,
          segments: [
            LineSegment(
              Vec2(width * frac, sa),
              Vec2(topNarrow * frac, height * 0.85),
            ),
          ],
        ),
    ],
    grainline: Grainline(
      start: Vec2(width * 0.25, height * 0.22),
      end: Vec2(width * 0.58, height * 0.62),
      grainType: GrainType.crossBias45,
      label: '45° BIAS',
    ),
    labelPosition: Vec2(width * 0.42, height * 0.45),
  ).translated(origin);
}

PatternPiece _taperedTiePiece({
  required String id,
  required String name,
  required double lengthMm,
  required double baseWidthMm,
  required double tipWidthMm,
  required int qty,
  required Vec2 origin,
}) {
  final sa = math.min(inchToMm(0.25), tipWidthMm * 0.22);
  final inset = (baseWidthMm - tipWidthMm) * 0.5;
  final cut = ContourPath(
    id: '${id}_cut',
    isClosed: true,
    segments: [
      LineSegment(Vec2.zero, Vec2(lengthMm, inset)),
      LineSegment(Vec2(lengthMm, inset), Vec2(lengthMm, inset + tipWidthMm)),
      LineSegment(Vec2(lengthMm, inset + tipWidthMm), Vec2(0, baseWidthMm)),
      LineSegment(Vec2(0, baseWidthMm), Vec2.zero),
    ],
  );
  final stitch = ContourPath(
    id: '${id}_stitch',
    isClosed: true,
    segments: [
      LineSegment(Vec2(sa, sa), Vec2(lengthMm - sa, inset + sa)),
      LineSegment(
        Vec2(lengthMm - sa, inset + sa),
        Vec2(lengthMm - sa, inset + tipWidthMm - sa),
      ),
      LineSegment(
        Vec2(lengthMm - sa, inset + tipWidthMm - sa),
        Vec2(sa, baseWidthMm - sa),
      ),
      LineSegment(Vec2(sa, baseWidthMm - sa), Vec2(sa, sa)),
    ],
  );
  return PatternPiece(
    id: id,
    name: name,
    cutContour: cut,
    stitchContour: stitch,
    cutQuantity: qty,
    grainType: GrainType.crossBias45,
    grainline: Grainline(
      start: Vec2(lengthMm * 0.18, baseWidthMm * 0.5),
      end: Vec2(lengthMm * 0.82, baseWidthMm * 0.5),
      grainType: GrainType.crossBias45,
      label: '45° BIAS',
    ),
    labelPosition: Vec2(lengthMm * 0.5, baseWidthMm * 0.5),
  ).translated(origin);
}

PatternPiece _buildPeplumHalfCircle({
  required double innerR,
  required double outerR,
  required Vec2 origin,
}) {
  const steps = 16;
  final sa = inchToMm(0.375);
  // Concave waist cutout: seam allowance extends INWARD (`innerR - sa`) so the
  // stitched waist circle equals the exact measured waist (`2 * pi * innerR`).
  final cutInR = math.max(inchToMm(1.5), innerR - sa);
  final outerPts = [
    for (var i = 0; i <= steps; i++)
      Vec2(outerR * math.cos(math.pi * i / steps), outerR * math.sin(math.pi * i / steps)),
  ];
  final innerPts = [
    for (var i = steps; i >= 0; i--)
      Vec2(cutInR * math.cos(math.pi * i / steps), cutInR * math.sin(math.pi * i / steps)),
  ];
  final segs = <PathSegment>[
    for (var i = 0; i < outerPts.length - 1; i++) LineSegment(outerPts[i], outerPts[i + 1]),
    LineSegment(outerPts.last, innerPts.first),
    for (var i = 0; i < innerPts.length - 1; i++) LineSegment(innerPts[i], innerPts[i + 1]),
    LineSegment(innerPts.last, outerPts.first),
  ];
  final sOutR = math.max(innerR + inchToMm(1.0), outerR - sa);
  final sInR = innerR;
  final sOuterPts = [
    for (var i = 0; i <= steps; i++)
      Vec2(sOutR * math.cos(math.pi * i / steps), sOutR * math.sin(math.pi * i / steps)),
  ];
  final sInnerPts = [
    for (var i = steps; i >= 0; i--)
      Vec2(sInR * math.cos(math.pi * i / steps), sInR * math.sin(math.pi * i / steps)),
  ];
  final sSegs = <PathSegment>[
    for (var i = 0; i < sOuterPts.length - 1; i++) LineSegment(sOuterPts[i], sOuterPts[i + 1]),
    LineSegment(sOuterPts.last, sInnerPts.first),
    for (var i = 0; i < sInnerPts.length - 1; i++) LineSegment(sInnerPts[i], sInnerPts[i + 1]),
    LineSegment(sInnerPts.last, sOuterPts.first),
  ];
  final shifted = ContourPath(id: 'peplum_skirt_cut', isClosed: true, segments: segs)
      .translated(Vec2(outerR, 0));
  final stitchShifted = ContourPath(id: 'peplum_skirt_stitch', isClosed: true, segments: sSegs)
      .translated(Vec2(outerR, 0));
  return PatternPiece(
    id: 'peplum_skirt',
    name: 'Peplum Circular Skirt',
    cutContour: shifted,
    stitchContour: stitchShifted,
    cutQuantity: 2,
    isCutOnFold: false,
    isMirroredPair: true,
    grainline: Grainline(
      start: Vec2(outerR, innerR + inchToMm(0.5)),
      end: Vec2(outerR, outerR - inchToMm(0.5)),
      label: 'COMPASS R',
    ),
    labelPosition: Vec2(outerR, (innerR + outerR) * 0.5),
  ).translated(origin);
}
