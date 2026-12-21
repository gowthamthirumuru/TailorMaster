import 'dart:math' as math;

import '../../ir/annotations.dart';
import '../../ir/contour_path.dart';
import '../../ir/pattern_document.dart';
import '../../ir/pattern_piece.dart';
import '../../math/units.dart';
import '../../math/vec2.dart';
import 'blouse_helpers.dart';
import 'blouse_inputs.dart';
import 'three_dart_blouse.dart';

/// Parametric generator for the classic **4-Dart Fitted Blouse** (`FO/BO` × `WP/WOP`).
///
/// Builds on the validated 3-Dart block and adds the **4th Side-Seam Dart**
/// anchored **exactly on the slanted side seam segment** aimed squarely toward
/// the bust apex (stopped `1.25"` short for smooth shaping).
PatternDocument draftFourDartBlouse(BlouseDraftRequest request) {
  final sideDartHalfIntake = inchToMm(0.32);
  final sideDartIntake = sideDartHalfIntake * 2.0; // 0.64" compensated on side seam!
  final baseDoc = draftThreeDartBlouse(
    request,
    extraSideDartIntakeMm: sideDartIntake,
  );
  final pieces = <PatternPiece>[];

  for (final piece in baseDoc.pieces) {
    if (piece.id != 'front') {
      pieces.add(piece);
      continue;
    }

    final apex = piece.anchors['apex']?.position ?? piece.boundingBox().center;
    final box = piece.boundingBox();

    // Locate the slanted side-seam LineSegment on the right outer cut edge
    // (descending line whose midpoint X is farthest right).
    LineSegment? sideSeg;
    var bestMidX = double.negativeInfinity;
    for (final seg in piece.cutContour.segments.whereType<LineSegment>()) {
      final dy = (seg.end.y - seg.start.y).abs();
      if (dy < inchToMm(2.0)) continue;
      final midX = 0.5 * (seg.start.x + seg.end.x);
      if (midX > bestMidX) {
        bestMidX = midX;
        sideSeg = seg;
      }
    }

    final halfIntake = sideDartHalfIntake;
    late final Vec2 dartBase;
    late final Vec2 legStart;
    late final Vec2 legEnd;

    if (sideSeg != null) {
      final topPt = sideSeg.start.y >= sideSeg.end.y
          ? sideSeg.start
          : sideSeg.end;
      final botPt = sideSeg.start.y >= sideSeg.end.y
          ? sideSeg.end
          : sideSeg.start;
      final sideY = safeClamp(
        apex.y - inchToMm(0.45),
        botPt.y + halfIntake + inchToMm(0.35),
        topPt.y - halfIntake - inchToMm(0.5),
      );
      final dy = topPt.y - botPt.y;
      final t = dy > 1e-6 ? ((sideY - botPt.y) / dy).clamp(0.0, 1.0) : 0.5;
      dartBase = botPt.lerp(topPt, t);
      final tan = (topPt - botPt).normalized();
      legStart = dartBase - tan * halfIntake;
      legEnd = dartBase + tan * halfIntake;
    } else {
      final sideY = safeClamp(
        apex.y - inchToMm(0.45),
        box.minY + inchToMm(1.25),
        box.maxY - inchToMm(2.0),
      );
      dartBase = Vec2(box.maxX, sideY);
      legStart = Vec2(box.maxX, sideY - halfIntake);
      legEnd = Vec2(box.maxX, sideY + halfIntake);
    }

    final toApex = apex - dartBase;
    final stopDist = math.min(inchToMm(1.25), toApex.length * 0.45);
    final dir = toApex.length > 1e-6 ? toApex.normalized() : const Vec2(-1, 0);

    final sideDart = DartAnnotation(
      id: 'front_side_dart',
      apex: apex,
      legStart: legStart,
      legEnd: legEnd,
      stitchStopPoint: apex - dir * stopDist,
      intakeMm: halfIntake * 2.0,
      label: 'Side Dart',
    );

    pieces.add(
      PatternPiece(
        id: piece.id,
        name: 'Front Part (4-Dart)',
        cutContour: piece.cutContour,
        stitchContour: piece.stitchContour,
        cutQuantity: piece.cutQuantity,
        isCutOnFold: piece.isCutOnFold,
        isMirroredPair: piece.isMirroredPair,
        grainType: piece.grainType,
        internalCutouts: piece.internalCutouts,
        internalLines: piece.internalLines,
        foldEdges: piece.foldEdges,
        darts: [...piece.darts, sideDart],
        notches: piece.notches,
        drillHoles: piece.drillHoles,
        grainline: piece.grainline,
        anchors: piece.anchors,
        dimensions: piece.dimensions,
        labelPosition: piece.labelPosition,
      ),
    );
  }

  return PatternDocument(
    id: baseDoc.id,
    title: request.displayTitle,
    garmentCategory: baseDoc.garmentCategory,
    templateId: request.templateId,
    formulaVersion: '1.1.0',
    pieces: pieces,
    diagnostics: baseDoc.diagnostics,
    computedMetricsMm: {...baseDoc.computedMetricsMm, 'frontDartCount': 4.0},
    metadata: {...baseDoc.metadata, 'family': BlouseFamily.fourDart.name},
  );
}
