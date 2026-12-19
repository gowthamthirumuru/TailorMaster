import '../../ir/pattern_document.dart';
import '../../ir/pattern_piece.dart';
import '../../math/units.dart';
import '../../math/vec2.dart';
import '../../validation/diagnostics.dart';
import 'blouse_helpers.dart';
import 'blouse_inputs.dart';
import 'blouse_parts.dart';
import 'princess_blouse.dart';

/// Parametric generator for the **Sabyasachi Designer Blouse** — deep sculpted
/// sweetheart/V princess bodice paired with a broad contoured midriff yoke belt
/// (`sabya_belt`, ~3.5"–4.25" high) suited for bridal & padded-cup tailoring.
PatternDocument draftSabyasachiBlouse(BlouseDraftRequest request) {
  // Force yoke belt present on Sabyasachi silhouette and keep princess geometry.
  final effectiveRequest = BlouseDraftRequest(
    id: request.id,
    title: request.title ?? request.displayTitle,
    measurements: request.measurements,
    family: BlouseFamily.sabyasachi,
    opening: request.opening,
    hasPatti: false, // We append our own broad sculpted midriff belt below.
    sleeveStyle: request.sleeveStyle,
    frontNeckStyle: request.frontNeckStyle,
    backNeckStyle: request.backNeckStyle,
    customization: request.customization,
    fitPreset: request.fitPreset,
  );

  final princessDoc = draftPrincessBlouse(effectiveRequest);
  final metrics = computeDerivedBlouseMetrics(effectiveRequest);
  final sideSeam = effectiveRequest.customization.includeFrontSeamAllowance
      ? (effectiveRequest.customization.sideSeamMm ??
            inchToMm(effectiveRequest.fitPreset.defaultSideSeamIn))
      : 0.0;
  final placket = effectiveRequest.opening == BlouseOpening.frontOpen
      ? (effectiveRequest.customization.hookSeamMm ??
            inchToMm(effectiveRequest.fitPreset.defaultHookSeamIn))
      : 0.0;

  final backBox = princessDoc.pieceById('back')!.boundingBox();
  final beltResult = buildSharedCrossPattiPiece(
    request: effectiveRequest,
    metrics: metrics,
    sideSeam: sideSeam,
    placket: placket,
    origin: Vec2(backBox.maxX + inchToMm(1.5), inchToMm(1.5)),
    id: 'sabya_belt',
    name: 'Sabyasachi Belt Yoke',
    overrideHookSideHeightMm: inchToMm(4.25),
  );

  final pieces = <PatternPiece>[
    for (final p in princessDoc.pieces)
      if (p.id == 'princess_center')
        PatternPiece(
          id: 'sabya_center',
          name: 'Sabya Center Cup',
          cutContour: p.cutContour,
          stitchContour: p.stitchContour,
          cutQuantity: p.cutQuantity,
          isCutOnFold: p.isCutOnFold,
          isMirroredPair: p.isMirroredPair,
          grainType: p.grainType,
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
          cutContour: p.cutContour,
          stitchContour: p.stitchContour,
          cutQuantity: p.cutQuantity,
          isCutOnFold: p.isCutOnFold,
          isMirroredPair: p.isMirroredPair,
          grainType: p.grainType,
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
    beltResult.piece,
  ];

  return PatternDocument(
    id: request.id,
    title: request.displayTitle,
    garmentCategory: 'blouse',
    templateId: request.templateId,
    formulaVersion: '1.0.0',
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
      'sabyaBeltTopArc': beltResult.netCurveLenMm,
    },
    metadata: {
      ...princessDoc.metadata,
      'family': BlouseFamily.sabyasachi.name,
      'hasPatti': 'true',
    },
  );
}
