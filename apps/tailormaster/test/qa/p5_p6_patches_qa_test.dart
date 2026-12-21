import 'dart:ui' show PictureRecorder;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:tailormaster/features/studio/catalog_visuals/patch_visual_painter.dart';

import 'design_qa_harness.dart';

void main() {
  const p5p6Patches = [
    PatchStyle.scallopedBorderPatch,
    PatchStyle.templeGopuramPatch,
    PatchStyle.zariWovenKathBorder,
    PatchStyle.verticalSpinePanel,
    PatchStyle.maggamAariFrame,
    PatchStyle.mirrorAblaClusterBorder,
  ];

  test('P5+P6 patches: renders 6-row TailorTrix Patch QA sheet', () async {
    final file = await DesignQaHarness.renderPatchBatchSheet(
      tag: 'p5_p6',
      patches: p5p6Patches,
    );
    expect(file.existsSync(), isTrue);
    expect(file.lengthSync(), greaterThan(15000));
  });

  test('P5+P6 patches: math audit across sizes 28–46 (60 runs)', () {
    const engine = DraftingEngine();
    var totalRuns = 0;
    for (final patch in p5p6Patches) {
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
    expect(totalRuns, 60);
  });

  test('P5+P6 patches: PatchVisualPainter renders cleanly at card size', () {
    for (final patch in p5p6Patches) {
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
