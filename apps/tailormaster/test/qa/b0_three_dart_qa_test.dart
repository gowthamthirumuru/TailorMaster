import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';

import 'design_qa_harness.dart';

void main() {
  test('Batch B0 (3-Dart Basic): generate 2D and Math QA sheets + 28"-46" audit', () async {
    final f2d = await DesignQaHarness.render2DSheet(
      tag: 'b0_three_dart',
      family: BlouseFamily.threeDart,
      sleeve: BasicSleeveStyle.basic,
      frontNeck: BasicNeckStyle.round,
      backNeck: BasicNeckStyle.uDeep,
      opening: BlouseOpening.frontOpen,
      hasPatti: true,
      silkTint: const Color(0xFF83B86C),
    );
    final fMath = await DesignQaHarness.renderMathSheet(
      tag: 'b0_three_dart',
      family: BlouseFamily.threeDart,
      opening: BlouseOpening.backOpen,
      sleeve: BasicSleeveStyle.basic,
      frontNeck: BasicNeckStyle.round,
      backNeck: BasicNeckStyle.uDeep,
      hasPatti: true,
      sizes: const [32, 36, 42],
    );

    expect(f2d.existsSync(), isTrue);
    expect(fMath.existsSync(), isTrue);

    // Exhaustive 28" -> 46" mathematical audit printed for exact review
    debugPrint('=== BATCH B0: 3-DART BASIC MATH AUDIT (28"-46") ===');
    for (final sz in [28, 30, 32, 34, 36, 38, 40, 42, 44, 46]) {
      final doc = const DraftingEngine().draftBlouse(
        BlouseDraftRequest(
          id: 'audit_b0_$sz',
          title: '3-Dart Size $sz',
          measurements: standardBlouseMeasurementsForSize(sz),
          family: BlouseFamily.threeDart,
          opening: BlouseOpening.backOpen,
          hasPatti: true,
          sleeveStyle: BasicSleeveStyle.basic,
          frontNeckStyle: BasicNeckStyle.round,
          backNeckStyle: BasicNeckStyle.uDeep,
        ),
      );
      final sh = mmToInch(doc.computedMetricsMm['effectiveHalfShoulder'] ?? 0);
      final red = mmToInch(doc.computedMetricsMm['shoulderReduction'] ?? 0);
      final ah = mmToInch(doc.computedMetricsMm['totalArmholeArc'] ?? 0);
      final cap = mmToInch(doc.computedMetricsMm['sleeveCapArc'] ?? 0);
      final ease = mmToInch(doc.computedMetricsMm['sleeveCapEase'] ?? 0);
      final pCurve = mmToInch(doc.computedMetricsMm['pattiTopCurveLen'] ?? 0);
      final fCurve = mmToInch(doc.computedMetricsMm['frontLowerCurveLen'] ?? 0);
      debugPrint(
        'Sz $sz" | HalfSh ${sh.toStringAsFixed(2)}" (-${red.toStringAsFixed(2)}") '
        '| Arm ${ah.toStringAsFixed(2)}" Cap ${cap.toStringAsFixed(2)}" (ease ${ease.toStringAsFixed(2)}") '
        '| PattiTop ${pCurve.toStringAsFixed(2)}" FrontBot ${fCurve.toStringAsFixed(2)}" (Δ ${(pCurve - fCurve).toStringAsFixed(2)}") '
        '| diags=${doc.diagnostics.length}',
      );
      for (final d in doc.diagnostics) {
        debugPrint('   -> [${d.severity.name}] ${d.code}: ${d.message}');
      }
      expect(doc.diagnostics.where((d) => d.severity == DiagnosticSeverity.error), isEmpty);
      expect((pCurve - fCurve).abs(), lessThan(0.03), reason: 'Cross Patti vs Front stitch parity on Sz $sz"');
      expect(ease, inInclusiveRange(0.45, 0.85), reason: 'Basic sleeve cap ease on Sz $sz"');
    }
  });
}
