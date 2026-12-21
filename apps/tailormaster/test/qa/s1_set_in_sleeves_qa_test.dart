import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:tailormaster/features/studio/catalog_visuals/sleeve_visual_painter.dart';

import 'design_qa_harness.dart';

void main() {
  test('Batch S1 (Cap, Short, Basic, Elbow, 3/4th Sleeves): 2D + Math QA & 28"-46" audit', () async {
    const sleeves = [
      (BasicSleeveStyle.cap, 's1_cap', Color(0xFF83B86C)),
      (BasicSleeveStyle.short, 's1_short', Color(0xFF214E6E)),
      (BasicSleeveStyle.basic, 's1_basic', Color(0xFF83B86C)),
      (BasicSleeveStyle.elbow, 's1_elbow', Color(0xFF7D2E46)),
      (BasicSleeveStyle.threeQuarter, 's1_three_quarter', Color(0xFF315E4B)),
    ];

    // Also render a single side-by-side comparison strip of all 5 S1 picker cards!
    const cardW = 180.0;
    const cardH = 160.0;
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    c.drawRect(
      const Rect.fromLTWH(0, 0, cardW * 5, cardH),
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
    final stripImg = await rec.endRecording().toImage((cardW * 5).toInt(), cardH.toInt());
    final stripBytes = await stripImg.toByteData(format: ui.ImageByteFormat.png);
    File('${DesignQaHarness.outDir}\\s1_cards_strip.png')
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

      debugPrint('=== BATCH S1 AUDIT: ${style.label} (28"-46") ===');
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
        final errors = doc.diagnostics.where((d) => d.severity == DiagnosticSeverity.error);
        expect(errors, isEmpty, reason: '$tag Sz $sz errors: $errors');

        final armIn = mmToInch(doc.computedMetricsMm['totalArmholeArc'] ?? 0);
        final capIn = mmToInch(doc.computedMetricsMm['sleeveCapArc'] ?? 0);
        final easeIn = capIn - armIn;
        final slv = doc.pieceById('sleeve')!;
        final bb = slv.boundingBox();
        debugPrint(
          'Sz $sz" | Arm=${armIn.toStringAsFixed(2)}" Cap=${capIn.toStringAsFixed(2)}" '
          'Ease=${easeIn.toStringAsFixed(2)}" | W=${mmToInch(bb.maxX - bb.minX).toStringAsFixed(2)}" '
          'H=${mmToInch(bb.maxY - bb.minY).toStringAsFixed(2)}"',
        );
        expect(easeIn, greaterThanOrEqualTo(0.15), reason: '$tag Sz $sz sleeve ease too tight: $easeIn');
        expect(easeIn, lessThanOrEqualTo(1.60), reason: '$tag Sz $sz sleeve ease too loose: $easeIn');
      }
    }
  });
}
