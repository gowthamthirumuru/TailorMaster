import 'dart:ui' show PictureRecorder;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:tailormaster/features/studio/catalog_visuals/backdrop_visual_painter.dart';

import 'design_qa_harness.dart';

void main() {
  const d7d8Drops = [
    BackDropStyle.classicDoriLatkan,
    BackDropStyle.doubleDoriTie,
    BackDropStyle.scallopedBorderOpen,
    BackDropStyle.crissCrossLattice,
    BackDropStyle.strappyHorizontalBars,
    BackDropStyle.chevronStrappy,
  ];

  test('D7+D8 back drops: renders 6-row TailorTrix Back Drop QA sheet', () async {
    final file = await DesignQaHarness.renderBackDropBatchSheet(
      tag: 'd7_d8',
      drops: d7d8Drops,
    );
    expect(file.existsSync(), isTrue);
    expect(file.lengthSync(), greaterThan(15000));
  });

  test('D7+D8 back drops: math audit across sizes 28–46 (60 runs)', () {
    const engine = DraftingEngine();
    var totalRuns = 0;
    for (final drop in d7d8Drops) {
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
        // Verify generated strap/cord extra pieces carry closed cut & stitch contours
        if (drop != BackDropStyle.scallopedBorderOpen) {
          final extras = doc.pieces.where(
            (p) =>
                p.id == 'dori_cord' ||
                p.id == 'lattice_strap' ||
                p.id == 'back_bar_strip' ||
                p.id == 'chevron_strap',
          );
          expect(extras, isNotEmpty, reason: '${drop.name} must emit strap/cord piece');
          for (final ep in extras) {
            expect(ep.cutContour.isClosed, isTrue);
            expect(ep.stitchContour, isNotNull);
            expect(ep.stitchContour!.isClosed, isTrue);
          }
        }
        totalRuns++;
      }
    }
    expect(totalRuns, 60);
  });

  test('D7+D8 back drops: BackDropVisualPainter renders cleanly at card size', () {
    for (final drop in d7d8Drops) {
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
