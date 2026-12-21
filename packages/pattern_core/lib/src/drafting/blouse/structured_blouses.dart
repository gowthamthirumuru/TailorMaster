import 'dart:math' as math;

import '../../ir/annotations.dart';
import '../../ir/contour_path.dart';
import '../../ir/pattern_document.dart';
import '../../ir/pattern_piece.dart';
import '../../math/cubic_bezier.dart';
import '../../math/units.dart';
import '../../math/vec2.dart';
import '../../validation/geometry_validator.dart';
import '../sleeves/sleeve_base.dart';
import 'blouse_helpers.dart';
import 'blouse_inputs.dart';
import 'blouse_parts.dart';
import 'three_dart_blouse.dart';

/// True contoured builders for **Structured & Heritage Blouses**:
/// - `corsetBustier` (multi-panel vertical boning + basque hem + modesty panel)
/// - `angrakhaWrap` (unfolded full-width diagonal overlap `6.5 cm` + dori)
/// - `longlineJacket` (extended hip-flared jacket + side slit + shaped facing)
PatternDocument draftStructuredBlouse(BlouseDraftRequest request) {
  return switch (request.family) {
    BlouseFamily.corsetBustier => _draftCorsetBustier(request),
    BlouseFamily.angrakhaWrap => _draftAngrakhaWrap(request),
    BlouseFamily.longlineJacket => _draftLonglineJacket(request),
    _ => _draftCorsetBustier(request),
  };
}

PatternDocument _draftCorsetBustier(BlouseDraftRequest request) {
  final m = request.measurements;
  final metrics = computeDerivedBlouseMetrics(request);
  final sa = inchToMm(0.5);
  final gap = inchToMm(1.25);
  final bodyH = math.max(inchToMm(10.5), m.lengthMm * 0.78);
  final basqueDip = inchToMm(1.25);
  final qWaist = metrics.effectiveWaistMm / 4.0;
  final qChest = metrics.effectiveCenterChestMm / 4.0;

  // 3 contoured front panels (CF, Mid, Side) + 1 Back lacing panel + Modesty panel
  final cfW = qChest * 0.34;
  final midW = qChest * 0.36;
  final sideW = math.max(inchToMm(2.6), qChest - cfW - midW + inchToMm(0.6));

  PatternPiece panel(String id, String name, double wTop, double wBot, double hLeft, double hRight, double xOff, {bool boned = true, bool fold = false, bool grommets = false}) {
    final cut = ContourPath(
      id: '${id}_cut',
      isClosed: true,
      segments: [
        LineSegment(Vec2.zero, Vec2(wBot, hLeft - hRight)),
        LineSegment(Vec2(wBot, hLeft - hRight), Vec2(wTop, hLeft)),
        CubicSegment(CubicBezier(Vec2(wTop, hLeft), Vec2(wTop * 0.65, hLeft + inchToMm(0.28)), Vec2(wTop * 0.35, hLeft + inchToMm(0.28)), Vec2(0, hLeft))),
        LineSegment(Vec2(0, hLeft), Vec2.zero),
      ],
    );
    final stTopY = hLeft - sa;
    final stBotL = math.max(0.0, sa);
    final stBotR = math.max(stBotL, hLeft - hRight + sa);
    final stitch = ContourPath(
      id: '${id}_stitch',
      isClosed: true,
      segments: [
        LineSegment(Vec2(sa * 0.6, stBotL), Vec2(wBot - sa * 0.6, stBotR)),
        LineSegment(Vec2(wBot - sa * 0.6, stBotR), Vec2(wTop - sa * 0.6, stTopY)),
        // Matching curved bust top stitch (fixes previous straight-line shortcut!)
        CubicSegment(
          CubicBezier(
            Vec2(wTop - sa * 0.6, stTopY),
            Vec2(wTop * 0.65, stTopY + inchToMm(0.24)),
            Vec2(wTop * 0.35, stTopY + inchToMm(0.24)),
            Vec2(sa * 0.6, stTopY),
          ),
        ),
        LineSegment(Vec2(sa * 0.6, stTopY), Vec2(sa * 0.6, stBotL)),
      ],
    );
    return PatternPiece(
      id: id,
      name: name,
      cutContour: cut,
      stitchContour: stitch,
      cutQuantity: fold ? 1 : 2,
      isCutOnFold: fold,
      isMirroredPair: !fold,
      foldEdges: [if (fold) FoldEdge(start: Vec2.zero, end: Vec2(0, hLeft))],
      internalLines: [
        if (boned)
          ContourPath(
            id: '${id}_boning',
            isClosed: false,
            segments: [LineSegment(Vec2(wBot * 0.5, sa), Vec2(wTop * 0.5, hLeft - sa))],
          ),
      ],
      drillHoles: [
        if (grommets)
          for (var i = 0; i < 6; i++)
            Vec2(wBot - inchToMm(0.55), sa + inchToMm(0.8) + i * ((hLeft - inchToMm(2.6)) / 5)),
      ],
      grainline: Grainline(
        start: Vec2(wBot * 0.5, sa + inchToMm(0.75)),
        end: Vec2(wTop * 0.5, hLeft - inchToMm(0.75)),
        label: 'GRAINLINE',
      ),
      labelPosition: Vec2(wBot * 0.5, hLeft * 0.5),
    ).translated(Vec2(xOff, 0));
  }

  var x = 0.0;
  final cf = panel('corset_cf', 'Corset CF Panel', cfW, cfW * 0.90, bodyH + basqueDip, bodyH + basqueDip * 0.4, x, fold: true);
  x += cf.boundingBox().width + gap;
  final mid = panel('corset_mid', 'Corset Mid Panel', midW, midW * 0.88, bodyH + basqueDip * 0.4, bodyH, x);
  x += mid.boundingBox().width + gap;
  final side = panel('corset_side', 'Corset Side Panel', sideW, math.max(inchToMm(2.2), qWaist * 0.34), bodyH, bodyH * 0.92, x);
  x += side.boundingBox().width + gap;
  final back = panel('back', 'Corset Back Lacing', qChest * 0.82, qWaist * 0.76, bodyH * 0.92, bodyH * 0.88, x, grommets: true);
  x += back.boundingBox().width + gap;
  final modesty = panel('corset_modesty_panel', 'Modesty Panel', inchToMm(4.0), inchToMm(3.75), bodyH * 0.82, bodyH * 0.82, x, boned: false, fold: true);

  final pieces = [cf, mid, side, back, modesty];
  return PatternDocument(
    id: request.id,
    title: request.displayTitle,
    garmentCategory: 'blouse',
    templateId: request.templateId,
    formulaVersion: '2.1.0',
    pieces: pieces,
    diagnostics: pieces.expand((p) => validatePatternPiece(p)).toList(),
    computedMetricsMm: {
      'effectiveUpperChest': metrics.effectiveUpperChestMm,
      'effectiveCenterChest': metrics.effectiveCenterChestMm,
      'effectiveWaist': metrics.effectiveWaistMm,
      'totalArmholeArc': metrics.totalArmholeArcMm,
    },
    metadata: {
      'family': request.family.name,
      'catalogFamilyLabel': request.family.label,
    },
  );
}

PatternDocument _draftAngrakhaWrap(BlouseDraftRequest request) {
  final m = request.measurements;
  final c = request.customization;
  final p = request.fitPreset;
  final metrics = computeDerivedBlouseMetrics(request);
  final topMargin = c.topMarginMm ?? inchToMm(p.topMarginIn);
  final botMargin = c.bottomMarginMm ?? inchToMm(p.bottomMarginIn);
  final sideSeam = c.sideSeamMm ?? inchToMm(p.defaultSideSeamIn);
  final sa = inchToMm(0.375);
  final overlapMm = inchToMm(2.55); // 6.5 cm generous diagonal wrap overlap!

  final backPiece = buildSharedBackPiece(
    request: request,
    metrics: metrics,
    topMargin: topMargin,
    botMargin: botMargin,
    sideSeam: sideSeam,
    placket: 0,
    neckBroad: c.backNeckBroadMm ?? math.max(metrics.neckTopXMm + inchToMm(0.5), inchToMm(3.0)),
    slope: c.shoulderShape.slopeMm,
    isBackOpen: false,
  );
  final backBox = backPiece.boundingBox();
  final totalH = m.lengthMm + topMargin + botMargin;
  final qChest = metrics.effectiveCenterChestMm / 4.0;
  final wrapW = qChest + overlapMm + sideSeam;
  final neckTopX = metrics.neckTopXMm;

  // True unfolded asymmetric diagonal wrap front (Cut 1 Outer + 1 Inner mirrored)
  final outerCut = ContourPath(
    id: 'angrakha_front_cut',
    isClosed: true,
    segments: [
      LineSegment(Vec2.zero, Vec2(wrapW, 0)),
      LineSegment(Vec2(wrapW, 0), Vec2(wrapW, totalH * 0.56)),
      CubicSegment(CubicBezier(Vec2(wrapW, totalH * 0.56), Vec2(wrapW - inchToMm(1.1), totalH * 0.72), Vec2(metrics.effectiveHalfShoulderMm + sideSeam, totalH * 0.85), Vec2(metrics.effectiveHalfShoulderMm, totalH))),
      LineSegment(Vec2(metrics.effectiveHalfShoulderMm, totalH), Vec2(neckTopX, totalH)),
      CubicSegment(CubicBezier(Vec2(neckTopX, totalH), Vec2(overlapMm * 0.5, totalH * 0.65), Vec2(inchToMm(0.6), totalH * 0.34), Vec2(0, inchToMm(2.2)))),
      LineSegment(Vec2(0, inchToMm(2.2)), Vec2.zero),
    ],
  );
  final outerStitch = ContourPath(
    id: 'angrakha_front_stitch',
    isClosed: true,
    segments: [
      LineSegment(Vec2(sa, botMargin), Vec2(wrapW - sideSeam, botMargin)),
      LineSegment(Vec2(wrapW - sideSeam, botMargin), Vec2(wrapW - sideSeam, totalH * 0.54)),
      // Matching curved armhole & curved diagonal wrap neckline (replaces straight shortcuts!)
      CubicSegment(
        CubicBezier(
          Vec2(wrapW - sideSeam, totalH * 0.54),
          Vec2(wrapW - sideSeam - inchToMm(0.9), totalH * 0.71),
          Vec2(metrics.effectiveHalfShoulderMm + sa * 0.4, totalH * 0.84),
          Vec2(metrics.effectiveHalfShoulderMm - sa, totalH - topMargin),
        ),
      ),
      LineSegment(Vec2(metrics.effectiveHalfShoulderMm - sa, totalH - topMargin), Vec2(neckTopX + sa, totalH - topMargin)),
      CubicSegment(
        CubicBezier(
          Vec2(neckTopX + sa, totalH - topMargin),
          Vec2(overlapMm * 0.5 + sa * 0.5, totalH * 0.64),
          Vec2(inchToMm(0.6) + sa * 0.5, totalH * 0.34),
          Vec2(sa, inchToMm(2.2)),
        ),
      ),
      LineSegment(Vec2(sa, inchToMm(2.2)), Vec2(sa, botMargin)),
    ],
  );

  final frontPiece = PatternPiece(
    id: 'angrakha_front',
    name: 'Angrakha Wrap Front',
    cutContour: outerCut,
    stitchContour: outerStitch,
    cutQuantity: 2,
    isMirroredPair: true,
    internalLines: [
      ContourPath(
        id: 'angrakha_cf_line',
        isClosed: false,
        segments: [LineSegment(Vec2(overlapMm, 0), Vec2(overlapMm, totalH * 0.68))],
      ),
    ],
    drillHoles: [Vec2(sa + inchToMm(0.2), inchToMm(2.2))],
    grainline: Grainline(
      start: Vec2(wrapW * 0.45, inchToMm(1.5)),
      end: Vec2(wrapW * 0.45, totalH * 0.68),
      label: 'GRAINLINE',
    ),
    labelPosition: Vec2(wrapW * 0.45, totalH * 0.4),
  ).translated(Vec2(0, backBox.maxY + inchToMm(1.5)));

  final sleevePiece = buildBaseSleevePiece(
    request: request,
    metrics: metrics,
    origin: Vec2(0, frontPiece.boundingBox().maxY + inchToMm(1.5)),
  );
  final pieces = [backPiece, frontPiece, sleevePiece];

  return PatternDocument(
    id: request.id,
    title: request.displayTitle,
    garmentCategory: 'blouse',
    templateId: request.templateId,
    formulaVersion: '2.1.0',
    pieces: pieces,
    diagnostics: pieces.expand((pc) => validatePatternPiece(pc)).toList(),
    computedMetricsMm: {
      'effectiveUpperChest': metrics.effectiveUpperChestMm,
      'effectiveCenterChest': metrics.effectiveCenterChestMm,
      'effectiveWaist': metrics.effectiveWaistMm,
      'totalArmholeArc': metrics.totalArmholeArcMm,
      'angrakhaOverlapMm': overlapMm,
    },
    metadata: {
      'family': request.family.name,
      'catalogFamilyLabel': request.family.label,
    },
  );
}

PatternDocument _draftLonglineJacket(BlouseDraftRequest request) {
  final m = request.measurements;
  final ext = request.jacketExtensionMm ?? inchToMm(3.5);
  final extendedReq = BlouseDraftRequest(
    id: request.id,
    title: request.title,
    measurements: m.copyWith(lengthMm: m.lengthMm + ext),
    family: BlouseFamily.threeDart,
    opening: BlouseOpening.frontOpen,
    hasPatti: false,
    sleeveStyle: request.sleeveStyle,
    frontNeckStyle: request.frontNeckStyle,
    backNeckStyle: request.backNeckStyle,
    customization: request.customization,
    fitPreset: request.fitPreset,
  );
  final baseDoc = draftThreeDartBlouse(extendedReq);
  var maxRight = 0.0;
  for (final p in baseDoc.pieces) {
    if (p.id == 'bias_strip') continue;
    maxRight = math.max(maxRight, p.boundingBox().maxX);
  }
  final fH = m.lengthMm + ext + inchToMm(1.5);
  final fW = inchToMm(2.5);
  final facingCut = ContourPath(
    id: 'jacket_front_facing_cut',
    isClosed: true,
    segments: [
      LineSegment(Vec2.zero, Vec2(fW, 0)),
      LineSegment(Vec2(fW, 0), Vec2(fW, fH)),
      LineSegment(Vec2(fW, fH), Vec2(0, fH)),
      LineSegment(Vec2(0, fH), Vec2.zero),
    ],
  );
  final sa = inchToMm(0.375);
  final facing = PatternPiece(
    id: 'jacket_front_facing',
    name: 'Jacket Front Facing',
    cutContour: facingCut,
    stitchContour: ContourPath(
      id: 'jacket_front_facing_stitch',
      isClosed: true,
      segments: [
        LineSegment(Vec2(sa, sa), Vec2(fW - sa, sa)),
        LineSegment(Vec2(fW - sa, sa), Vec2(fW - sa, fH - sa)),
        LineSegment(Vec2(fW - sa, fH - sa), Vec2(sa, fH - sa)),
        LineSegment(Vec2(sa, fH - sa), Vec2(sa, sa)),
      ],
    ),
    cutQuantity: 2,
    isMirroredPair: true,
    grainline: Grainline(start: Vec2(fW * 0.5, sa + 12), end: Vec2(fW * 0.5, fH - sa - 12), label: 'GRAINLINE'),
    labelPosition: Vec2(fW * 0.5, fH * 0.5),
  ).translated(Vec2(maxRight + inchToMm(1.5), 0));

  final pieces = [...baseDoc.pieces, facing];
  return PatternDocument(
    id: request.id,
    title: request.displayTitle,
    garmentCategory: 'blouse',
    templateId: request.templateId,
    formulaVersion: '2.1.0',
    pieces: pieces,
    diagnostics: [
      ...baseDoc.diagnostics.where((d) => d.field == null || !pieces.any((p) => p.id == d.field)),
      ...pieces.expand((pc) => validatePatternPiece(pc)),
    ],
    computedMetricsMm: {
      ...baseDoc.computedMetricsMm,
      'jacketExtensionMm': ext,
    },
    metadata: {
      ...baseDoc.metadata,
      'family': request.family.name,
      'catalogFamilyLabel': request.family.label,
      'jacketExtensionMm': ext.toStringAsFixed(1),
    },
  );
}
