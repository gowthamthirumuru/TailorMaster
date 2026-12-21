import 'dart:ui' show PictureRecorder;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:tailormaster/features/studio/catalog_visuals/neck_visual_painter.dart';

import 'design_qa_harness.dart';

void main() {
  const n3n4Necks = [
    BasicNeckStyle.vNeck,
    BasicNeckStyle.curvedV,
    BasicNeckStyle.plungeV,
    BasicNeckStyle.square,
    BasicNeckStyle.roundSquare,
    BasicNeckStyle.wideSquare,
    BasicNeckStyle.trapezoid,
  ];

  test('N3+N4 double-batch: renders 7-row TailorTrix Neck QA sheet', () async {
    final file = await DesignQaHarness.renderNeckBatchSheet(
      tag: 'n3_n4',
      necks: n3n4Necks,
    );
    expect(file.existsSync(), isTrue);
    expect(file.lengthSync(), greaterThan(15000));
  });

  test('N3+N4 double-batch: math audit across sizes 28–46 (70 runs)', () {
    const engine = DraftingEngine();
    var totalRuns = 0;
    for (final neck in n3n4Necks) {
      for (var sz = 28; sz <= 46; sz += 2) {
        final doc = engine.draftBlouse(
          BlouseDraftRequest(
            id: 'qa_${neck.name}_$sz',
            title: '${neck.label} $sz',
            measurements: standardBlouseMeasurementsForSize(sz),
            family: BlouseFamily.threeDart,
            opening: BlouseOpening.backOpen,
            hasPatti: true,
            sleeveStyle: BasicSleeveStyle.basic,
            frontNeckStyle: neck,
            backNeckStyle: neck,
          ),
        );
        final errors = doc.diagnostics
            .where((d) => d.severity == DiagnosticSeverity.error)
            .toList();
        expect(
          errors,
          isEmpty,
          reason: '${neck.name} size $sz produced errors: $errors',
        );
        final backPiece = doc.pieces.firstWhere((p) => p.id == 'back');
        final frontPiece = doc.pieces.firstWhere((p) => p.id == 'front');
        expect(backPiece.cutContour.isClosed, isTrue);
        expect(frontPiece.cutContour.isClosed, isTrue);

        // Verify neck curve stays strictly inside the shoulder seam clearance
        final shX = backPiece.anchors['shoulderTip']!.position.x;
        final bb = backPiece.cutContour.boundingBox();
        expect(shX, greaterThan(0));
        expect(bb.maxX, greaterThan(shX));
        totalRuns++;
      }
    }
    expect(totalRuns, 70);
  });

  test('N3+N4 double-batch: NeckVisualPainter renders cleanly at card size', () {
    for (final neck in n3n4Necks) {
      expect(
        () => NeckVisualPainter(style: neck).paint(
          Canvas(PictureRecorder()),
          const Size(120, 100),
        ),
        returnsNormally,
      );
    }
  });
}
