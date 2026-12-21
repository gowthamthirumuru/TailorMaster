import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:tailormaster/features/studio/catalog_visuals/collar_visual_painter.dart';
import 'package:tailormaster/features/studio/step5_pattern_canvas/pattern_painter.dart';

import 'design_qa_harness.dart';

void main() {
  const c1Collars = [
    CollarStyle.none,
    CollarStyle.mandarinStand,
    CollarStyle.nehruSplit,
    CollarStyle.bandhgalaClosed,
  ];

  test('C1 collars: renders 4-row TailorTrix Collar QA sheet', () async {
    final file = await DesignQaHarness.renderCollarBatchSheet(
      tag: 'c1',
      collars: c1Collars,
    );
    expect(file.existsSync(), isTrue);
    expect(file.lengthSync(), greaterThan(12000));
  });

  test('C1 collars: renders PatternCanvas math sheet verifying narrow strip label', () async {
    final doc = const DraftingEngine().draftBlouse(
      BlouseDraftRequest(
        id: 'qa_c1_canvas',
        title: 'Mandarin Collar Size 36',
        measurements: standardBlouseMeasurementsForSize(36),
        family: BlouseFamily.threeDart,
        opening: BlouseOpening.frontOpen,
        hasPatti: true,
        sleeveStyle: BasicSleeveStyle.basic,
        frontNeckStyle: BasicNeckStyle.close,
        backNeckStyle: BasicNeckStyle.close,
        collarStyle: CollarStyle.mandarinStand,
      ),
    );
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    const sz = Size(480, 680);
    PatternPainter(document: doc, unit: DisplayUnit.inches).paint(c, sz);
    final pic = rec.endRecording();
    final img = await pic.toImage(sz.width.toInt(), sz.height.toInt());
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    final out = File('${DesignQaHarness.outDir}\\c1_pattern_canvas.png');
    out.parent.createSync(recursive: true);
    await out.writeAsBytes(bytes!.buffer.asUint8List(), flush: true);
    expect(out.existsSync(), isTrue);
  });

  test('C1 collars: math audit across sizes 28–46 (40 runs)', () {
    const engine = DraftingEngine();
    var totalRuns = 0;
    for (final collar in c1Collars) {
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
        if (collar != CollarStyle.none) {
          final collarPiece = doc.pieces.firstWhere(
            (p) => p.id.startsWith('collar_'),
          );
          expect(collarPiece.cutContour.isClosed, isTrue);
          expect(collarPiece.stitchContour, isNotNull);
          expect(collarPiece.foldEdges, isNotEmpty);
        }
        totalRuns++;
      }
    }
    expect(totalRuns, 40);
  });

  test('C1 collars: CollarVisualPainter renders cleanly at card size', () {
    for (final collar in c1Collars) {
      expect(
        () => CollarVisualPainter(style: collar).paint(
          Canvas(ui.PictureRecorder()),
          const Size(120, 100),
        ),
        returnsNormally,
      );
    }
  });
}
