import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:tailormaster/features/studio/catalog_visuals/sleeve_visual_painter.dart';

import 'design_qa_harness.dart';

void main() {
  test('Batch S4 (Puff, Elbow Puff, Mega Puff, Double Puff): 2D + Math QA & gather/ease separation', () async {
    const sleeves = [
      (BasicSleeveStyle.puff, 's4_puff', Color(0xFF7D2E46)),
      (BasicSleeveStyle.elbowPuff, 's4_elbow_puff', Color(0xFF214E6E)),
      (BasicSleeveStyle.megaPuff, 's4_mega_puff', Color(0xFF5D2D56)),
      (BasicSleeveStyle.doublePuff, 's4_double_puff', Color(0xFF315E4B)),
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
    File('${DesignQaHarness.outDir}\\s4_cards_strip.png')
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

      debugPrint('=== BATCH S4 AUDIT: ${style.label} (28"-46") ===');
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
        expect(
          doc.diagnostics.where((d) => d.code == 'SEAM_MISMATCH'),
          isEmpty,
          reason: '$tag Sz $sz should not emit false seam mismatch on gathered puff crown!',
        );

        final fitEaseIn = mmToInch(doc.computedMetricsMm['sleeveCapFitEase'] ?? 0);
        final gatherIn = mmToInch(doc.computedMetricsMm['sleeveGatherAllowance'] ?? 0);
        expect(fitEaseIn, closeTo(0.60, 0.05));
        expect(gatherIn, greaterThan(1.5));
        debugPrint('Sz $sz" | FitEase=${fitEaseIn.toStringAsFixed(2)}" Gather=${gatherIn.toStringAsFixed(2)}"');
      }
    }
  });
}
