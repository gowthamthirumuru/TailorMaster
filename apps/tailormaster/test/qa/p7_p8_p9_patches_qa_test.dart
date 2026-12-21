import 'dart:ui' show PictureRecorder;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:tailormaster/features/studio/catalog_visuals/patch_visual_painter.dart';

import 'design_qa_harness.dart';

void main() {
  const p7p8p9Patches = [
    PatchStyle.cutworkLaceInsert,
    PatchStyle.pleatedFanInsert,
    PatchStyle.ruffleEdgeTrim,
    PatchStyle.teardropCenterMedallion,
    PatchStyle.lotusAppliqueBack,
    PatchStyle.peacockCrestFrame,
    PatchStyle.tasselLatkanAnchorTab,
    PatchStyle.twinShoulderEpaulettes,
  ];

  test('P7-P9 patches: renders 8-row final TailorTrix Patch QA sheet', () async {
    final file = await DesignQaHarness.renderPatchBatchSheet(
      tag: 'p7_p8_p9',
      patches: p7p8p9Patches,
    );
    expect(file.existsSync(), isTrue);
    expect(file.lengthSync(), greaterThan(20000));
  });

  test('P7-P9 patches: math audit across sizes 28–46 (80 runs)', () {
    const engine = DraftingEngine();
    var totalRuns = 0;
    for (final patch in p7p8p9Patches) {
      for (var sz = 28; sz <= 46; sz += 2) {
        final doc = engine.draftBlouse(
          BlouseDraftRequest(
            id: 'qa_${patch.name}_$sz',
            title: '${patch.label} $sz',
            measurements: standardBlouseMeasurementsForSize(sz),
            family: BlouseFamily.threeDart,
            opening: BlouseOpening.frontOpen,
            hasPatti: true,
            sleeveStyle: BasicSleeveStyle.short,
            frontNeckStyle: BasicNeckStyle.round,
            backNeckStyle: BasicNeckStyle.uDeep,
            patchStyle: patch,
          ),
        );
        final errors = doc.diagnostics
            .where((d) => d.severity == DiagnosticSeverity.error)
            .toList();
        expect(errors, isEmpty, reason: '${patch.name} size $sz: $errors');
        final templates = doc.pieces.where((p) => p.id.startsWith('patch_'));
        expect(templates, isNotEmpty);
        for (final tp in templates) {
          expect(tp.cutContour.isClosed, isTrue);
        }
        totalRuns++;
      }
    }
    expect(totalRuns, 80);
  });

  test('P7-P9 patches: PatchVisualPainter renders cleanly at card size', () {
    for (final patch in p7p8p9Patches) {
      expect(
        () => PatchVisualPainter(style: patch).paint(
          Canvas(PictureRecorder()),
          const Size(120, 100),
        ),
        returnsNormally,
      );
    }
  });
}
