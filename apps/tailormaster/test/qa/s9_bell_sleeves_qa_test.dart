import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:tailormaster/features/studio/catalog_visuals/sleeve_visual_painter.dart';

import 'design_qa_harness.dart';

void main() {
  test('Batch S9 (Bell, Elbow Bell, Double-Tiered Bell, Umbrella Circular): 2D + Math QA & 28"-46" audit', () async {
    const sleeves = [
      (BasicSleeveStyle.bell, 's9_bell', Color(0xFF214E6E)),
      (BasicSleeveStyle.elbowBell, 's9_elbow_bell', Color(0xFF7D2E46)),
      (BasicSleeveStyle.doubleTieredBell, 's9_double_bell', Color(0xFF315E4B)),
      (BasicSleeveStyle.umbrellaCircular, 's9_umbrella', Color(0xFF5D2D56)),
    ];

    const cardW = 190.0;
    const cardH = 165.0;
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    c.drawRect(
      const Rect.fromLTWH(0, 0, cardW * 4, cardH),
      Paint()..color = const Color(0xFFF3F5F8),
    );
    for (var i = 0; i < sleeves.length; i++) {
      final origin = Offset(i * cardW + 8, 8);
      final inner = const Size(cardW - 16, cardH - 16);
      c.drawRRect(
        RRect.fromRectAndRadius(origin & inner, const Radius.circular(10)),
        Paint()..color = Colors.white,
      );
      c.save();
      c.translate(origin.dx, origin.dy);
      SleeveVisualPainter(style: sleeves[i].$1).paint(c, inner);
      c.restore();
    }
    final stripImg = await rec.endRecording().toImage((cardW * 4).toInt(), cardH.toInt());
    final stripBytes = await stripImg.toByteData(format: ui.ImageByteFormat.png);
    File('${DesignQaHarness.outDir}\\s9_cards_strip.png')
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(stripBytes!.buffer.asUint8List(), flush: true);

    for (final (style, tag, tint) in sleeves) {
      final f2d = await DesignQaHarness.renderSleeve2DSheet(
        tag: tag,
        sleeve: style,
        silkTint: tint,
      );
      final fMath = await DesignQaHarness.renderMathSheet(
        tag: tag,
        family: BlouseFamily.threeDart,
        sleeve: style,
        frontNeck: BasicNeckStyle.round,
        backNeck: BasicNeckStyle.uDeep,
        opening: BlouseOpening.frontOpen,
        hasPatti: true,
        sizes: const [32, 36, 42],
      );
      expect(f2d.existsSync(), isTrue);
      expect(fMath.existsSync(), isTrue);

      debugPrint('=== BATCH S9 AUDIT: ${style.label} (28"-46") ===');
      for (final sz in [28, 30, 32, 34, 36, 38, 40, 42, 44, 46]) {
        final doc = const DraftingEngine().draftBlouse(
          BlouseDraftRequest(
            id: 'audit_${tag}_$sz',
            title: '${style.label} Size $sz',
            measurements: standardBlouseMeasurementsForSize(sz),
            family: BlouseFamily.threeDart,
            opening: BlouseOpening.frontOpen,
            hasPatti: true,
            sleeveStyle: style,
            frontNeckStyle: BasicNeckStyle.round,
            backNeckStyle: BasicNeckStyle.uDeep,
          ),
        );
        expect(doc.diagnostics.where((d) => d.severity == DiagnosticSeverity.error), isEmpty);
        expect(doc.diagnostics.where((d) => d.code == 'SEAM_MISMATCH'), isEmpty);

        if (style == BasicSleeveStyle.umbrellaCircular) {
          final fl = doc.pieceById('umbrella_flounce')!;
          expect(fl.stitchContour, isNotNull);
          // Concave inner cutout radius MUST be strictly smaller than stitch radius (`innerR - sa`)
          final cutH = fl.boundingBox().height;
          final stitchH = fl.stitchContour!.boundingBox().height;
          expect(cutH, greaterThan(stitchH));
          debugPrint('Sz $sz" | UmbrellaFlounce cutH=${mmToInch(cutH).toStringAsFixed(2)}" stitchH=${mmToInch(stitchH).toStringAsFixed(2)}"');
        } else if (style == BasicSleeveStyle.doubleTieredBell) {
          expect(doc.pieceById('sleeve_ruffle_strip')?.cutQuantity, 4);
          debugPrint('Sz $sz" | DoubleBell ruffleQty=4');
        } else {
          final easeIn = mmToInch(doc.computedMetricsMm['sleeveCapEase'] ?? 0);
          debugPrint('Sz $sz" | ${style.name} Ease=${easeIn.toStringAsFixed(2)}"');
        }
      }
    }
  });
}
