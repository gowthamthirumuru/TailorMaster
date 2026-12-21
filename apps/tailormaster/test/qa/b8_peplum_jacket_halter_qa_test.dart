import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';

import 'design_qa_harness.dart';

void main() {
  test('Batch B8 (Peplum, Longline Jacket, Halter Choli): 2D + Math QA & 28"-46" audit', () async {
    const families = [
      (BlouseFamily.peplum, 'b8_peplum', Color(0xFF214E6E)),
      (BlouseFamily.longlineJacket, 'b8_longline_jacket', Color(0xFF285943)),
      (BlouseFamily.halterCholi, 'b8_halter_choli', Color(0xFF7D2E46)),
    ];

    for (final (family, tag, tint) in families) {
      final f2d = await DesignQaHarness.render2DSheet(
        tag: tag,
        family: family,
        sleeve: family == BlouseFamily.halterCholi
            ? BasicSleeveStyle.sleeveless
            : BasicSleeveStyle.basic,
        frontNeck: BasicNeckStyle.round,
        backNeck: BasicNeckStyle.uDeep,
        opening: BlouseOpening.frontOpen,
        hasPatti: false,
        silkTint: tint,
      );
      final fMath = await DesignQaHarness.renderMathSheet(
        tag: tag,
        family: family,
        opening: BlouseOpening.frontOpen,
        sleeve: family == BlouseFamily.halterCholi
            ? BasicSleeveStyle.sleeveless
            : BasicSleeveStyle.basic,
        frontNeck: BasicNeckStyle.round,
        backNeck: BasicNeckStyle.uDeep,
        hasPatti: false,
        sizes: const [32, 36, 42],
      );
      expect(f2d.existsSync(), isTrue);
      expect(fMath.existsSync(), isTrue);

      debugPrint('=== BATCH B8 AUDIT: ${family.label} (28"-46") ===');
      for (final sz in [28, 30, 32, 34, 36, 38, 40, 42, 44, 46]) {
        final m = standardBlouseMeasurementsForSize(sz);
        final doc = const DraftingEngine().draftBlouse(
          BlouseDraftRequest(
            id: 'audit_${tag}_$sz',
            title: '${family.label} Size $sz',
            measurements: m,
            family: family,
            opening: BlouseOpening.frontOpen,
            hasPatti: false,
            sleeveStyle: family == BlouseFamily.halterCholi
                ? BasicSleeveStyle.sleeveless
                : BasicSleeveStyle.basic,
            frontNeckStyle: BasicNeckStyle.round,
            backNeckStyle: BasicNeckStyle.uDeep,
          ),
        );
        expect(doc.diagnostics.where((d) => d.severity == DiagnosticSeverity.error), isEmpty);

        if (family == BlouseFamily.peplum) {
          final skirt = doc.pieceById('peplum_skirt')!;
          expect(skirt.isCutOnFold, isFalse);
          expect(skirt.isMirroredPair, isTrue);
          expect(skirt.cutQuantity, 2);
          debugPrint('Sz $sz" | peplum skirt mirrored=true qty=2 pieces=${doc.pieces.length}');
        } else if (family == BlouseFamily.longlineJacket) {
          expect(doc.pieceById('jacket_front_facing'), isNotNull);
          debugPrint('Sz $sz" | longline ext=${mmToInch(doc.computedMetricsMm['jacketExtensionMm'] ?? 0).toStringAsFixed(2)}" pieces=${doc.pieces.length}');
        } else {
          final hf = doc.pieceById('halter_front')!;
          expect(hf.stitchContour!.segments.whereType<CubicSegment>().isNotEmpty, isTrue);
          debugPrint('Sz $sz" | halter curvedStitch=true pieces=${doc.pieces.length}');
        }
      }
    }
  });
}
