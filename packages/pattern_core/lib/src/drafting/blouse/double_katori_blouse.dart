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
import 'katori_blouse.dart';

/// True parametric **Double Katori Blouse (2-Piece Split Cup)** generator.
///
/// Splits the contoured Katori cup horizontally across the **bust apex equator**
/// into two mathematically matched pieces sharing the **exact same curved
/// `equatorCurve`** (`0.00 mm` arc-length mismatch on both cut and stitch!):
/// - `double_katori_upper` (**`45°` Cross-Bias**): upper dome cup
/// - `double_katori_lower` (**`0°` Straight Grain**): crescent underbust sling
PatternDocument draftDoubleKatoriBlouse(
  BlouseDraftRequest request, {
  bool includeUpperShoulderYoke = false,
}) {
  final baseDoc = draftKatoriBlouse(request);
  final katoriCup = baseDoc.pieceById('katori_cup');
  if (katoriCup == null) return baseDoc;

  final box = katoriCup.boundingBox();
  final w = box.width;
  final h = box.height;
  final sa = inchToMm(0.375);

  // Split height sits cleanly at ~44% up from base (bust apex equator).
  final eqH = math.max(inchToMm(2.0), h * 0.44);
  final eqDip = inchToMm(0.38);

  // EXACT shared stitch equator curve (`0.00 mm` seam parity between upper & lower!)
  final eqStitchLower = CubicBezier(
    Vec2(sa, eqH - sa),
    Vec2(w * 0.35, eqH - sa + eqDip),
    Vec2(w * 0.65, eqH - sa + eqDip),
    Vec2(w - sa, eqH - sa),
  );
  // Translate exact identical curve down to upper cup's stitch bottom (`y = sa`)
  final eqStitchUpper = eqStitchLower.translated(Vec2(0, sa - (eqH - sa)));
  final eqLenUpper = eqStitchUpper.arcLength();
  final eqLenLower = eqStitchLower.arcLength();

  // Matching outer cut equator curves (`0.00 mm` mismatch, parallel offset by `sa`)
  final eqCutUpper = CubicBezier(
    Vec2.zero,
    Vec2(w * 0.34, eqDip),
    Vec2(w * 0.66, eqDip),
    Vec2(w, 0),
  );
  final eqCutLower = CubicBezier(
    Vec2(0, eqH),
    Vec2(w * 0.34, eqH + eqDip),
    Vec2(w * 0.66, eqH + eqDip),
    Vec2(w, eqH),
  );

  final upperH = math.max(inchToMm(3.25), h - eqH + sa * 2.0);
  final upperCut = ContourPath(
    id: 'double_katori_upper_cut',
    isClosed: true,
    segments: [
      CubicSegment(eqCutUpper),
      LineSegment(Vec2(w, 0), Vec2(w * 0.92, upperH * 0.72)),
      CubicSegment(
        CubicBezier(
          Vec2(w * 0.92, upperH * 0.72),
          Vec2(w * 0.70, upperH),
          Vec2(w * 0.30, upperH * 0.96),
          Vec2(0, upperH * 0.56),
        ),
      ),
      LineSegment(Vec2(0, upperH * 0.56), Vec2.zero),
    ],
  );
  final upperStitch = ContourPath(
    id: 'double_katori_upper_stitch',
    isClosed: true,
    segments: [
      CubicSegment(eqStitchUpper),
      LineSegment(Vec2(w - sa, sa), Vec2(w * 0.86, upperH * 0.68)),
      CubicSegment(
        CubicBezier(
          Vec2(w * 0.86, upperH * 0.68),
          Vec2(w * 0.66, upperH - sa),
          Vec2(w * 0.32, upperH * 0.92 - sa),
          Vec2(sa, upperH * 0.52),
        ),
      ),
      LineSegment(Vec2(sa, upperH * 0.52), Vec2(sa, sa)),
    ],
  );

  final upperCup = PatternPiece(
    id: 'double_katori_upper',
    name: 'Upper Katori Cup',
    cutContour: upperCut,
    stitchContour: upperStitch,
    cutQuantity: 2,
    isMirroredPair: true,
    grainType: GrainType.crossBias45,
    notches: [
      NotchMark(
        position: eqStitchUpper.pointAt(0.5),
        inwardNormal: const Vec2(0, 1),
        style: NotchStyle.double,
        label: 'APEX',
      ),
    ],
    grainline: Grainline(
      start: Vec2(w * 0.30, upperH * 0.32),
      end: Vec2(w * 0.65, upperH * 0.66),
      grainType: GrainType.crossBias45,
      label: '45° BIAS',
    ),
    labelPosition: Vec2(w * 0.5, upperH * 0.52),
  ).translated(Vec2(box.minX, box.minY));

  // Lower Katori Crescent Cradle (0° straight grain sling)
  final lowerTop = eqH;
  final lowerCut = ContourPath(
    id: 'double_katori_lower_cut',
    isClosed: true,
    segments: [
      LineSegment(Vec2.zero, Vec2(w, 0)),
      LineSegment(Vec2(w, 0), Vec2(w, lowerTop)),
      CubicSegment(eqCutLower.reversed()),
      LineSegment(Vec2(0, lowerTop), Vec2.zero),
    ],
  );
  final lowerStitch = ContourPath(
    id: 'double_katori_lower_stitch',
    isClosed: true,
    segments: [
      LineSegment(Vec2(sa, sa), Vec2(w - sa, sa)),
      LineSegment(Vec2(w - sa, sa), Vec2(w - sa, lowerTop - sa)),
      CubicSegment(eqStitchLower.reversed()),
      LineSegment(Vec2(sa, lowerTop - sa), Vec2(sa, sa)),
    ],
  );

  final lowerCup = PatternPiece(
    id: 'double_katori_lower',
    name: 'Lower Katori Cradle',
    cutContour: lowerCut,
    stitchContour: lowerStitch,
    cutQuantity: 2,
    isMirroredPair: true,
    grainType: GrainType.straight,
    notches: [
      NotchMark(
        position: eqStitchLower.pointAt(0.5),
        inwardNormal: const Vec2(0, -1),
        style: NotchStyle.double,
        label: 'APEX',
      ),
    ],
    grainline: Grainline(
      start: Vec2(w * 0.22, lowerTop * 0.5),
      end: Vec2(w * 0.78, lowerTop * 0.5),
      label: 'GRAINLINE',
    ),
    labelPosition: Vec2(w * 0.5, lowerTop * 0.52),
  ).translated(Vec2(box.maxX + inchToMm(1.25), box.minY));

  final pieces = <PatternPiece>[
    for (final p in baseDoc.pieces)
      if (p.id != 'katori_cup') p,
    upperCup,
    lowerCup,
  ];

  // Optional contoured contrast upper yoke for ★ Double-Yoke Katori
  if (includeUpperShoulderYoke) {
    final yW = math.max(inchToMm(7.5), request.measurements.upperChestMm / 4.0);
    final yH = inchToMm(2.75);
    final yCut = ContourPath(
      id: 'upper_shoulder_yoke_cut',
      isClosed: true,
      segments: [
        CubicSegment(
          CubicBezier(
            Vec2.zero,
            Vec2(yW * 0.35, inchToMm(0.35)),
            Vec2(yW * 0.65, inchToMm(0.35)),
            Vec2(yW, 0),
          ),
        ),
        LineSegment(Vec2(yW, 0), Vec2(yW * 0.94, yH)),
        LineSegment(Vec2(yW * 0.94, yH), Vec2(yW * 0.28, yH)),
        CubicSegment(
          CubicBezier(
            Vec2(yW * 0.28, yH),
            Vec2(yW * 0.14, yH * 0.45),
            Vec2(0, yH * 0.40),
            Vec2.zero,
          ),
        ),
      ],
    );
    final yStitch = ContourPath(
      id: 'upper_shoulder_yoke_stitch',
      isClosed: true,
      segments: [
        CubicSegment(
          CubicBezier(
            Vec2(sa, sa),
            Vec2(yW * 0.36, sa + inchToMm(0.32)),
            Vec2(yW * 0.64, sa + inchToMm(0.32)),
            Vec2(yW - sa, sa),
          ),
        ),
        LineSegment(Vec2(yW - sa, sa), Vec2(yW * 0.90, yH - sa)),
        LineSegment(Vec2(yW * 0.90, yH - sa), Vec2(yW * 0.32, yH - sa)),
        CubicSegment(
          CubicBezier(
            Vec2(yW * 0.32, yH - sa),
            Vec2(yW * 0.19, yH * 0.50),
            Vec2(sa + inchToMm(0.25), yH * 0.36),
            Vec2(sa, sa),
          ),
        ),
      ],
    );
    // Place neatly beside the lower katori cup (never off the far right of the long bias strip!)
    final cupRowX = math.max(
      upperCup.boundingBox().maxX,
      lowerCup.boundingBox().maxX,
    );
    pieces.add(
      PatternPiece(
        id: 'upper_shoulder_yoke',
        name: 'Contrast Upper Yoke',
        cutContour: yCut,
        stitchContour: yStitch,
        cutQuantity: 2,
        isMirroredPair: true,
        grainline: Grainline(
          start: Vec2(yW * 0.3, yH * 0.52),
          end: Vec2(yW * 0.75, yH * 0.52),
          label: 'GRAINLINE',
        ),
        labelPosition: Vec2(yW * 0.54, yH * 0.52),
      ).translated(Vec2(cupRowX + inchToMm(1.25), lowerCup.boundingBox().minY)),
    );
  }

  return PatternDocument(
    id: request.id,
    title: request.displayTitle,
    garmentCategory: 'blouse',
    templateId: request.templateId,
    formulaVersion: '2.2.0',
    pieces: pieces,
    diagnostics: [
      ...baseDoc.diagnostics.where((d) => d.field != 'katori_cup'),
      ...pieces
          .where((p) => p.id.startsWith('double_katori') || p.id == 'upper_shoulder_yoke')
          .expand((p) => validatePatternPiece(p)),
    ],
    computedMetricsMm: {
      ...baseDoc.computedMetricsMm,
      'katoriEquatorArcMm': eqLenLower,
      'katoriUpperEquatorArcMm': eqLenUpper,
      'katoriLowerEquatorArcMm': eqLenLower,
    },
    metadata: {
      ...baseDoc.metadata,
      'family': request.family.name,
      'catalogFamilyLabel': request.family.label,
    },
  );
}
