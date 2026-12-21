import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:tailormaster/features/studio/catalog_visuals/sleeve_visual_painter.dart';

import 'design_qa_harness.dart';

void main() {
  test('Batch S2 (Full, Box-Pleat Cap, Sleeveless): 2D + Math QA & 28"-46" audit', () async {
    const sleeves = [
      (BasicSleeveStyle.full, 's2_full', Color(0xFF214E6E)),
      (BasicSleeveStyle.boxPleatCap, 's2_box_pleat_cap', Color(0xFF7D2E46)),
      (BasicSleeveStyle.sleeveless, 's2_sleeveless', Color(0xFF315E4B)),
    ];

    const cardW = 200.0;
    const cardH = 175.0;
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
    File('${DesignQaHarness.outDir}\\s2_cards_strip.png')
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

      debugPrint('=== BATCH S2 AUDIT: ${style.label} (28"-46") ===');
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

        if (style == BasicSleeveStyle.sleeveless) {
          final bias = doc.pieceById('armhole_bias_facing')!;
          final bb = bias.boundingBox();
          final armIn = mmToInch(doc.computedMetricsMm['totalArmholeArc'] ?? 0);
          expect(mmToInch(bb.width), greaterThanOrEqualTo(armIn + 1.5));
          debugPrint('Sz $sz" | Arm=${armIn.toStringAsFixed(2)}" BiasW=${mmToInch(bb.width).toStringAsFixed(2)}"');
        } else if (style == BasicSleeveStyle.boxPleatCap) {
          final slv = doc.pieceById('sleeve')!;
          expect(slv.internalLines.where((l) => l.id?.startsWith('pleat_line_') ?? false).length, 2);
          final bb = slv.boundingBox();
          for (final l in slv.internalLines.where((l) => l.id?.startsWith('pleat_line_') ?? false)) {
            expect(l.segments.first.start.x, greaterThan(bb.minX));
            expect(l.segments.first.start.x, lessThan(bb.maxX));
            expect(l.segments.first.end.y, lessThan(bb.maxY));
          }
          debugPrint('Sz $sz" | BoxPleatCap pleatLines=2 H=${mmToInch(bb.height).toStringAsFixed(2)}"');
        } else {
          final armIn = mmToInch(doc.computedMetricsMm['totalArmholeArc'] ?? 0);
          final capIn = mmToInch(doc.computedMetricsMm['sleeveCapArc'] ?? 0);
          final easeIn = capIn - armIn;
          expect(easeIn, greaterThanOrEqualTo(0.40));
          expect(easeIn, lessThanOrEqualTo(0.85));
          debugPrint('Sz $sz" | Full Arm=${armIn.toStringAsFixed(2)}" Cap=${capIn.toStringAsFixed(2)}" Ease=${easeIn.toStringAsFixed(2)}"');
        }
      }
    }
  });
}
