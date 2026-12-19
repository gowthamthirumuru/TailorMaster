import '../../ir/contour_path.dart';
import '../../ir/pattern_document.dart';
import '../../ir/pattern_piece.dart';
import '../../math/units.dart';
import '../../validation/diagnostics.dart';
import 'blouse_inputs.dart';
import 'princess_blouse.dart';

/// Parametric generator for the **Sabyasachi Designer Blouse** — deep sculpted
/// sweetheart/V princess bodice paired with a broad contoured midriff yoke belt
/// (`sabya_belt`, honoring `pattiHookSideHeightMm` or defaulting to `4.25"`).
///
/// Passes `hasPatti: true` into [draftPrincessBlouse] so the upper princess
/// panels are shortened by the exact net belt height (zero +4" bloat!).
PatternDocument draftSabyasachiBlouse(BlouseDraftRequest request) {
  final beltHookH =
      request.customization.pattiHookSideHeightMm ?? inchToMm(4.25);

  final effectiveRequest = BlouseDraftRequest(
    id: request.id,
    title: request.title ?? request.displayTitle,
    measurements: request.measurements,
    family: BlouseFamily.sabyasachi,
    opening: request.opening,
    hasPatti: true,
    sleeveStyle: request.sleeveStyle,
    frontNeckStyle: request.frontNeckStyle,
    backNeckStyle: request.backNeckStyle,
    customization: request.customization,
    fitPreset: request.fitPreset,
  );

  final princessDoc = draftPrincessBlouse(
    effectiveRequest,
    pattiId: 'sabya_belt',
    pattiName: 'Sabyasachi Belt Yoke',
    overrideHookSideHeightMm: beltHookH,
  );

  final pieces = <PatternPiece>[
    for (final p in princessDoc.pieces)
      if (p.id == 'princess_center')
        PatternPiece(
          id: 'sabya_center',
          name: 'Sabya Center Cup',
          cutContour: ContourPath(
            id: 'sabya_center_cut',
            isClosed: p.cutContour.isClosed,
            segments: p.cutContour.segments,
          ),
          stitchContour: p.stitchContour,
          cutQuantity: p.cutQuantity,
          isCutOnFold: p.isCutOnFold,
          isMirroredPair: p.isMirroredPair,
          grainType: p.grainType,
          internalCutouts: p.internalCutouts,
          internalLines: p.internalLines,
          foldEdges: p.foldEdges,
          darts: p.darts,
          notches: p.notches,
          drillHoles: p.drillHoles,
          grainline: p.grainline,
          anchors: p.anchors,
          dimensions: p.dimensions,
          labelPosition: p.labelPosition,
        )
      else if (p.id == 'princess_side')
        PatternPiece(
          id: 'sabya_side',
          name: 'Sabya Side Panel',
          cutContour: ContourPath(
            id: 'sabya_side_cut',
            isClosed: p.cutContour.isClosed,
            segments: p.cutContour.segments,
          ),
          stitchContour: p.stitchContour,
          cutQuantity: p.cutQuantity,
          isCutOnFold: p.isCutOnFold,
          isMirroredPair: p.isMirroredPair,
          grainType: p.grainType,
          internalCutouts: p.internalCutouts,
          internalLines: p.internalLines,
          foldEdges: p.foldEdges,
          darts: p.darts,
          notches: p.notches,
          drillHoles: p.drillHoles,
          grainline: p.grainline,
          anchors: p.anchors,
          dimensions: p.dimensions,
          labelPosition: p.labelPosition,
        )
      else
        p,
  ];

  final beltPiece = princessDoc.pieceById('sabya_belt')!;
  return PatternDocument(
    id: request.id,
    title: request.displayTitle,
    garmentCategory: 'blouse',
    templateId: request.templateId,
    formulaVersion: '1.1.0',
    pieces: pieces,
    diagnostics: [
      ...princessDoc.diagnostics,
      const PatternDiagnostic(
        severity: DiagnosticSeverity.info,
        code: 'SABYA_BELT_LINING',
        message:
            'Fuse heavy cotton interlining inside Sabyasachi Belt Yoke for crisp bridal waist hold.',
      ),
    ],
    computedMetricsMm: {
      ...princessDoc.computedMetricsMm,
      'sabyaBeltHeight': beltPiece.boundingBox().width,
    },
    metadata: {
      ...princessDoc.metadata,
      'family': BlouseFamily.sabyasachi.name,
      'hasPatti': 'true',
    },
  );
}
