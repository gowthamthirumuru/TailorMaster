import 'dart:ui' show PictureRecorder;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:tailormaster/features/studio/catalog_visuals/backdrop_visual_painter.dart';

import 'design_qa_harness.dart';

void main() {
  const d9d10Drops = [
    BackDropStyle.singleBowNape,
    BackDropStyle.oversizedStatementBow,
    BackDropStyle.potliButtonLoop,
    BackDropStyle.hookEyeOpen,
    BackDropStyle.invisibleSideZipClosed,
  ];

  test('D9+D10 back drops: renders 5-row TailorTrix Back Drop QA sheet', () async {
    final file = await DesignQaHarness.renderBackDropBatchSheet(
      tag: 'd9_d10',
      drops: d9d10Drops,
    );
    expect(file.existsSync(), isTrue);
    expect(file.lengthSync(), greaterThan(15000));
  });

  test('D9+D10 back drops: math audit across sizes 28–46 (50 runs)', () {
    const engine = DraftingEngine();
    var totalRuns = 0;
    for (final drop in d9d10Drops) {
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
        if (drop == BackDropStyle.singleBowNape ||
            drop == BackDropStyle.oversizedStatementBow) {
          final bowPieces = doc.pieces.where((p) => p.id.endsWith('_bow'));
          expect(bowPieces, isNotEmpty);
          for (final bp in bowPieces) {
            expect(bp.cutContour.isClosed, isTrue);
            expect(bp.stitchContour, isNotNull);
            expect(bp.stitchContour!.isClosed, isTrue);
          }
        }
        totalRuns++;
      }
    }
    expect(totalRuns, 50);
  });

  test('D9+D10 back drops: BackDropVisualPainter renders cleanly at card size', () {
    for (final drop in d9d10Drops) {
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
