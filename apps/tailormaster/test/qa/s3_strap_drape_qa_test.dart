import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:tailormaster/features/studio/catalog_visuals/sleeve_visual_painter.dart';

import 'design_qa_harness.dart';

void main() {
  test('Batch S3 (Spaghetti Strap, One-Shoulder Drape): 2D + Math QA & 28"-46" audit', () async {
    const sleeves = [
      (BasicSleeveStyle.spaghettiStrap, 's3_spaghetti_strap', Color(0xFF7D2E46)),
      (BasicSleeveStyle.oneShoulderDrape, 's3_one_shoulder_drape', Color(0xFF214E6E)),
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
    File('${DesignQaHarness.outDir}\\s3_cards_strip.png')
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

      debugPrint('=== BATCH S3 AUDIT: ${style.label} (28"-46") ===');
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

        if (style == BasicSleeveStyle.oneShoulderDrape) {
          final drape = doc.pieceById('one_shoulder_drape')!;
          expect(drape.stitchContour, isNotNull);
          expect(drape.cutContour.segments.whereType<CubicSegment>().isNotEmpty, isTrue);
          expect(drape.stitchContour!.segments.whereType<CubicSegment>().isNotEmpty, isTrue);
          final bb = drape.boundingBox();
          debugPrint('Sz $sz" | Drape W=${mmToInch(bb.width).toStringAsFixed(2)}" H=${mmToInch(bb.height).toStringAsFixed(2)}" curvedStitch=true');
        } else {
          final strap = doc.pieceById('spaghetti_strap')!;
          final bb = strap.boundingBox();
          expect(mmToInch(bb.width), closeTo(16.0, 0.05));
          debugPrint('Sz $sz" | Strap W=${mmToInch(bb.width).toStringAsFixed(2)}" H=${mmToInch(bb.height).toStringAsFixed(2)}"');
        }
      }
    }
  });
}
