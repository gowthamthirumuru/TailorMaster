import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:tailormaster/features/studio/catalog_visuals/sleeve_visual_painter.dart';

import 'design_qa_harness.dart';

void main() {
  test('Batch S6 (Balloon Bulb, Lantern, Pliegues Accordion): 2D + Math QA & 28"-46" audit', () async {
    const sleeves = [
      (BasicSleeveStyle.balloonBulb, 's6_balloon_bulb', Color(0xFF315E4B)),
      (BasicSleeveStyle.lantern, 's6_lantern', Color(0xFF214E6E)),
      (BasicSleeveStyle.plieguesAccordion, 's6_pliegues', Color(0xFF7D2E46)),
    ];

    const cardW = 200.0;
    const cardH = 180.0;
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    c.drawRect(
      const Rect.fromLTWH(0, 0, cardW * 3, cardH),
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
    final stripImg = await rec.endRecording().toImage((cardW * 3).toInt(), cardH.toInt());
    final stripBytes = await stripImg.toByteData(format: ui.ImageByteFormat.png);
    File('${DesignQaHarness.outDir}\\s6_cards_strip.png')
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

      debugPrint('=== BATCH S6 AUDIT: ${style.label} (28"-46") ===');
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

        final fitEaseIn = mmToInch(doc.computedMetricsMm['sleeveCapFitEase'] ?? 0);
        final gatherIn = mmToInch(doc.computedMetricsMm['sleeveGatherAllowance'] ?? 0);
        expect(doc.pieceById('sleeve_cuff'), isNotNull);

        if (style == BasicSleeveStyle.plieguesAccordion) {
          final slv = doc.pieceById('sleeve')!;
          final pleatLines = slv.internalLines.where((l) => l.id?.startsWith('pleat_line_') ?? false).toList();
          expect(pleatLines.length, 5);
          expect(slv.internalLines.any((l) => l.id == 'mid_gather_band_line'), isTrue);
          final midLineY = slv.internalLines.firstWhere((l) => l.id == 'mid_gather_band_line').segments.first.start.y;
          for (final pl in pleatLines) {
            expect(pl.segments.first.end.y, lessThanOrEqualTo(midLineY));
          }
          debugPrint('Sz $sz" | Pliegues pleats=5<=midBand FitEase=${fitEaseIn.toStringAsFixed(2)}" Gather=${gatherIn.toStringAsFixed(2)}"');
        } else if (style == BasicSleeveStyle.lantern) {
          final slv = doc.pieceById('sleeve')!;
          expect(slv.internalLines.any((l) => l.id == 'mid_gather_band_line'), isTrue);
          debugPrint('Sz $sz" | Lantern midBand=true FitEase=${fitEaseIn.toStringAsFixed(2)}" Gather=${gatherIn.toStringAsFixed(2)}"');
        } else {
          debugPrint('Sz $sz" | Balloon FitEase=${fitEaseIn.toStringAsFixed(2)}" Gather=${gatherIn.toStringAsFixed(2)}"');
        }
      }
    }
  });
}
