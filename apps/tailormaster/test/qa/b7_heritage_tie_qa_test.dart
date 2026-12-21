import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';

import 'design_qa_harness.dart';

void main() {
  test('Batch B7 (Split-Back Corset Choli, Angrakha Wrap, Tie-Back Choli): 2D + Math QA & 28"-46" audit', () async {
    const families = [
      (BlouseFamily.splitBackCorsetCholi, 'b7_split_back_corset', Color(0xFF5D2D56)),
      (BlouseFamily.angrakhaWrap, 'b7_angrakha_wrap', Color(0xFF7D2E46)),
      (BlouseFamily.tieBackCholi, 'b7_tie_back_choli', Color(0xFF1F5A4A)),
    ];

    for (final (family, tag, tint) in families) {
      final f2d = await DesignQaHarness.render2DSheet(
        tag: tag,
        family: family,
        sleeve: BasicSleeveStyle.basic,
        frontNeck: BasicNeckStyle.round,
        backNeck: BasicNeckStyle.uDeep,
        opening: BlouseOpening.backOpen,
        hasPatti: false,
        silkTint: tint,
      );
      final fMath = await DesignQaHarness.renderMathSheet(
        tag: tag,
        family: family,
        opening: BlouseOpening.backOpen,
        sleeve: BasicSleeveStyle.basic,
        frontNeck: BasicNeckStyle.round,
        backNeck: BasicNeckStyle.uDeep,
        hasPatti: false,
        sizes: const [32, 36, 42],
      );
      expect(f2d.existsSync(), isTrue);
      expect(fMath.existsSync(), isTrue);

      debugPrint('=== BATCH B7 AUDIT: ${family.label} (28"-46") ===');
      for (final sz in [28, 30, 32, 34, 36, 38, 40, 42, 44, 46]) {
        final doc = const DraftingEngine().draftBlouse(
          BlouseDraftRequest(
            id: 'audit_${tag}_$sz',
            title: '${family.label} Size $sz',
            measurements: standardBlouseMeasurementsForSize(sz),
            family: family,
            opening: BlouseOpening.backOpen,
            hasPatti: false,
            sleeveStyle: BasicSleeveStyle.basic,
            frontNeckStyle: BasicNeckStyle.round,
            backNeckStyle: BasicNeckStyle.uDeep,
          ),
        );
        expect(doc.diagnostics.where((d) => d.severity == DiagnosticSeverity.error), isEmpty);

        if (family == BlouseFamily.angrakhaWrap) {
          final front = doc.pieceById('angrakha_front')!;
          expect(front.stitchContour!.segments.whereType<CubicSegment>().length, greaterThanOrEqualTo(2));
          debugPrint('Sz $sz" | angrakha overlap=${mmToInch(doc.computedMetricsMm['angrakhaOverlapMm'] ?? 0).toStringAsFixed(2)}" curves=2');
        } else if (family == BlouseFamily.splitBackCorsetCholi) {
          final back = doc.pieceById('back')!;
          expect(doc.pieceById('corset_modesty_panel'), isNotNull);
          expect(back.drillHoles.length, 5);
          debugPrint('Sz $sz" | splitBack grommets=${back.drillHoles.length} pieces=${doc.pieces.length}');
        } else {
          final tie = doc.pieceById('choli_tie_strap')!;
          expect(tie.cutQuantity, 4);
          debugPrint('Sz $sz" | choli_tie_strap qty=${tie.cutQuantity} pieces=${doc.pieces.length}');
        }
      }
    }
  });
}
