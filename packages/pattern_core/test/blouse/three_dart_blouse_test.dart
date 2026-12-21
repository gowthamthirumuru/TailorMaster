import 'dart:math' as math;

import 'package:pattern_core/pattern_core.dart';
import 'package:test/test.dart';

void main() {
  const engine = DraftingEngine();

  group('Size 28–46 chart & odd interpolation', () {
    test('interpolates odd Size 39 midway between 38 and 40', () {
      final s38 = standardBlouseMeasurementsForSize(38);
      final s39 = standardBlouseMeasurementsForSize(39);
      final s40 = standardBlouseMeasurementsForSize(40);
      expect(s39.lengthMm, closeTo(0.5 * (s38.lengthMm + s40.lengthMm), 1e-6));
      expect(mmToInch(s39.upperChestMm), closeTo(39.0, 1e-6));
      expect(mmToInch(s39.waistMm), closeTo(33.0, 1e-6));
      expect(mmToInch(s39.armholeRoundMm), closeTo(17.5, 1e-6));
    });
  });

  group('Size 40 BO WP reference alignment', () {
    test('matches core dimensions from 4K reference grid', () {
      final req = BlouseDraftRequest(
        id: 'ref_40',
        measurements: standardBlouseMeasurementsForSize(40),
        opening: BlouseOpening.backOpen,
        hasPatti: true,
        customization: const BlouseCustomization(hookSeamMm: 0.0),
      );
      final doc = engine.draftBlouse(req);

      expect(doc.hasErrors, isFalse, reason: doc.diagnostics.join('\n'));
      expect(doc.pieces.length, 4); // Back, Front, Cross Patti, Sleeve

      final backBox = doc.pieceById('back')!.boundingBox();
      expect(mmToInch(backBox.height), closeTo(16.0, 0.05));
      expect(
        mmToInch(doc.computedMetricsMm['effectiveHalfShoulder']!),
        closeTo(5.75, 0.05),
      );

      final sleeveBox = doc.pieceById('sleeve')!.boundingBox();
      expect(mmToInch(sleeveBox.height), closeTo(8.0, 0.05));

      final hemDim = doc
          .pieceById('sleeve')!
          .dimensions
          .firstWhere((d) => d.label == 'Hem Cut');
      expect(mmToInch(hemDim.valueMm), closeTo(16.5, 0.05));

      final pattiBox = doc.pieceById('cross_patti')!.boundingBox();
      // Rotated 90° beside Back -> height = exact solved pattiLen (~11.08" matching
      // curved Front lower stitch arc within <= 0.2 mm), width = hookSideH (~4.0").
      expect(mmToInch(pattiBox.height), closeTo(11.08, 0.05));
      expect(mmToInch(pattiBox.width), closeTo(4.0, 0.05));

      // Front center contour MUST be strictly closed (fixes Gen 1 bug!).
      expect(
        doc
            .pieceById('front')!
            .cutContour
            .isGeometricallyClosed(toleranceMm: 0.1),
        isTrue,
      );
      // 3 darts + 1 bust apex drill hole.
      expect(doc.pieceById('front')!.darts.length, 3);
      expect(doc.pieceById('front')!.drillHoles.length, 1);
    });
  });

  group('76-draft sweep (ALL 19 sizes 28–46 × FO/BO × WP/WOP)', () {
    test('zero geometry errors across entire matrix', () {
      var count = 0;
      for (final size in kStandardBlouseSizes) {
        final m = standardBlouseMeasurementsForSize(size);
        for (final opening in BlouseOpening.values) {
          for (final hasPatti in [true, false]) {
            final req = BlouseDraftRequest(
              id: 'sweep_${size}_${opening.code}_$hasPatti',
              measurements: m,
              opening: opening,
              hasPatti: hasPatti,
            );
            final doc = engine.draftBlouse(req);
            final errors = doc.diagnostics
                .where((d) => d.severity == DiagnosticSeverity.error)
                .toList();
            expect(
              errors,
              isEmpty,
              reason:
                  'Failed on size=$size opening=${opening.code} wp=$hasPatti: $errors',
            );
            expect(doc.pieces.length, hasPatti ? 4 : 3);
            count++;
          }
        }
      }
      expect(count, 76);
    });
  });

  group('All sleeve & neck style combinations', () {
    test('drafts all 6 base sleeves cleanly', () {
      final m = standardBlouseMeasurementsForSize(36);
      for (final sleeve in BasicSleeveStyle.values) {
        final doc = engine.draftBlouse(
          BlouseDraftRequest(
            id: 'slv_${sleeve.name}',
            measurements: m,
            sleeveStyle: sleeve,
          ),
        );
        expect(
          doc.hasErrors,
          isFalse,
          reason: 'Sleeve ${sleeve.name}: ${doc.diagnostics}',
        );
      }
    });

    test('drafts all 8 neck shapes cleanly on both front and back', () {
      final m = standardBlouseMeasurementsForSize(36);
      for (final neck in BasicNeckStyle.values) {
        final doc = engine.draftBlouse(
          BlouseDraftRequest(
            id: 'neck_${neck.name}',
            measurements: m,
            frontNeckStyle: neck,
            backNeckStyle: neck,
          ),
        );
        expect(
          doc.hasErrors,
          isFalse,
          reason: 'Neck ${neck.name}: ${doc.diagnostics}',
        );
      }
    });
  });

  group('Domain features (ease, padded cups, heavy bust, 45° bias)', () {
    test('stitchedGarment adds zero ease while body adds preset ease', () {
      final base = standardBlouseMeasurementsForSize(36);
      final bodyDoc = engine.draftBlouse(
        BlouseDraftRequest(
          id: 'body',
          measurements: base.copyWith(source: MeasureSource.body),
          fitPreset: FitPreset.bodyMeasurementsFitted,
        ),
      );
      final oldDoc = engine.draftBlouse(
        BlouseDraftRequest(
          id: 'old',
          measurements: base.copyWith(source: MeasureSource.stitchedGarment),
          fitPreset: FitPreset.bodyMeasurementsFitted,
        ),
      );
      final diffIn = mmToInch(
        bodyDoc.computedMetricsMm['effectiveCenterChest']! -
            oldDoc.computedMetricsMm['effectiveCenterChest']!,
      );
      expect(diffIn, closeTo(1.5, 0.01));
    });

    test('paddedCups adds exact +0.5" bust ease', () {
      final base = standardBlouseMeasurementsForSize(38);
      final plain = engine.draftBlouse(
        BlouseDraftRequest(id: 'plain', measurements: base),
      );
      final padded = engine.draftBlouse(
        BlouseDraftRequest(
          id: 'padded',
          measurements: base,
          customization: const BlouseCustomization(paddedCups: true),
        ),
      );
      expect(
        mmToInch(
          padded.computedMetricsMm['effectiveCenterChest']! -
              plain.computedMetricsMm['effectiveCenterChest']!,
        ),
        closeTo(0.5, 0.01),
      );
    });

    test('heavy bust cup delta adds extra front length and info tip', () {
      final m = standardBlouseMeasurementsForSize(
        38,
      ).copyWith(upperChestMm: inchToMm(36), centerChestMm: inchToMm(41));
      final doc = engine.draftBlouse(
        BlouseDraftRequest(id: 'heavy', measurements: m),
      );
      expect(doc.hasErrors, isFalse);
      expect(mmToInch(doc.computedMetricsMm['cupDelta']!), closeTo(5.0, 0.01));
      expect(
        mmToInch(doc.computedMetricsMm['extraFrontLength']!),
        greaterThan(0.5),
      );
      expect(
        doc.diagnostics.any((d) => d.code == 'HEAVY_BUST_CUP_DELTA'),
        isTrue,
      );
    });

    test('crossBias45 rotates front grainline arrow to 45°', () {
      final doc = engine.draftBlouse(
        BlouseDraftRequest(
          id: 'bias',
          measurements: standardBlouseMeasurementsForSize(36),
          customization: const BlouseCustomization(
            cutGrain: GrainType.crossBias45,
          ),
        ),
      );
      final gl = doc.pieceById('front')!.grainline!;
      final delta = gl.end - gl.start;
      final angleDeg = math.atan2(delta.y, delta.x) * 180.0 / math.pi;
      expect(angleDeg, closeTo(45.0, 0.5));
      expect(gl.label, '45° BIAS');
    });
  });
}
