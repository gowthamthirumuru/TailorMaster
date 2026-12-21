import 'dart:math' as math;

import 'package:pattern_core/pattern_core.dart';
import 'package:test/test.dart';

void main() {
  const engine = DraftingEngine();

  group('Tier 1 Contoured Blouse Seam-Parity & Companion Audit', () {
    test('doubleKatori emits valid equator arc matching cup widths', () {
      for (final size in [32, 36, 42]) {
        final doc = engine.draftBlouse(
          BlouseDraftRequest(
            id: 'sp_dk_$size',
            family: BlouseFamily.doubleKatori,
            measurements: standardBlouseMeasurementsForSize(size),
          ),
        );
        final upper = doc.pieceById('double_katori_upper')!;
        final lower = doc.pieceById('double_katori_lower')!;
        final eqArc = doc.computedMetricsMm['katoriEquatorArcMm']!;
        expect(eqArc, greaterThan(upper.boundingBox().width * 0.8));
        expect(
          (upper.boundingBox().width - lower.boundingBox().width).abs(),
          lessThanOrEqualTo(0.25),
        );
      }
    });

    test('shoulderPrincess shares exact seam curve arc on CF and Side', () {
      for (final size in [30, 36, 44]) {
        final doc = engine.draftBlouse(
          BlouseDraftRequest(
            id: 'sp_sp_$size',
            family: BlouseFamily.shoulderPrincess,
            measurements: standardBlouseMeasurementsForSize(size),
          ),
        );
        final seamArc = doc.computedMetricsMm['princessSeamArcMm']!;
        final cf = doc.pieceById('shoulder_princess_center')!;
        final side = doc.pieceById('shoulder_princess_side')!;
        final cfMaxSeg = cf.cutContour.segments
            .map((s) => s.arcLength())
            .reduce(math.max);
        final sideMaxSeg = side.cutContour.segments
            .map((s) => s.arcLength())
            .reduce(math.max);
        expect(cfMaxSeg, greaterThanOrEqualTo(seamArc - 0.5));
        expect(sideMaxSeg, greaterThanOrEqualTo(seamArc - 0.5));
      }
    });

    test('corsetBustier panel widths sum consistently with chest & waist', () {
      final m = standardBlouseMeasurementsForSize(36);
      final doc = engine.draftBlouse(
        BlouseDraftRequest(
          id: 'sp_cor',
          family: BlouseFamily.corsetBustier,
          measurements: m,
        ),
      );
      final cf = doc.pieceById('corset_cf')!;
      final mid = doc.pieceById('corset_mid')!;
      final side = doc.pieceById('corset_side')!;
      final back = doc.pieceById('back')!;
      final totalFrontW =
          cf.boundingBox().width +
          mid.boundingBox().width +
          side.boundingBox().width;
      expect(totalFrontW, greaterThan(m.centerChestMm / 4.0));
      expect(back.drillHoles.length, 6);
      expect(cf.internalLines.any((l) => l.id == 'corset_cf_boning'), isTrue);
    });

    test('angrakhaWrap includes 6.5 cm diagonal overlap and dori anchor', () {
      final m = standardBlouseMeasurementsForSize(36);
      final doc = engine.draftBlouse(
        BlouseDraftRequest(
          id: 'sp_ang',
          family: BlouseFamily.angrakhaWrap,
          measurements: m,
        ),
      );
      final front = doc.pieceById('angrakha_front')!;
      final overlap = doc.computedMetricsMm['angrakhaOverlapMm']!;
      expect(overlap, closeTo(inchToMm(2.55), 0.5));
      expect(front.drillHoles, isNotEmpty);
      expect(front.internalLines.any((l) => l.id == 'angrakha_cf_line'), isTrue);
    });

    test('peplum skirt arc spans waist circumference cleanly', () {
      final m = standardBlouseMeasurementsForSize(36);
      final doc = engine.draftBlouse(
        BlouseDraftRequest(
          id: 'sp_pep',
          family: BlouseFamily.peplum,
          measurements: m,
        ),
      );
      final pep = doc.pieceById('peplum_skirt')!;
      final expectedOuterR =
          math.max(inchToMm(3.5), m.waistMm / (2.0 * math.pi)) + inchToMm(6.5);
      expect(pep.boundingBox().width, closeTo(expectedOuterR * 2.0, 2.0));
    });

    test('contoured companion extras (yoke, drape, tapered tie) are clean', () {
      final m = standardBlouseMeasurementsForSize(36);
      final cases = <(BlouseFamily, String)>[
        (BlouseFamily.splitBackCorsetCholi, 'split_back_upper_yoke'),
        (BlouseFamily.asymmetricPleatedSabyasachi, 'asymmetric_pleat_drape'),
        (BlouseFamily.tieBackCholi, 'choli_tie_strap'),
      ];
      for (final (family, pieceId) in cases) {
        final doc = engine.draftBlouse(
          BlouseDraftRequest(
            id: 'sp_comp_${family.name}',
            family: family,
            measurements: m,
          ),
        );
        final p = doc.pieceById(pieceId)!;
        expect(p.cutContour.isGeometricallyClosed(toleranceMm: 0.35), isTrue);
        expect(p.stitchContour, isNotNull);
        expect(
          p.stitchContour!.isGeometricallyClosed(toleranceMm: 0.35),
          isTrue,
        );
        expect(
          findFirstSelfIntersection(p.cutContour.flatten(maxErrorMm: 0.25)),
          isNull,
        );
        expect(
          p.cutContour.segments.any((s) => s is CubicSegment) ||
              pieceId == 'choli_tie_strap',
          isTrue,
          reason: '$pieceId should be contoured rather than a plain rectangle',
        );
      }
    });
  });
}
