import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';

import 'design_qa_harness.dart';

void main() {
  test('Batch B1 (4-Dart, Cross-Cut 3-Dart, Straight-Cut 4-Dart): 2D + Math QA & 28"-46" audit', () async {
    const families = [
      (BlouseFamily.fourDart, 'b1_four_dart', Color(0xFF8C2435)),
      (BlouseFamily.crossCutThreeDart, 'b1_cross_cut', Color(0xFF1E4E79)),
      (BlouseFamily.straightCutFourDart, 'b1_straight_cut', Color(0xFF1B5E4B)),
    ];

    for (final (family, tag, tint) in families) {
      final f2d = await DesignQaHarness.render2DSheet(
        tag: tag,
        family: family,
        sleeve: BasicSleeveStyle.short,
        frontNeck: BasicNeckStyle.round,
        backNeck: BasicNeckStyle.uDeep,
        opening: BlouseOpening.frontOpen,
        hasPatti: true,
        silkTint: tint,
      );
      final fMath = await DesignQaHarness.renderMathSheet(
        tag: tag,
        family: family,
        opening: BlouseOpening.backOpen,
        sleeve: BasicSleeveStyle.basic,
        frontNeck: BasicNeckStyle.round,
        backNeck: BasicNeckStyle.uDeep,
        hasPatti: true,
        sizes: const [32, 36, 42],
      );
      expect(f2d.existsSync(), isTrue);
      expect(fMath.existsSync(), isTrue);

      debugPrint('=== BATCH B1 AUDIT: ${family.label} (28"-46") ===');
      for (final sz in [28, 30, 32, 34, 36, 38, 40, 42, 44, 46]) {
        final doc = const DraftingEngine().draftBlouse(
          BlouseDraftRequest(
            id: 'audit_${tag}_$sz',
            title: '${family.label} Size $sz',
            measurements: standardBlouseMeasurementsForSize(sz),
            family: family,
            opening: BlouseOpening.backOpen,
            hasPatti: true,
            sleeveStyle: BasicSleeveStyle.basic,
            frontNeckStyle: BasicNeckStyle.round,
            backNeckStyle: BasicNeckStyle.uDeep,
          ),
        );
        final backSide = mmToInch(doc.computedMetricsMm['backStitchSide'] ?? 0);
        final frontSide = mmToInch(doc.computedMetricsMm['frontStitchSide'] ?? 0);
        final pattiSide = mmToInch(doc.computedMetricsMm['pattiNetSideH'] ?? 0);
        final dartIntake = mmToInch(doc.computedMetricsMm['extraSideDartIntake'] ?? 0);
        final netFrontSide = frontSide - dartIntake + pattiSide;
        final sideDelta = netFrontSide - backSide;

        final pCurve = mmToInch(doc.computedMetricsMm['pattiTopCurveLen'] ?? 0);
        final fCurve = mmToInch(doc.computedMetricsMm['frontLowerCurveLen'] ?? 0);

        final front = doc.pieceById('front')!;
        final expectedDarts = family == BlouseFamily.crossCutThreeDart ? 3 : 4;
        final expectedGrain = family == BlouseFamily.crossCutThreeDart
            ? GrainType.crossBias45
            : GrainType.straight;

        debugPrint(
          'Sz $sz" | Back ${backSide.toStringAsFixed(2)}" vs SewnFront+Patti ${netFrontSide.toStringAsFixed(2)}" (Δ ${sideDelta.toStringAsFixed(2)}") '
          '| PattiTop ${pCurve.toStringAsFixed(2)}" FrontBot ${fCurve.toStringAsFixed(2)}" (Δ ${(pCurve - fCurve).toStringAsFixed(2)}") '
          '| darts=${front.darts.length} grain=${front.grainType.name}',
        );
        expect(doc.diagnostics.where((d) => d.severity == DiagnosticSeverity.error), isEmpty);
        expect(front.darts.length, expectedDarts);
        expect(front.grainType, expectedGrain);
        expect((pCurve - fCurve).abs(), lessThan(0.03));
        expect(sideDelta.abs(), lessThan(0.18), reason: 'Sewn side parity on $family Sz $sz"');
      }
    }
  });
}
