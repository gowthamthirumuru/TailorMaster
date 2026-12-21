import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';

import 'design_qa_harness.dart';

void main() {
  test('Batch B9 (Off-Shoulder Bardot, One-Shoulder Asymmetric, Tube Strapless): 2D + Math QA & 28"-46" audit', () async {
    const families = [
      (BlouseFamily.offShoulderBardot, 'b9_bardot', Color(0xFF214E6E)),
      (BlouseFamily.oneShoulderAsymmetric, 'b9_one_shoulder', Color(0xFF7D2E46)),
      (BlouseFamily.tubeStrapless, 'b9_tube_strapless', Color(0xFF5D2D56)),
    ];

    for (final (family, tag, tint) in families) {
      final f2d = await DesignQaHarness.render2DSheet(
        tag: tag,
        family: family,
        sleeve: family == BlouseFamily.tubeStrapless
            ? BasicSleeveStyle.sleeveless
            : BasicSleeveStyle.basic,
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
        sleeve: family == BlouseFamily.tubeStrapless
            ? BasicSleeveStyle.sleeveless
            : BasicSleeveStyle.basic,
        frontNeck: BasicNeckStyle.round,
        backNeck: BasicNeckStyle.uDeep,
        hasPatti: false,
        sizes: const [32, 36, 42],
      );
      expect(f2d.existsSync(), isTrue);
      expect(fMath.existsSync(), isTrue);

      debugPrint('=== BATCH B9 AUDIT: ${family.label} (28"-46") ===');
      for (final sz in [28, 30, 32, 34, 36, 38, 40, 42, 44, 46]) {
        final doc = const DraftingEngine().draftBlouse(
          BlouseDraftRequest(
            id: 'audit_${tag}_$sz',
            title: '${family.label} Size $sz',
            measurements: standardBlouseMeasurementsForSize(sz),
            family: family,
            opening: BlouseOpening.backOpen,
            hasPatti: false,
            sleeveStyle: family == BlouseFamily.tubeStrapless
                ? BasicSleeveStyle.sleeveless
                : BasicSleeveStyle.basic,
            frontNeckStyle: BasicNeckStyle.round,
            backNeckStyle: BasicNeckStyle.uDeep,
          ),
        );
        expect(doc.diagnostics.where((d) => d.severity == DiagnosticSeverity.error), isEmpty);

        if (family == BlouseFamily.oneShoulderAsymmetric) {
          final front = doc.pieceById('front')!;
          final back = doc.pieceById('back')!;
          expect(front.cutContour.id, isNot(equals(back.cutContour.id)));
          expect(front.stitchContour!.id, isNot(equals(back.stitchContour!.id)));
          expect(front.stitchContour!.segments.whereType<CubicSegment>().isNotEmpty, isTrue);
          debugPrint('Sz $sz" | oneShoulder uniqueIds=true curvedStitch=true');
        } else if (family == BlouseFamily.offShoulderBardot) {
          expect(doc.pieceById('bardot_bicep_band'), isNotNull);
          debugPrint('Sz $sz" | bardot pieces=${doc.pieces.length}');
        } else {
          final front = doc.pieceById('front')!;
          expect(front.internalLines.length, greaterThanOrEqualTo(3)); // 2 boning + 1 grip
          debugPrint('Sz $sz" | tube lines=${front.internalLines.length}');
        }
      }
    }
  });
}
