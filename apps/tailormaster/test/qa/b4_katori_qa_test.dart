import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';

import 'design_qa_harness.dart';

void main() {
  test('Batch B4 (Katori, Double Katori, Double-Yoke Katori): 2D + Math QA & 28"-46" audit', () async {
    const families = [
      (BlouseFamily.katori, 'b4_katori', Color(0xFF7D2E46)),
      (BlouseFamily.doubleKatori, 'b4_double_katori', Color(0xFF214E6E)),
      (BlouseFamily.doubleYokeKatori, 'b4_double_yoke_katori', Color(0xFF1F5A4A)),
    ];

    for (final (family, tag, tint) in families) {
      final f2d = await DesignQaHarness.render2DSheet(
        tag: tag,
        family: family,
        sleeve: BasicSleeveStyle.basic,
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

      debugPrint('=== BATCH B4 AUDIT: ${family.label} (28"-46") ===');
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
        expect(doc.diagnostics.where((d) => d.severity == DiagnosticSeverity.error), isEmpty);

        if (family == BlouseFamily.katori) {
          final cup = doc.pieceById('katori_cup')!;
          expect(cup.grainType, GrainType.crossBias45);
          debugPrint('Sz $sz" | katori_cup grain=${cup.grainType.name} darts=${cup.darts.length}');
        } else {
          final upper = doc.pieceById('double_katori_upper')!;
          final lower = doc.pieceById('double_katori_lower')!;
          final uArc = mmToInch(doc.computedMetricsMm['katoriUpperEquatorArcMm'] ?? 0);
          final lArc = mmToInch(doc.computedMetricsMm['katoriLowerEquatorArcMm'] ?? 0);
          final delta = (uArc - lArc).abs();
          expect(upper.stitchContour!.segments.whereType<CubicSegment>().length, greaterThanOrEqualTo(2));
          expect(lower.stitchContour!.segments.whereType<CubicSegment>().isNotEmpty, isTrue);
          expect(delta, lessThan(0.005), reason: 'Exact equator curve parity on $family Sz $sz"');
          if (family == BlouseFamily.doubleYokeKatori) {
            final yoke = doc.pieceById('upper_shoulder_yoke')!;
            expect(yoke.stitchContour!.segments.whereType<CubicSegment>().length, greaterThanOrEqualTo(2));
          }
          debugPrint('Sz $sz" | upperEq=${uArc.toStringAsFixed(2)}" lowerEq=${lArc.toStringAsFixed(2)}" (Δ ${delta.toStringAsFixed(4)}")');
        }
      }
    }
  });
}
