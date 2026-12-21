import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';

import 'design_qa_harness.dart';

void main() {
  test('Batch B3 (Princess, Shoulder Princess, Lotus Panel Princess): 2D + Math QA & 28"-46" audit', () async {
    const families = [
      (BlouseFamily.princess, 'b3_princess', true, Color(0xFF7D2E46)),
      (BlouseFamily.shoulderPrincess, 'b3_shoulder_princess', false, Color(0xFF214E6E)),
      (BlouseFamily.lotusPanelPrincess, 'b3_lotus_princess', false, Color(0xFF5D2D56)),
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

      debugPrint('=== BATCH B3 AUDIT: ${family.label} (28"-46") ===');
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

        if (family == BlouseFamily.shoulderPrincess) {
          final cf = doc.pieceById('shoulder_princess_center')!;
          final side = doc.pieceById('shoulder_princess_side')!;
          // Verify true curved stitch contours (NOT straight LineSegment shortcuts!)
          expect(cf.stitchContour!.segments.whereType<CubicSegment>().isNotEmpty, isTrue);
          expect(side.stitchContour!.segments.whereType<CubicSegment>().length, greaterThanOrEqualTo(2));
          debugPrint('Sz $sz" | shoulder_princess seam=${mmToInch(doc.computedMetricsMm['princessSeamArcMm'] ?? 0).toStringAsFixed(2)}" | cfCurves=${cf.stitchContour!.segments.whereType<CubicSegment>().length} sideCurves=${side.stitchContour!.segments.whereType<CubicSegment>().length}');
        } else {
          final center = doc.pieceById('princess_center')!;
          final side = doc.pieceById('princess_side')!;
          expect(center.stitchContour!.segments.whereType<CubicSegment>().isNotEmpty, isTrue);
          expect(side.stitchContour!.segments.whereType<CubicSegment>().isNotEmpty, isTrue);
          if (family == BlouseFamily.lotusPanelPrincess) {
            expect(center.internalLines.any((l) => l.id == 'lotus_piping_guide' && l.segments.first is CubicSegment), isTrue);
            expect(side.internalLines.any((l) => l.id == 'lotus_piping_guide'), isFalse);
          }
          final cArc = mmToInch(doc.computedMetricsMm['princessCenterSeamArc'] ?? doc.computedMetricsMm['centerPrincessArc'] ?? 0);
          final sArc = mmToInch(doc.computedMetricsMm['princessSideSeamArc'] ?? doc.computedMetricsMm['sidePrincessArc'] ?? 0);
          debugPrint('Sz $sz" | centerSeam=${cArc.toStringAsFixed(2)}" sideSeam=${sArc.toStringAsFixed(2)}" (Δ ${(cArc - sArc).toStringAsFixed(3)}")');
        }
      }
    }
  });
}
