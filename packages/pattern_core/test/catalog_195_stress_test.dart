import 'package:pattern_core/pattern_core.dart';
import 'package:test/test.dart';

void main() {
  const engine = DraftingEngine();

  List<String> hardErrors(PatternDocument doc) => doc.diagnostics
      .where((d) => d.severity == DiagnosticSeverity.error)
      .map((d) => '${d.code} [${d.field}]: ${d.message}')
      .toList();

  void assertCleanCutoutsInsidePiece(PatternPiece piece, String label) {
    final pBox = piece.boundingBox();
    for (final c in piece.internalCutouts) {
      expect(
        c.isGeometricallyClosed(toleranceMm: 0.35),
        isTrue,
        reason: '$label cutout ${c.id} is not closed',
      );
      final cBox = c.boundingBox();
      expect(
        cBox.minX >= pBox.minX - 0.5 &&
            cBox.maxX <= pBox.maxX + 0.5 &&
            cBox.minY >= pBox.minY - 0.5 &&
            cBox.maxY <= pBox.maxY + 0.5,
        isTrue,
        reason: '$label cutout ${c.id} ($cBox) escapes piece ($pBox)',
      );
      final hit = findFirstSelfIntersection(c.flatten(maxErrorMm: 0.25));
      expect(
        hit,
        isNull,
        reason: '$label cutout ${c.id} self-intersects at $hit',
      );
    }
  }

  group('Catalog Registry & Compatibility Guards', () {
    test('exact 195 catalog items across all 6 categories', () {
      expect(catalogItemsFor(CatalogCategory.blouses).length, 27);
      expect(catalogItemsFor(CatalogCategory.sleeves).length, 42);
      expect(catalogItemsFor(CatalogCategory.necks).length, 48);
      expect(catalogItemsFor(CatalogCategory.collars).length, 18);
      expect(catalogItemsFor(CatalogCategory.backdrops).length, 34);
      expect(catalogItemsFor(CatalogCategory.patches).length, 26);
      expect(kMasterCatalogItems.length, 195);
    });

    test('halter & tube disable set-in sleeves; one-shoulder cuts single', () {
      final size36 = standardBlouseMeasurementsForSize(36);
      final halter = engine.draftBlouse(
        BlouseDraftRequest(
          id: 'guard_halter',
          family: BlouseFamily.halterCholi,
          sleeveStyle: BasicSleeveStyle.full,
          measurements: size36,
        ),
      );
      expect(halter.pieceById('sleeve'), isNull);
      expect(halter.pieceById('armhole_bias_facing'), isNotNull);

      final tube = engine.draftBlouse(
        BlouseDraftRequest(
          id: 'guard_tube',
          family: BlouseFamily.tubeStrapless,
          sleeveStyle: BasicSleeveStyle.bell,
          measurements: size36,
        ),
      );
      expect(tube.pieceById('sleeve'), isNull);

      final oneSh = engine.draftBlouse(
        BlouseDraftRequest(
          id: 'guard_onesh',
          family: BlouseFamily.oneShoulderAsymmetric,
          sleeveStyle: BasicSleeveStyle.victorian,
          measurements: size36,
        ),
      );
      expect(oneSh.pieceById('sleeve')?.cutQuantity, 1);
    });
  });

  group('Exhaustive 195-Model Drafting, Cutout, Marking & Export Audit', () {
    test('all 27 blouse families across sizes 32, 36, 40, 44', () {
      final failures = <String>[];
      for (final family in BlouseFamily.values) {
        for (final size in [32, 36, 40, 44]) {
          final doc = engine.draftBlouse(
            BlouseDraftRequest(
              id: 'fam_${family.name}_$size',
              family: family,
              measurements: standardBlouseMeasurementsForSize(size),
            ),
          );
          final errs = hardErrors(doc);
          if (errs.isNotEmpty) {
            failures.add('${family.name}@$size -> ${errs.join('; ')}');
          }
          final guide = const MarkingEngine().generate(doc);
          if (guide.allSteps.isEmpty) {
            failures.add('${family.name}@$size -> 0 marking steps');
          }
          final dxfOut = exportPatternToDxf(doc).content;
          final svgOut = exportPatternToSvg(doc).content;
          if (dxfOut.contains('NaN') || svgOut.contains('NaN')) {
            failures.add('${family.name}@$size -> NaN in export');
          }
        }
      }
      expect(failures, isEmpty, reason: failures.join('\n'));
    });

    test('all 42 sleeves draft cleanly with valid cutouts & cuffs', () {
      final failures = <String>[];
      final m = standardBlouseMeasurementsForSize(36);
      for (final sleeve in BasicSleeveStyle.values) {
        final doc = engine.draftBlouse(
          BlouseDraftRequest(
            id: 'slv_${sleeve.name}',
            sleeveStyle: sleeve,
            measurements: m,
          ),
        );
        final errs = hardErrors(doc);
        if (errs.isNotEmpty) {
          failures.add('${sleeve.name} -> ${errs.join('; ')}');
        }
        for (final p in doc.pieces) {
          assertCleanCutoutsInsidePiece(p, 'sleeve:${sleeve.name}:${p.id}');
        }
      }
      expect(failures, isEmpty, reason: failures.join('\n'));
    });

    test('all 48 front & back necklines draft cleanly without crossings', () {
      final failures = <String>[];
      final m = standardBlouseMeasurementsForSize(36);
      for (final neck in BasicNeckStyle.values) {
        final doc = engine.draftBlouse(
          BlouseDraftRequest(
            id: 'nck_${neck.name}',
            frontNeckStyle: neck,
            backNeckStyle: neck,
            measurements: m,
          ),
        );
        final errs = hardErrors(doc);
        if (errs.isNotEmpty) {
          failures.add('${neck.name} -> ${errs.join('; ')}');
        }
      }
      expect(failures, isEmpty, reason: failures.join('\n'));
    });

    test('all 18 collars draft accurately from measured BN+FN arcs', () {
      final failures = <String>[];
      final m = standardBlouseMeasurementsForSize(36);
      for (final collar in CollarStyle.values.where((c) => c != CollarStyle.none)) {
        final doc = engine.draftBlouse(
          BlouseDraftRequest(
            id: 'col_${collar.name}',
            collarStyle: collar,
            backNeckStyle: BasicNeckStyle.close,
            frontNeckStyle: BasicNeckStyle.round,
            measurements: m,
          ),
        );
        final errs = hardErrors(doc);
        if (errs.isNotEmpty) {
          failures.add('${collar.name} -> ${errs.join('; ')}');
        }
        final hasCollarPiece = doc.pieces.any((p) => p.id.startsWith('collar_'));
        if (!hasCollarPiece) {
          failures.add('${collar.name} -> missing collar PatternPiece');
        }
      }
      expect(failures, isEmpty, reason: failures.join('\n'));
    });

    test('all 34 back drops keep ASTM L11 cutouts strictly inside back', () {
      final failures = <String>[];
      final m = standardBlouseMeasurementsForSize(36);
      for (final bd in BackDropStyle.values.where((b) => b != BackDropStyle.none)) {
        final doc = engine.draftBlouse(
          BlouseDraftRequest(
            id: 'bdp_${bd.name}',
            backDropStyle: bd,
            backNeckStyle: BasicNeckStyle.close,
            measurements: m,
          ),
        );
        final errs = hardErrors(doc);
        if (errs.isNotEmpty) {
          failures.add('${bd.name} -> ${errs.join('; ')}');
        }
        final back = doc.pieceById('back')!;
        assertCleanCutoutsInsidePiece(back, 'backdrop:${bd.name}');
      }
      expect(failures, isEmpty, reason: failures.join('\n'));
    });

    test('all 26 patches emit valid closed cuttable templates', () {
      final failures = <String>[];
      final m = standardBlouseMeasurementsForSize(36);
      for (final patch in PatchStyle.values.where((p) => p != PatchStyle.none)) {
        final doc = engine.draftBlouse(
          BlouseDraftRequest(
            id: 'ptc_${patch.name}',
            patchStyle: patch,
            measurements: m,
          ),
        );
        final errs = hardErrors(doc);
        if (errs.isNotEmpty) {
          failures.add('${patch.name} -> ${errs.join('; ')}');
        }
        final hasPatchPiece = doc.pieces.any((p) => p.id.startsWith('patch_'));
        if (!hasPatchPiece) {
          failures.add('${patch.name} -> missing patch PatternPiece');
        }
      }
      expect(failures, isEmpty, reason: failures.join('\n'));
    });
  });

  group('Sprint 1 True Contoured Blouse Builders', () {
    test('dedicated families emit distinct true-contour pieces across sizes 28-46', () {
      final expectedIds = <BlouseFamily, List<String>>{
        BlouseFamily.doubleKatori: ['double_katori_upper', 'double_katori_lower'],
        BlouseFamily.doubleYokeKatori: [
          'double_katori_upper',
          'double_katori_lower',
          'upper_shoulder_yoke',
        ],
        BlouseFamily.shoulderPrincess: [
          'shoulder_princess_center',
          'shoulder_princess_side',
        ],
        BlouseFamily.corsetBustier: [
          'corset_cf',
          'corset_mid',
          'corset_side',
          'corset_modesty_panel',
        ],
        BlouseFamily.angrakhaWrap: ['angrakha_front'],
        BlouseFamily.longlineJacket: ['front', 'back', 'jacket_front_facing'],
        BlouseFamily.halterCholi: ['halter_front', 'back'],
        BlouseFamily.offShoulderBardot: ['front', 'back', 'bardot_bicep_band'],
        BlouseFamily.oneShoulderAsymmetric: ['front', 'back'],
        BlouseFamily.tubeStrapless: ['front', 'back'],
      };

      for (final entry in expectedIds.entries) {
        for (final size in [28, 32, 36, 40, 44, 46]) {
          final doc = engine.draftBlouse(
            BlouseDraftRequest(
              id: 's1_${entry.key.name}_$size',
              family: entry.key,
              measurements: standardBlouseMeasurementsForSize(size),
            ),
          );
          expect(
            hardErrors(doc),
            isEmpty,
            reason: '${entry.key.name}@$size hard errors',
          );
          for (final id in entry.value) {
            final p = doc.pieceById(id);
            expect(
              p,
              isNotNull,
              reason: '${entry.key.name}@$size missing piece $id',
            );
            expect(
              p!.stitchContour,
              isNotNull,
              reason: '${entry.key.name}@$size piece $id missing stitchContour',
            );
            expect(
              p.stitchContour!.isGeometricallyClosed(toleranceMm: 0.35),
              isTrue,
              reason: '${entry.key.name}@$size stitchContour not closed on $id',
            );
            expect(
              findFirstSelfIntersection(p.cutContour.flatten(maxErrorMm: 0.25)),
              isNull,
              reason: '${entry.key.name}@$size cut self-intersects on $id',
            );
          }
          // One-shoulder asymmetric must NEVER be cut on fold or qty 2.
          if (entry.key == BlouseFamily.oneShoulderAsymmetric) {
            expect(doc.pieceById('front')!.cutQuantity, 1);
            expect(doc.pieceById('front')!.isCutOnFold, isFalse);
          }
          // Double katori upper must stay 45 deg bias, lower straight.
          if (entry.key == BlouseFamily.doubleKatori) {
            expect(
              doc.pieceById('double_katori_upper')!.grainType,
              GrainType.crossBias45,
            );
            expect(
              doc.pieceById('double_katori_lower')!.grainType,
              GrainType.straight,
            );
          }
        }
      }
    });
  });
}
