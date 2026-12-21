import 'dart:math' as math;

import '../../ir/annotations.dart';
import '../../ir/contour_path.dart';
import '../../ir/pattern_document.dart';
import '../../ir/pattern_piece.dart';
import '../../math/cubic_bezier.dart';
import '../../math/units.dart';
import '../../math/vec2.dart';
import '../../validation/geometry_validator.dart';
import 'blouse_helpers.dart';
import 'blouse_inputs.dart';

/// True contoured builders for **Modern / Neck-Altering Blouses**:
/// - `halterCholi` (steep diagonal cut-in bodice + low back wing + neck band)
/// - `offShoulderBardot` (lowered `9.5 cm` horizontal Bardot front/back + bicep band)
/// - `oneShoulderAsymmetric` (unfolded single-layer diagonal bodice, Cut 1!)
/// - `tubeStrapless` (upper negative ease `-0.5"`, boned strapless bodice)
PatternDocument draftModernNeckBlouse(BlouseDraftRequest request) {
  return switch (request.family) {
    BlouseFamily.halterCholi => _draftHalter(request),
    BlouseFamily.offShoulderBardot => _draftOffShoulder(request),
    BlouseFamily.oneShoulderAsymmetric => _draftOneShoulder(request),
    BlouseFamily.tubeStrapless => _draftTube(request),
    _ => _draftHalter(request),
  };
}

PatternDocument _draftHalter(BlouseDraftRequest request) {
  final m = request.measurements;
  final metrics = computeDerivedBlouseMetrics(request);
  final sa = inchToMm(0.375);
  final sideSeam = inchToMm(1.5);
  final qChest = metrics.effectiveCenterChestMm / 4.0;
  final qWaist = metrics.effectiveWaistMm / 4.0;
  final h = math.max(inchToMm(12.5), m.lengthMm);
  final underarmY = math.max(inchToMm(5.5), h - metrics.armholeHeightMm);
  final neckBandW = inchToMm(1.5);

  final frontCut = ContourPath(
    id: 'halter_front_cut',
    isClosed: true,
    segments: [
      LineSegment(Vec2.zero, Vec2(qWaist + sideSeam, 0)),
      LineSegment(Vec2(qWaist + sideSeam, 0), Vec2(qChest + sideSeam, underarmY)),
      CubicSegment(CubicBezier(Vec2(qChest + sideSeam, underarmY), Vec2(qChest * 0.65, h * 0.72), Vec2(neckBandW + inchToMm(1.1), h * 0.88), Vec2(neckBandW, h))),
      LineSegment(Vec2(neckBandW, h), Vec2(0, h)),
      LineSegment(Vec2(0, h), Vec2.zero),
    ],
  );
  final frontStitch = ContourPath(
    id: 'halter_front_stitch',
    isClosed: true,
    segments: [
      LineSegment(Vec2(sa, sa), Vec2(qWaist, sa)),
      LineSegment(Vec2(qWaist, sa), Vec2(qChest, underarmY)),
      // Matching curved diagonal halter armhole stitch (replaces straight shortcut!)
      CubicSegment(
        CubicBezier(
          Vec2(qChest, underarmY),
          Vec2(qChest * 0.65 - sa * 0.4, h * 0.72),
          Vec2(neckBandW + inchToMm(0.75), h * 0.87),
          Vec2(neckBandW - sa * 0.4, h - sa),
        ),
      ),
      LineSegment(Vec2(neckBandW - sa * 0.4, h - sa), Vec2(sa, h - sa)),
      LineSegment(Vec2(sa, h - sa), Vec2(sa, sa)),
    ],
  );
  final front = PatternPiece(
    id: 'halter_front',
    name: 'Halter Front Bodice',
    cutContour: frontCut,
    stitchContour: frontStitch,
    cutQuantity: 1,
    isCutOnFold: true,
    foldEdges: [FoldEdge(start: Vec2.zero, end: Vec2(0, h))],
    grainline: Grainline(start: Vec2(qWaist * 0.45, sa + 12), end: Vec2(qWaist * 0.45, underarmY), label: 'GRAINLINE'),
    labelPosition: Vec2(qWaist * 0.5, underarmY * 0.65),
  );

  // Low back anchor strap wing
  final backH = inchToMm(3.75);
  final backW = qWaist + sideSeam;
  final back = _simpleContouredRect('back', 'Halter Back Wing', backW, backH, 2, sa, Vec2(front.boundingBox().maxX + inchToMm(1.25), 0), mirrored: true);

  final pieces = [front, back];
  return _docFromPieces(request, metrics, pieces);
}

PatternDocument _draftOffShoulder(BlouseDraftRequest request) {
  final m = request.measurements;
  final metrics = computeDerivedBlouseMetrics(request);
  final sa = inchToMm(0.375);
  final sideSeam = inchToMm(1.5);
  final qChest = metrics.effectiveCenterChestMm / 4.0;
  final qWaist = metrics.effectiveWaistMm / 4.0;
  final h = math.max(inchToMm(9.5), m.lengthMm - inchToMm(3.5)); // 9 cm Bardot drop!

  final front = _simpleContouredRect('front', 'Bardot Off-Shoulder Front', qChest + sideSeam, h, 1, sa, Vec2.zero, fold: true, bottomW: qWaist + sideSeam, gripLine: true);
  final back = _simpleContouredRect('back', 'Bardot Off-Shoulder Back', qChest + sideSeam, h, 1, sa, Vec2(front.boundingBox().maxX + inchToMm(1.25), 0), fold: true, bottomW: qWaist + sideSeam, gripLine: true);
  final band = _simpleContouredRect('bardot_bicep_band', 'Bicep Strap Band', math.max(inchToMm(9.0), m.middleHandRoundMm + inchToMm(1.5)), inchToMm(2.5), 2, sa, Vec2(0, front.boundingBox().maxY + inchToMm(1.25)), mirrored: true);

  return _docFromPieces(request, metrics, [front, back, band]);
}

PatternDocument _draftOneShoulder(BlouseDraftRequest request) {
  final m = request.measurements;
  final metrics = computeDerivedBlouseMetrics(request);
  final sa = inchToMm(0.375);
  final sideSeam = inchToMm(1.5);
  final halfChest = metrics.effectiveCenterChestMm / 2.0 + sideSeam * 2.0;
  final totalH = math.max(inchToMm(12.5), m.lengthMm);
  final lowArmY = math.max(inchToMm(5.5), totalH - metrics.armholeHeightMm);
  final strapW = m.strapWidthMm + sa;

  ContourPath buildCut(String pathId) => ContourPath(
    id: pathId,
    isClosed: true,
    segments: [
      LineSegment(Vec2.zero, Vec2(halfChest, 0)),
      LineSegment(Vec2(halfChest, 0), Vec2(halfChest, lowArmY)),
      CubicSegment(
        CubicBezier(
          Vec2(halfChest, lowArmY),
          Vec2(halfChest * 0.62, lowArmY + inchToMm(1.6)),
          Vec2(strapW + inchToMm(2.2), totalH * 0.85),
          Vec2(strapW, totalH),
        ),
      ),
      LineSegment(Vec2(strapW, totalH), Vec2(0, totalH)),
      LineSegment(Vec2(0, totalH), Vec2.zero),
    ],
  );
  ContourPath buildStitch(String pathId) => ContourPath(
    id: pathId,
    isClosed: true,
    segments: [
      LineSegment(Vec2(sa, sa), Vec2(halfChest - sa, sa)),
      LineSegment(Vec2(halfChest - sa, sa), Vec2(halfChest - sa, lowArmY)),
      // Matching curved asymmetric diagonal neckline stitch (replaces straight shortcut!)
      CubicSegment(
        CubicBezier(
          Vec2(halfChest - sa, lowArmY),
          Vec2(halfChest * 0.62 - sa * 0.4, lowArmY + inchToMm(1.35)),
          Vec2(strapW + inchToMm(1.9), totalH * 0.84),
          Vec2(strapW - sa * 0.4, totalH - sa),
        ),
      ),
      LineSegment(Vec2(strapW - sa * 0.4, totalH - sa), Vec2(sa, totalH - sa)),
      LineSegment(Vec2(sa, totalH - sa), Vec2(sa, sa)),
    ],
  );
  final front = PatternPiece(
    id: 'front',
    name: 'One-Shoulder Front (Cut 1)',
    cutContour: buildCut('one_shoulder_front_cut'),
    stitchContour: buildStitch('one_shoulder_front_stitch'),
    cutQuantity: 1,
    isCutOnFold: false,
    grainline: Grainline(start: Vec2(halfChest * 0.48, sa + 14), end: Vec2(halfChest * 0.48, lowArmY), label: 'FACE UP — CUT 1'),
    labelPosition: Vec2(halfChest * 0.45, lowArmY * 0.6),
  );
  final back = PatternPiece(
    id: 'back',
    name: 'One-Shoulder Back (Cut 1)',
    cutContour: buildCut('one_shoulder_back_cut'),
    stitchContour: buildStitch('one_shoulder_back_stitch'),
    cutQuantity: 1,
    isCutOnFold: false,
    grainline: Grainline(start: Vec2(halfChest * 0.48, sa + 14), end: Vec2(halfChest * 0.48, lowArmY), label: 'FACE UP — CUT 1'),
    labelPosition: Vec2(halfChest * 0.45, lowArmY * 0.6),
  ).translated(Vec2(0, front.boundingBox().maxY + inchToMm(1.5)));

  return _docFromPieces(request, metrics, [front, back]);
}

PatternDocument _draftTube(BlouseDraftRequest request) {
  final m = request.measurements;
  final metrics = computeDerivedBlouseMetrics(request);
  final sa = inchToMm(0.375);
  final sideSeam = inchToMm(1.5);
  // Negative upper-bust hold (-0.5" per full round -> -0.125" per quarter)
  final qChestSnug = math.max(inchToMm(5.5), metrics.effectiveCenterChestMm / 4.0 - inchToMm(0.125));
  final qWaist = metrics.effectiveWaistMm / 4.0;
  final h = math.max(inchToMm(8.5), m.lengthMm - inchToMm(4.25));

  final front = _simpleContouredRect('front', 'Strapless Tube Front', qChestSnug + sideSeam, h, 1, sa, Vec2.zero, fold: true, bottomW: qWaist + sideSeam, boning: true, gripLine: true);
  final back = _simpleContouredRect('back', 'Strapless Tube Back', qChestSnug + sideSeam, h, 2, sa, Vec2(front.boundingBox().maxX + inchToMm(1.25), 0), mirrored: true, bottomW: qWaist + sideSeam, boning: true, gripLine: true);

  return _docFromPieces(request, metrics, [front, back]);
}

PatternPiece _simpleContouredRect(
  String id,
  String name,
  double topW,
  double h,
  int qty,
  double sa,
  Vec2 origin, {
  bool fold = false,
  bool mirrored = false,
  double? bottomW,
  bool boning = false,
  bool gripLine = false,
}) {
  final bw = bottomW ?? topW;
  final cut = ContourPath(
    id: '${id}_cut',
    isClosed: true,
    segments: [
      LineSegment(Vec2.zero, Vec2(bw, 0)),
      LineSegment(Vec2(bw, 0), Vec2(topW, h)),
      LineSegment(Vec2(topW, h), Vec2(0, h)),
      LineSegment(Vec2(0, h), Vec2.zero),
    ],
  );
  final stitch = ContourPath(
    id: '${id}_stitch',
    isClosed: true,
    segments: [
      LineSegment(Vec2(sa, sa), Vec2(bw - sa, sa)),
      LineSegment(Vec2(bw - sa, sa), Vec2(topW - sa, h - sa)),
      LineSegment(Vec2(topW - sa, h - sa), Vec2(sa, h - sa)),
      LineSegment(Vec2(sa, h - sa), Vec2(sa, sa)),
    ],
  );
  return PatternPiece(
    id: id,
    name: name,
    cutContour: cut,
    stitchContour: stitch,
    cutQuantity: qty,
    isCutOnFold: fold,
    isMirroredPair: mirrored,
    foldEdges: [if (fold) FoldEdge(start: Vec2.zero, end: Vec2(0, h))],
    internalLines: [
      if (boning) ...[
        ContourPath(id: '${id}_bone_1', isClosed: false, segments: [LineSegment(Vec2(bw * 0.35, sa), Vec2(topW * 0.35, h - sa))]),
        ContourPath(id: '${id}_bone_2', isClosed: false, segments: [LineSegment(Vec2(bw * 0.68, sa), Vec2(topW * 0.68, h - sa))]),
      ],
      if (gripLine)
        ContourPath(id: '${id}_grip', isClosed: false, segments: [LineSegment(Vec2(sa, h - sa * 1.4), Vec2(topW - sa, h - sa * 1.4))]),
    ],
    grainline: Grainline(start: Vec2(math.min(bw, topW) * 0.45, sa + 10), end: Vec2(math.min(bw, topW) * 0.45, h - sa - 10), label: 'GRAINLINE'),
    labelPosition: Vec2(math.min(bw, topW) * 0.5, h * 0.5),
  ).translated(origin);
}

PatternDocument _docFromPieces(
  BlouseDraftRequest request,
  BlouseDerivedMetrics metrics,
  List<PatternPiece> pieces,
) => PatternDocument(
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
  },
  metadata: {
    'family': request.family.name,
    'catalogFamilyLabel': request.family.label,
  },
);
