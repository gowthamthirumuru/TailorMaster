import 'dart:ui' show PictureRecorder;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:tailormaster/features/studio/catalog_visuals/backdrop_visual_painter.dart';

import 'design_qa_harness.dart';

void main() {
  const d3d4Drops = [
    BackDropStyle.squareJharokhaWindow,
    BackDropStyle.roundMoonWindow,
    BackDropStyle.archBridgeWindow,
    BackDropStyle.butterflyTwinWings,
    BackDropStyle.twinPetalDrop,
    BackDropStyle.lotusBackCutout,
  ];

  test('D3+D4 back drops: renders 6-row TailorTrix Back Drop QA sheet', () async {
    final file = await DesignQaHarness.renderBackDropBatchSheet(
      tag: 'd3_d4',
      drops: d3d4Drops,
    );
    expect(file.existsSync(), isTrue);
    expect(file.lengthSync(), greaterThan(15000));
  });

  test('D3+D4 back drops: math audit across sizes 28–46 (60 runs)', () {
    const engine = DraftingEngine();
    var totalRuns = 0;
    for (final drop in d3d4Drops) {
      for (var sz = 28; sz <= 46; sz += 2) {
        final doc = engine.draftBlouse(
          BlouseDraftRequest(
            id: 'qa_${drop.name}_$sz',
            title: '${drop.label} $sz',
            measurements: standardBlouseMeasurementsForSize(sz),
            family: BlouseFamily.threeDart,
            opening: BlouseOpening.backOpen,
            hasPatti: true,
            sleeveStyle: BasicSleeveStyle.short,
            frontNeckStyle: BasicNeckStyle.round,
            backNeckStyle: BasicNeckStyle.close,
            backDropStyle: drop,
          ),
        );
        final errors = doc.diagnostics
            .where((d) => d.severity == DiagnosticSeverity.error)
            .toList();
        expect(errors, isEmpty, reason: '${drop.name} size $sz: $errors');
        final backPiece = doc.pieces.firstWhere((p) => p.id == 'back');
        final expectedCount = switch (drop) {
          BackDropStyle.archBridgeWindow ||
          BackDropStyle.butterflyTwinWings ||
          BackDropStyle.twinPetalDrop => 2,
          BackDropStyle.lotusBackCutout => 3,
          _ => 1,
        };
        expect(backPiece.internalCutouts.length, expectedCount);
        final bb = backPiece.cutContour.boundingBox();
        for (final hole in backPiece.internalCutouts) {
          expect(hole.isClosed, isTrue);
          final hb = hole.boundingBox();
          expect(hb.minX, greaterThan(bb.minX));
          expect(hb.maxX, lessThan(bb.maxX));
          expect(hb.minY, greaterThan(bb.minY));
          expect(hb.maxY, lessThan(bb.maxY));
        }
        totalRuns++;
      }
    }
    expect(totalRuns, 60);
  });

  test('D3+D4 back drops: BackDropVisualPainter renders cleanly at card size', () {
    for (final drop in d3d4Drops) {
      expect(
        () => BackDropVisualPainter(style: drop).paint(
          Canvas(PictureRecorder()),
          const Size(120, 100),
        ),
        returnsNormally,
      );
    }
  });
}
