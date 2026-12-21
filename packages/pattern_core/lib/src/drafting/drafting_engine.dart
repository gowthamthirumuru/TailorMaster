import 'dart:math' as math;

import '../data/catalog_registry.dart';
import '../ir/pattern_document.dart';
import '../ir/pattern_piece.dart';
import '../math/units.dart';
import '../math/vec2.dart';
import '../validation/geometry_validator.dart';
import 'backdrops/backdrop_cutout_builder.dart';
import 'blouse/blouse_helpers.dart';
import 'blouse/blouse_inputs.dart';
import 'blouse/extended_blouses.dart';
import 'blouse/four_dart_blouse.dart';
import 'blouse/katori_blouse.dart';
import 'blouse/princess_blouse.dart';
import 'blouse/sabyasachi_blouse.dart';
import 'blouse/three_dart_blouse.dart';
import 'collars/collar_builder.dart';
import 'necks/neck_shapes.dart';
import 'patches/patch_template_builder.dart';
import 'sleeves/fancy_sleeves.dart';

/// Central entry point dispatching garment drafting requests into pure
/// parametric generators across all **27 blouse families**, **42 sleeves**,
/// **48 necklines**, **18 collars**, **34 back drops**, and **26 patches**
/// (`195` catalog building blocks).
class DraftingEngine {
  const DraftingEngine();

  PatternDocument draftBlouse(BlouseDraftRequest request) {
    final safeSleeve = CatalogCompatibility.effectiveSleeve(
      request.family,
      request.sleeveStyle,
    );
    final effectiveReq = safeSleeve == request.sleeveStyle
        ? request
        : BlouseDraftRequest(
            id: request.id,
            title: request.title,
            measurements: request.measurements,
            family: request.family,
            opening: request.opening,
            hasPatti: request.hasPatti,
            sleeveStyle: safeSleeve,
            frontNeckStyle: request.frontNeckStyle,
            backNeckStyle: request.backNeckStyle,
            collarStyle: request.collarStyle,
            backDropStyle: request.backDropStyle,
            patchStyle: request.patchStyle,
            peplumLengthMm: request.peplumLengthMm,
            jacketExtensionMm: request.jacketExtensionMm,
            customization: request.customization,
            fitPreset: request.fitPreset,
          );

    final baseDoc = switch (effectiveReq.family) {
      BlouseFamily.threeDart => draftThreeDartBlouse(effectiveReq),
      BlouseFamily.fourDart => draftFourDartBlouse(effectiveReq),
      BlouseFamily.princess => draftPrincessBlouse(effectiveReq),
      BlouseFamily.katori => draftKatoriBlouse(effectiveReq),
      BlouseFamily.sabyasachi => draftSabyasachiBlouse(effectiveReq),
      _ => draftExtendedBlouse(effectiveReq),
    };

    return _applyCatalogAddOns(baseDoc, effectiveReq);
  }

  PatternDocument _applyCatalogAddOns(
    PatternDocument doc,
    BlouseDraftRequest req,
  ) {
    final spec = sleeveSpecFor(req.sleeveStyle);
    final needsSleeveSwap = spec.isBiasStrapOnly ||
        spec.isSingleDrape ||
        spec.isCircularFlounce ||
        spec.isCape ||
        spec.cuffHeightIn > 0 ||
        spec.hasRuffleTiers > 0 ||
        spec.hasColdShoulderCutout ||
        spec.hasKeyholeCutout ||
        spec.hasMaggamFrame ||
        spec.hasPleatGuides ||
        spec.hasForearmSlit ||
        spec.hasMidBand;
    final needsCollar = req.collarStyle != CollarStyle.none &&
        CatalogCompatibility.isCollarCompatible(req.family, req.collarStyle);
    final needsBackDrop = req.backDropStyle != BackDropStyle.none;
    final needsPatch = req.patchStyle != PatchStyle.none;

    if (!needsSleeveSwap && !needsCollar && !needsBackDrop && !needsPatch) {
      return doc;
    }

    final metrics = computeDerivedBlouseMetrics(req);
    final gap = inchToMm(1.5);
    final pieces = <PatternPiece>[];
    Vec2? sleeveOrigin;

    for (final p in doc.pieces) {
      if (needsSleeveSwap && p.id == 'sleeve') {
        sleeveOrigin = Vec2(p.boundingBox().minX, p.boundingBox().minY);
        continue;
      }
      pieces.add(p);
    }

    // Re-add upgraded sleeve + companion cuff/band/flounce/drape pieces.
    if (needsSleeveSwap) {
      final origin = sleeveOrigin ?? Vec2(0, _maxY(pieces) + gap);
      final slvPieces = buildSleevePieces(
        request: req,
        metrics: metrics,
        origin: origin,
      );
      if (CatalogCompatibility.isSingleSleeveOnly(req.family)) {
        pieces.addAll(slvPieces.map((s) => _withCutQty(s, 1)));
      } else {
        pieces.addAll(slvPieces);
      }
    }

    var cursorX = _maxX(pieces) + gap;
    final baseY = inchToMm(1.5);

    // Apply Back Drop cutouts / straps / closures onto Back Part.
    if (needsBackDrop) {
      final backIdx = pieces.indexWhere((p) => p.id == 'back');
      if (backIdx >= 0) {
        final bd = applyBackDropStyle(
          backPiece: pieces[backIdx],
          style: req.backDropStyle,
          extraOrigin: Vec2(cursorX, baseY),
        );
        pieces[backIdx] = bd.backPiece;
        for (final ep in bd.extraPieces) {
          pieces.add(ep);
          cursorX = math.max(cursorX, ep.boundingBox().maxX + gap);
        }
      }
    }

    // Build parametric Collars from EXACT measured bodice neck arcs (BN + FN).
    if (needsCollar) {
      final backNeckSegs = buildNeckCurveSegments(
        style: req.backNeckStyle,
        centerX: 0,
        bottomY: 0,
        neckTopX: metrics.neckTopXMm,
        topY: metrics.effectiveBackNeckDepthMm,
        broadWidthMm: req.customization.backNeckBroadMm ??
            math.max(metrics.neckTopXMm + inchToMm(0.5), inchToMm(3.0)),
        maxAllowedX: math.max(
          metrics.neckTopXMm + inchToMm(0.25),
          metrics.effectiveHalfShoulderMm - inchToMm(0.25),
        ),
      );
      final frontNeckSegs = buildNeckCurveSegments(
        style: req.frontNeckStyle,
        centerX: 0,
        bottomY: 0,
        neckTopX: metrics.neckTopXMm,
        topY: metrics.effectiveFrontNeckDepthMm,
        broadWidthMm: req.customization.frontNeckBroadMm ??
            math.max(metrics.neckTopXMm + inchToMm(0.35), inchToMm(2.9)),
        maxAllowedX: math.max(
          metrics.neckTopXMm + inchToMm(0.25),
          metrics.effectiveHalfShoulderMm - inchToMm(0.25),
        ),
      );
      final backArc = measureNeckArcMm(backNeckSegs);
      final frontArc = measureNeckArcMm(frontNeckSegs);
      final collarPieces = buildCollarPieces(
        style: req.collarStyle,
        backNeckArcMm: backArc,
        frontNeckArcMm: frontArc,
        origin: Vec2(cursorX, baseY),
      );
      for (final cp in collarPieces) {
        pieces.add(cp);
        cursorX = math.max(cursorX, cp.boundingBox().maxX + gap);
      }
    }

    // Build Patch / Yoke / Border Templates.
    if (needsPatch) {
      final patchPieces = buildPatchTemplatePieces(
        style: req.patchStyle,
        neckSpanMm: metrics.neckTopXMm * 2.0,
        neckDepthMm: metrics.effectiveBackNeckDepthMm,
        waistQuarterMm: metrics.effectiveWaistMm / 4.0,
        origin: Vec2(cursorX, baseY),
      );
      pieces.addAll(patchPieces);
    }

    // Recompute clean diagnostics across updated pieces.
    final preservedDiags = doc.diagnostics
        .where((d) => d.code != 'OPEN_CUT_CONTOUR' && d.code != 'DEGENERATE_AREA' && d.code != 'SELF_INTERSECTING_CUT' && d.code != 'DISCONNECTED_CUT_CONTOUR')
        .where((d) => d.field == null || pieces.any((p) => p.id == d.field))
        .toList();
    final pieceDiags = pieces.expand((pc) => validatePatternPiece(pc));

    return PatternDocument(
      id: doc.id,
      title: doc.title,
      garmentCategory: doc.garmentCategory,
      templateId: doc.templateId,
      formulaVersion: doc.formulaVersion,
      pieces: pieces,
      diagnostics: [...preservedDiags, ...pieceDiags],
      computedMetricsMm: doc.computedMetricsMm,
      metadata: {
        ...doc.metadata,
        'collarStyle': req.collarStyle.label,
        'backDropStyle': req.backDropStyle.label,
        'patchStyle': req.patchStyle.label,
      },
    );
  }

  double _maxX(List<PatternPiece> pieces) =>
      pieces.fold(0.0, (m, p) => math.max(m, p.boundingBox().maxX));

  double _maxY(List<PatternPiece> pieces) =>
      pieces.fold(0.0, (m, p) => math.max(m, p.boundingBox().maxY));

  PatternPiece _withCutQty(PatternPiece p, int qty) => PatternPiece(
    id: p.id,
    name: p.name,
    cutContour: p.cutContour,
    stitchContour: p.stitchContour,
    cutQuantity: qty,
    isCutOnFold: p.isCutOnFold,
    isMirroredPair: false,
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
  );
}
