import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';

import 'design_qa_harness.dart';

void main() {
  test('Batch B6 (Tri-Panel Bustier, Corset Bustier, Sculpted Sweetheart Bustier): 2D + Math QA & 28"-46" audit', () async {
    const families = [
      (BlouseFamily.triPanelBustier, 'b6_tri_panel_bustier', Color(0xFF1F4E79)),
      (BlouseFamily.corsetBustier, 'b6_corset_bustier', Color(0xFF7D2E46)),
      (BlouseFamily.sculptedSweetheartBustier, 'b6_sweetheart_bustier', Color(0xFF5D2D56)),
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

      debugPrint('=== BATCH B6 AUDIT: ${family.label} (28"-46") ===');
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

        if (family == BlouseFamily.corsetBustier) {
          final cf = doc.pieceById('corset_cf')!;
          final mid = doc.pieceById('corset_mid')!;
          final side = doc.pieceById('corset_side')!;
          final back = doc.pieceById('back')!;
          expect(cf.stitchContour!.segments.whereType<CubicSegment>().isNotEmpty, isTrue);
          expect(mid.stitchContour!.segments.whereType<CubicSegment>().isNotEmpty, isTrue);
          expect(side.stitchContour!.segments.whereType<CubicSegment>().isNotEmpty, isTrue);
          expect(back.drillHoles.length, 6);
          debugPrint('Sz $sz" | corset panels=5 grommets=${back.drillHoles.length} curvedStitch=true');
        } else {
          final center = doc.pieceById('princess_center')!;
          expect(center.internalLines.any((l) => l.id?.startsWith('boning_rail_') ?? false), isTrue);
          debugPrint('Sz $sz" | boningRails=${center.internalLines.where((l) => l.id?.startsWith('boning_rail_') ?? false).length}');
        }
      }
    }
  });
}
