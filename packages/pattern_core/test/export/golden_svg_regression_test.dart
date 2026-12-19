import 'package:pattern_core/pattern_core.dart';
import 'package:test/test.dart';

void main() {
  const engine = DraftingEngine();

  group('Golden SVG determinism & canonical dimension regression', () {
    final cases = [
      (
        label: '3-Dart Size 40 BO WP',
        request: BlouseDraftRequest(
          id: 'golden-3d-40',
          title: 'Golden 3-Dart Size 40',
          family: BlouseFamily.threeDart,
          opening: BlouseOpening.backOpen,
          hasPatti: true,
          measurements: standardBlouseMeasurementsForSize(40),
        ),
        expectedPieces: 4,
      ),
      (
        label: '4-Dart Size 34 FO WP',
        request: BlouseDraftRequest(
          id: 'golden-4d-34',
          title: 'Golden 4-Dart Size 34',
          family: BlouseFamily.fourDart,
          opening: BlouseOpening.frontOpen,
          hasPatti: true,
          measurements: standardBlouseMeasurementsForSize(34),
        ),
        expectedPieces: 4,
      ),
      (
        label: 'Princess Size 36 BO WOP',
        request: BlouseDraftRequest(
          id: 'golden-pr-36',
          title: 'Golden Princess Size 36',
          family: BlouseFamily.princess,
          opening: BlouseOpening.backOpen,
          hasPatti: false,
          measurements: standardBlouseMeasurementsForSize(36),
        ),
        expectedPieces: 5,
      ),
      (
        label: 'Katori Size 38 FO WP',
        request: BlouseDraftRequest(
          id: 'golden-ka-38',
          title: 'Golden Katori Size 38',
          family: BlouseFamily.katori,
          opening: BlouseOpening.frontOpen,
          hasPatti: true,
          measurements: standardBlouseMeasurementsForSize(38),
        ),
        expectedPieces: 6,
      ),
      (
        label: 'Sabyasachi Size 42 BO WP',
        request: BlouseDraftRequest(
          id: 'golden-sa-42',
          title: 'Golden Sabyasachi Size 42',
          family: BlouseFamily.sabyasachi,
          opening: BlouseOpening.backOpen,
          hasPatti: true,
          frontNeckStyle: BasicNeckStyle.sweetheart,
          measurements: standardBlouseMeasurementsForSize(42),
        ),
        expectedPieces: 6,
      ),
    ];

    for (final c in cases) {
      test('${c.label} produces byte-deterministic SVG & clean geometry', () {
        final doc1 = engine.draftBlouse(c.request);
        final doc2 = engine.draftBlouse(c.request);

        expect(doc1.hasErrors, isFalse);
        expect(doc1.pieces, hasLength(c.expectedPieces));

        final svg1 = exportPatternToSvg(doc1);
        final svg2 = exportPatternToSvg(doc2);

        // Must be strictly byte-for-byte deterministic across runs.
        expect(svg1.content, equals(svg2.content));
        expect(svg1.entityCount, equals(svg2.entityCount));
        expect(svg1.totalCutLengthMm, closeTo(svg2.totalCutLengthMm, 1e-9));

        // Sanity bounds: closed valid geometry in mm.
        expect(svg1.widthMm, greaterThan(200));
        expect(svg1.heightMm, greaterThan(400));
        expect(svg1.totalCutLengthMm, greaterThan(1500));

        // DXF & HPGL must also be valid & non-empty.
        final dxf = exportPatternToDxf(doc1);
        final plt = exportPatternToHpgl(doc1);
        expect(dxf.content.trimRight().endsWith('EOF'), isTrue);
        expect(plt.content.endsWith('PU0,0;SP0;'), isTrue);
      });
    }
  });
}
