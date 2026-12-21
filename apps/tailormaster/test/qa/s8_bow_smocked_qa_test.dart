import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:tailormaster/features/studio/catalog_visuals/sleeve_visual_painter.dart';

import 'design_qa_harness.dart';

void main() {
  test('Batch S8 (Bow Tie-Cuff, Smocked Elastic): 2D + Math QA & 28"-46" audit', () async {
    const sleeves = [
      (BasicSleeveStyle.bowTieCuff, 's8_bow_tie_cuff', Color(0xFF7D2E46)),
      (BasicSleeveStyle.smockedElastic, 's8_smocked_elastic', Color(0xFF214E6E)),
    ];

    const cardW = 220.0;
    const cardH = 180.0;
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    c.drawRect(
      const Rect.fromLTWH(0, 0, cardW * 2, cardH),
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
    final stripImg = await rec.endRecording().toImage((cardW * 2).toInt(), cardH.toInt());
    final stripBytes = await stripImg.toByteData(format: ui.ImageByteFormat.png);
    File('${DesignQaHarness.outDir}\\s8_cards_strip.png')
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

      debugPrint('=== BATCH S8 AUDIT: ${style.label} (28"-46") ===');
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

        if (style == BasicSleeveStyle.bowTieCuff) {
          final strip = doc.pieceById('sleeve_cuff')!;
          final stripW = mmToInch(strip.boundingBox().width);
          final slv = doc.pieceById('sleeve')!;
          final slit = slv.internalLines.firstWhere((l) => l.id == 'forearm_slit_guide');
          final slitLen = mmToInch(slit.segments.first.end.y - slit.segments.first.start.y);
          expect(stripW, greaterThanOrEqualTo(24.0));
          expect(slitLen, closeTo(2.75, 0.1));
          debugPrint('Sz $sz" | BowTieStrip=${stripW.toStringAsFixed(2)}" slit=${slitLen.toStringAsFixed(2)}"');
        } else {
          final slv = doc.pieceById('sleeve')!;
          final rows = slv.internalLines.where((l) => l.id?.startsWith('smocking_row_') ?? false).length;
          expect(rows, 3);
          debugPrint('Sz $sz" | SmockedElastic rows=$rows pleats=4');
        }
      }
    }
  });
}
