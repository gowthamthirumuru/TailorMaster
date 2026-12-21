import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';

import 'design_qa_harness.dart';

void main() {
  test('Batch B5 (Sabyasachi, Asymmetric Pleated Sabyasachi, Padded Bra-Cut): 2D + Math QA & 28"-46" audit', () async {
    const families = [
      (BlouseFamily.sabyasachi, 'b5_sabyasachi', true, Color(0xFF7D2E46)),
      (BlouseFamily.asymmetricPleatedSabyasachi, 'b5_asymmetric_sabya', true, Color(0xFF1F4E79)),
      (BlouseFamily.paddedBraCut, 'b5_padded_bra_cut', false, Color(0xFF285943)),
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

      debugPrint('=== BATCH B5 AUDIT: ${family.label} (28"-46") ===');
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
        expect(doc.diagnostics.where((d) => d.severity == DiagnosticSeverity.error), isEmpty);

        if (family == BlouseFamily.sabyasachi ||
            family == BlouseFamily.asymmetricPleatedSabyasachi) {
          expect(doc.pieceById('sabya_belt'), isNotNull);
          expect(doc.pieceById('sabya_center'), isNotNull);
          expect(doc.pieceById('sabya_side'), isNotNull);
          if (family == BlouseFamily.asymmetricPleatedSabyasachi) {
            final drape = doc.pieceById('asymmetric_pleat_drape')!;
            expect(drape.stitchContour!.segments.whereType<CubicSegment>().isNotEmpty, isTrue);
            expect(drape.grainType, GrainType.crossBias45);
          }
          debugPrint('Sz $sz" | beltH=${mmToInch(doc.computedMetricsMm['sabyaBeltHeight'] ?? 0).toStringAsFixed(2)}" pieces=${doc.pieces.length}');
        } else {
          final center = doc.pieceById('princess_center')!;
          final side = doc.pieceById('princess_side')!;
          expect(center, isNotNull);
          expect(side, isNotNull);
          debugPrint('Sz $sz" | paddedBraCut extraFrontLen=${mmToInch(doc.computedMetricsMm['extraFrontLength'] ?? 0).toStringAsFixed(2)}" pieces=${doc.pieces.length}');
        }
      }
    }
  });
}
