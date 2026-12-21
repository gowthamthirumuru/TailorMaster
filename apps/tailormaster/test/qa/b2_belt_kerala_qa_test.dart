import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';

import 'design_qa_harness.dart';

void main() {
  test('Batch B2 (Madrasi Belt, Kerala Plain): 2D + Math QA & 28"-46" audit', () async {
    const families = [
      (BlouseFamily.madrasiBelt, 'b2_madrasi_belt', true, Color(0xFF8C2435)),
      (BlouseFamily.keralaPlain, 'b2_kerala_plain', false, Color(0xFFFAF5E8)),
    ];

    for (final (family, tag, hasPatti, tint) in families) {
      final f2d = await DesignQaHarness.render2DSheet(
        tag: tag,
        family: family,
        sleeve: BasicSleeveStyle.basic,
        frontNeck: BasicNeckStyle.round,
        backNeck: BasicNeckStyle.uDeep,
        opening: BlouseOpening.frontOpen,
        hasPatti: hasPatti,
        silkTint: tint,
      );
      final fMath = await DesignQaHarness.renderMathSheet(
        tag: tag,
        family: family,
        opening: BlouseOpening.backOpen,
        sleeve: BasicSleeveStyle.basic,
        frontNeck: BasicNeckStyle.round,
        backNeck: BasicNeckStyle.uDeep,
        hasPatti: hasPatti,
        sizes: const [32, 36, 42],
      );
      expect(f2d.existsSync(), isTrue);
      expect(fMath.existsSync(), isTrue);

      debugPrint('=== BATCH B2 AUDIT: ${family.label} (28"-46") ===');
      for (final sz in [28, 30, 32, 34, 36, 38, 40, 42, 44, 46]) {
        final doc = const DraftingEngine().draftBlouse(
          BlouseDraftRequest(
            id: 'audit_${tag}_$sz',
            title: '${family.label} Size $sz',
            measurements: standardBlouseMeasurementsForSize(sz),
            family: family,
            opening: BlouseOpening.backOpen,
            hasPatti: hasPatti,
            sleeveStyle: BasicSleeveStyle.basic,
            frontNeckStyle: BasicNeckStyle.round,
            backNeckStyle: BasicNeckStyle.uDeep,
          ),
        );
        final backSide = mmToInch(doc.computedMetricsMm['backStitchSide'] ?? 0);
        final frontSide = mmToInch(doc.computedMetricsMm['frontStitchSide'] ?? 0);
        final pattiSide = mmToInch(doc.computedMetricsMm['pattiNetSideH'] ?? 0);
        final sideDelta = (frontSide + pattiSide) - backSide;

        final pCurve = mmToInch(doc.computedMetricsMm['pattiTopCurveLen'] ?? 0);
        final fCurve = mmToInch(doc.computedMetricsMm['frontLowerCurveLen'] ?? 0);

        debugPrint(
          'Sz $sz" | Back ${backSide.toStringAsFixed(2)}" vs Front+Patti ${(frontSide + pattiSide).toStringAsFixed(2)}" (Δ ${sideDelta.toStringAsFixed(2)}") '
          '${hasPatti ? '| PattiTop ${pCurve.toStringAsFixed(2)}" FrontBot ${fCurve.toStringAsFixed(2)}" (Δ ${(pCurve - fCurve).toStringAsFixed(2)}")' : '| No-Patti'}',
        );
        expect(doc.diagnostics.where((d) => d.severity == DiagnosticSeverity.error), isEmpty);
        expect(sideDelta.abs(), lessThan(0.20), reason: 'Side seam parity on $family Sz $sz"');
        if (hasPatti) {
          expect((pCurve - fCurve).abs(), lessThan(0.03));
          expect(doc.pieceById('cross_patti'), isNotNull);
        } else {
          expect(doc.pieceById('cross_patti'), isNull);
          // Verify Kerala Plain carries exact zari kasavu border datum lines on Back, Front & Sleeve
          expect(doc.pieceById('back')!.internalLines.any((l) => l.id?.startsWith('zari_border_datum') ?? false), isTrue);
          expect(doc.pieceById('front')!.internalLines.any((l) => l.id?.startsWith('zari_border_datum') ?? false), isTrue);
          expect(doc.pieceById('sleeve')!.internalLines.any((l) => l.id?.startsWith('zari_border_datum') ?? false), isTrue);
        }
      }
    }
  });
}
