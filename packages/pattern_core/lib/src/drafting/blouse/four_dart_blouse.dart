import '../../ir/annotations.dart';
import '../../ir/pattern_document.dart';
import '../../ir/pattern_piece.dart';
import '../../math/units.dart';
import '../../math/vec2.dart';
import 'blouse_inputs.dart';
import 'three_dart_blouse.dart';

/// Parametric generator for the classic **4-Dart Fitted Blouse** (`FO/BO` × `WP/WOP`).
///
/// Builds on the validated 3-Dart block and adds the **4th Side-Seam Dart**
/// aimed squarely toward the bust apex (stopped `1.25"` short for smooth shaping).
PatternDocument draftFourDartBlouse(BlouseDraftRequest request) {
  final baseDoc = draftThreeDartBlouse(request);
  final pieces = <PatternPiece>[];

  for (final piece in baseDoc.pieces) {
    if (piece.id != 'front') {
      pieces.add(piece);
      continue;
    }

    final apex = piece.anchors['apex']?.position ?? piece.boundingBox().center;
    final box = piece.boundingBox();
    final sideY = (apex.y - inchToMm(0.45)).clamp(
      box.minY + inchToMm(1.25),
      box.maxY - inchToMm(2.0),
    );
    final sideEdgeX = box.maxX;
    final dartBase = Vec2(sideEdgeX, sideY);
    final dir = (apex - dartBase).normalized();
    final halfIntake = inchToMm(0.32);

    final sideDart = DartAnnotation(
      id: 'front_side_dart',
      apex: apex,
      legStart: Vec2(sideEdgeX, sideY - halfIntake),
      legEnd: Vec2(sideEdgeX, sideY + halfIntake),
      stitchStopPoint: apex - dir * inchToMm(1.25),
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
    formulaVersion: '1.0.0',
    pieces: pieces,
    diagnostics: baseDoc.diagnostics,
    computedMetricsMm: {...baseDoc.computedMetricsMm, 'frontDartCount': 4.0},
    metadata: {...baseDoc.metadata, 'family': BlouseFamily.fourDart.name},
  );
}
