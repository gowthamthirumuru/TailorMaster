import 'package:pattern_core/pattern_core.dart';
import 'package:test/test.dart';

void main() {
  const engine = DraftingEngine();

  group('Full Blouse Catalog sweep (Phase 9)', () {
    test(
      'ALL 5 blouse families x FO/BO x sizes 28..46 pass zero geometry errors',
      () {
        var draftsChecked = 0;
        for (final family in BlouseFamily.values) {
          for (final opening in BlouseOpening.values) {
            for (final size in [28, 32, 36, 39, 40, 44, 46]) {
              final doc = engine.draftBlouse(
                BlouseDraftRequest(
                  id: '${family.name}-${opening.code}-$size',
                  family: family,
                  opening: opening,
                  measurements: standardBlouseMeasurementsForSize(size),
                ),
              );
              expect(
                doc.hasErrors,
                isFalse,
                reason:
                    'Errors in ${family.name} ${opening.code} size $size: ${doc.diagnostics.where((d) => d.severity == DiagnosticSeverity.error).map((d) => d.message).toList()}',
              );
              expect(doc.pieces, isNotEmpty);

              // Marking guide covers every emitted piece.
              final steps = generateMarkingSteps(doc);
              for (final piece in doc.pieces) {
                expect(
                  markingStepsForPiece(steps, piece.id),
                  isNotEmpty,
                  reason:
                      'Missing marking steps for ${piece.id} (${family.name})',
                );
              }
              draftsChecked++;
            }
          }
        }
        expect(draftsChecked, BlouseFamily.values.length * 2 * 7);
      },
    );

    test('4-Dart blouse adds 4th side-seam dart aimed at bust apex', () {
      final doc = engine.draftBlouse(
        BlouseDraftRequest(
          id: '4dart-36',
          family: BlouseFamily.fourDart,
          measurements: standardBlouseMeasurementsForSize(36),
        ),
      );
      final front = doc.pieceById('front')!;
      expect(front.darts, hasLength(4));
      expect(front.darts.any((d) => d.id == 'front_side_dart'), isTrue);
    });

    test('Princess Cut splits front with matched seam arc length < 1.5 mm', () {
      for (final size in [28, 34, 38, 42, 46]) {
        final doc = engine.draftBlouse(
          BlouseDraftRequest(
            id: 'princess-$size',
            family: BlouseFamily.princess,
            measurements: standardBlouseMeasurementsForSize(size),
          ),
        );
        expect(doc.pieceById('princess_center'), isNotNull);
        expect(doc.pieceById('princess_side'), isNotNull);
        expect(doc.pieceById('bias_strip'), isNotNull);
        final diff = doc.computedMetricsMm['princessSeamDiff']!;
        expect(
          diff,
          lessThan(1.5),
          reason: 'Princess seam mismatch ($diff mm) on size $size',
        );
      }
    });

    test('Katori blouse enforces 45° Cross Bias cup + side cradle + belt', () {
      final doc = engine.draftBlouse(
        BlouseDraftRequest(
          id: 'katori-40',
          family: BlouseFamily.katori,
          measurements: standardBlouseMeasurementsForSize(40),
        ),
      );
      final cup = doc.pieceById('katori_cup')!;
      expect(cup.grainType, GrainType.crossBias45);
      expect(doc.pieceById('katori_side'), isNotNull);
      expect(doc.pieceById('cross_patti'), isNotNull);
      expect(doc.pieceById('bias_strip'), isNotNull);
    });

    test(
      'Sabyasachi blouse emits sculpted center, side, wide belt & bias strip',
      () {
        final doc = engine.draftBlouse(
          BlouseDraftRequest(
            id: 'sabya-38',
            family: BlouseFamily.sabyasachi,
            frontNeckStyle: BasicNeckStyle.sweetheart,
            measurements: standardBlouseMeasurementsForSize(38),
          ),
        );
        expect(doc.pieceById('sabya_center'), isNotNull);
        expect(doc.pieceById('sabya_side'), isNotNull);
        expect(doc.pieceById('sabya_belt'), isNotNull);
        expect(doc.pieceById('bias_strip'), isNotNull);
      },
    );

    test('ALL 14 neck shapes draft cleanly on front and back', () {
      for (final neck in BasicNeckStyle.values) {
        final doc = engine.draftBlouse(
          BlouseDraftRequest(
            id: 'neck-${neck.name}',
            frontNeckStyle: neck,
            backNeckStyle: neck,
            measurements: standardBlouseMeasurementsForSize(38),
          ),
        );
        expect(doc.hasErrors, isFalse, reason: 'Failed on neck ${neck.name}');
      }
      expect(BasicNeckStyle.values, hasLength(48));
    });

    test(
      'ALL 10 sleeve styles draft cleanly (incl. puff, bell, bishop, angel)',
      () {
        for (final sleeve in BasicSleeveStyle.values) {
          final doc = engine.draftBlouse(
            BlouseDraftRequest(
              id: 'sleeve-${sleeve.name}',
              sleeveStyle: sleeve,
              measurements: standardBlouseMeasurementsForSize(38),
            ),
          );
          expect(
            doc.hasErrors,
            isFalse,
            reason: 'Failed on sleeve ${sleeve.name}',
          );
          final slv = doc.pieceById('sleeve');
          if (slv != null) {
            expect(slv.boundingBox().width, greaterThan(150));
          } else {
            expect(
              doc.pieces.any(
                (p) =>
                    p.id.contains('strap') ||
                    p.id.contains('facing') ||
                    p.id.contains('drape') ||
                    p.id.contains('cape') ||
                    p.id.contains('flounce'),
              ),
              isTrue,
              reason: 'Missing companion sleeve piece for ${sleeve.name}',
            );
          }
        }
        expect(BasicSleeveStyle.values, hasLength(42));
      },
    );
  });
}
