import 'dart:ui' show PictureRecorder;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:tailormaster/features/studio/catalog_visuals/backdrop_visual_painter.dart';

import 'design_qa_harness.dart';

void main() {
  const d1d2Drops = [
    BackDropStyle.none,
    BackDropStyle.keyholeDrop,
    BackDropStyle.doubleKeyhole,
    BackDropStyle.tripleStackedDrop,
    BackDropStyle.teardropBack,
    BackDropStyle.diamondWindow,
    BackDropStyle.heartCutout,
  ];

  test('D1+D2 back drops: renders 7-row TailorTrix Back Drop QA sheet', () async {
    final file = await DesignQaHarness.renderBackDropBatchSheet(
      tag: 'd1_d2',
      drops: d1d2Drops,
    );
    expect(file.existsSync(), isTrue);
    expect(file.lengthSync(), greaterThan(15000));
  });

  test('D1+D2 back drops: math audit across sizes 28–46 (70 runs)', () {
    const engine = DraftingEngine();
    var totalRuns = 0;
    for (final drop in d1d2Drops) {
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
            backNeckStyle: drop == BackDropStyle.none
                ? BasicNeckStyle.uDeep
                : BasicNeckStyle.close,
            backDropStyle: drop,
          ),
        );
        final errors = doc.diagnostics
            .where((d) => d.severity == DiagnosticSeverity.error)
            .toList();
        expect(errors, isEmpty, reason: '${drop.name} size $sz: $errors');
        final backPiece = doc.pieces.firstWhere((p) => p.id == 'back');
        if (drop != BackDropStyle.none) {
          final expectedCount = switch (drop) {
            BackDropStyle.doubleKeyhole => 2,
            BackDropStyle.tripleStackedDrop => 3,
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
        }
        totalRuns++;
      }
    }
    expect(totalRuns, 70);
  });

  test('D1+D2 back drops: BackDropVisualPainter renders cleanly at card size', () {
    for (final drop in d1d2Drops) {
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
