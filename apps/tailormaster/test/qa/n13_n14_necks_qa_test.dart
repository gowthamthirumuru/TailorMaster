import 'dart:ui' show PictureRecorder;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:tailormaster/features/studio/catalog_visuals/neck_visual_painter.dart';

import 'design_qa_harness.dart';

void main() {
  const n13n14Necks = [
    BasicNeckStyle.threePointCurve,
    BasicNeckStyle.queenAnneFramed,
    BasicNeckStyle.templeGopuram,
    BasicNeckStyle.cowlDraped,
    BasicNeckStyle.halterTaper,
    BasicNeckStyle.crescentSplit,
    BasicNeckStyle.origamiVFold,
  ];

  test('N13+N14 double-batch: renders 7-row TailorTrix Neck QA sheet', () async {
    final file = await DesignQaHarness.renderNeckBatchSheet(
      tag: 'n13_n14',
      necks: n13n14Necks,
    );
    expect(file.existsSync(), isTrue);
    expect(file.lengthSync(), greaterThan(15000));
  });

  test('N13+N14 double-batch: math audit across sizes 28–46 (70 runs)', () {
    const engine = DraftingEngine();
    var totalRuns = 0;
    for (final neck in n13n14Necks) {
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
        totalRuns++;
      }
    }
    expect(totalRuns, 70);
  });

  test('N13+N14 double-batch: NeckVisualPainter renders cleanly at card size', () {
    for (final neck in n13n14Necks) {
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
