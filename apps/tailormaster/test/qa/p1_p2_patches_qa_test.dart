import 'dart:ui' show PictureRecorder;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:tailormaster/features/studio/catalog_visuals/patch_visual_painter.dart';

import 'design_qa_harness.dart';

void main() {
  const p1p2Patches = [
    PatchStyle.none,
    PatchStyle.model1VMedallion,
    PatchStyle.model2CradleArch,
    PatchStyle.dualToneSignatureFrame,
    PatchStyle.pipedNeckBand,
    PatchStyle.doublePipingTrim,
    PatchStyle.contrastUCollarPatch,
  ];

  test('P1+P2 patches: renders 7-row TailorTrix Patch QA sheet', () async {
    final file = await DesignQaHarness.renderPatchBatchSheet(
      tag: 'p1_p2',
      patches: p1p2Patches,
    );
    expect(file.existsSync(), isTrue);
    expect(file.lengthSync(), greaterThan(15000));
  });

  test('P1+P2 patches: math audit across sizes 28–46 (70 runs)', () {
    const engine = DraftingEngine();
    var totalRuns = 0;
    for (final patch in p1p2Patches) {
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
        if (patch != PatchStyle.none) {
          final templates = doc.pieces.where((p) => p.id.startsWith('patch_'));
          expect(templates, isNotEmpty);
          for (final tp in templates) {
            expect(tp.cutContour.isClosed, isTrue);
            if (patch == PatchStyle.pipedNeckBand ||
                patch == PatchStyle.doublePipingTrim) {
              expect(tp.stitchContour, isNotNull);
              expect(tp.stitchContour!.isClosed, isTrue);
            }
          }
        }
        totalRuns++;
      }
    }
    expect(totalRuns, 70);
  });

  test('P1+P2 patches: PatchVisualPainter renders cleanly at card size', () {
    for (final patch in p1p2Patches) {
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
