import 'dart:ui' show PictureRecorder;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:tailormaster/features/studio/catalog_visuals/collar_visual_painter.dart';

import 'design_qa_harness.dart';

void main() {
  const c2c3Collars = [
    CollarStyle.classicShirtPoint,
    CollarStyle.cutawaySpreadShirt,
    CollarStyle.highTurtleMock,
    CollarStyle.peterPanRounded,
    CollarStyle.scallopedFlat,
    CollarStyle.flatBoatBand,
  ];

  test('C2+C3 double-batch: renders 6-row TailorTrix Collar QA sheet', () async {
    final file = await DesignQaHarness.renderCollarBatchSheet(
      tag: 'c2_c3',
      collars: c2c3Collars,
    );
    expect(file.existsSync(), isTrue);
    expect(file.lengthSync(), greaterThan(15000));
  });

  test('C2+C3 double-batch: math audit across sizes 28–46 (60 runs)', () {
    const engine = DraftingEngine();
    var totalRuns = 0;
    for (final collar in c2c3Collars) {
      for (var sz = 28; sz <= 46; sz += 2) {
        final doc = engine.draftBlouse(
          BlouseDraftRequest(
            id: 'qa_${collar.name}_$sz',
            title: '${collar.label} $sz',
            measurements: standardBlouseMeasurementsForSize(sz),
            family: BlouseFamily.threeDart,
            opening: BlouseOpening.frontOpen,
            hasPatti: true,
            sleeveStyle: BasicSleeveStyle.basic,
            frontNeckStyle: BasicNeckStyle.close,
            backNeckStyle: BasicNeckStyle.close,
            collarStyle: collar,
          ),
        );
        final errors = doc.diagnostics
            .where((d) => d.severity == DiagnosticSeverity.error)
            .toList();
        expect(errors, isEmpty, reason: '${collar.name} size $sz: $errors');
        final collarPieces = doc.pieces
            .where((p) => p.id.startsWith('collar_'))
            .toList();
        expect(collarPieces, isNotEmpty);
        for (final p in collarPieces) {
          expect(p.cutContour.isClosed, isTrue);
          expect(p.stitchContour, isNotNull,
              reason: '${p.id} must have a concentric stitchContour');
          expect(p.stitchContour!.isClosed, isTrue);
        }
        totalRuns++;
      }
    }
    expect(totalRuns, 60);
  });

  test('C2+C3 double-batch: CollarVisualPainter renders cleanly at card size', () {
    for (final collar in c2c3Collars) {
      expect(
        () => CollarVisualPainter(style: collar).paint(
          Canvas(PictureRecorder()),
          const Size(120, 100),
        ),
        returnsNormally,
      );
    }
  });
}
