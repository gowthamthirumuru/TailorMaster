import 'package:pattern_core/pattern_core.dart';
import 'package:test/test.dart';

void main() {
  const engine = DraftingEngine();

  group('fabric_nester', () {
    test('packs Size 40 blouse pieces inside 36", 44", and A0 rolls', () {
      final doc = engine.draftBlouse(
        BlouseDraftRequest(
          id: 'nest-40',
          measurements: standardBlouseMeasurementsForSize(40),
        ),
      );
      for (final roll in [
        FabricRollWidth.cloth36In,
        FabricRollWidth.cloth44In,
        FabricRollWidth.a0,
      ]) {
        final layout = nestPatternForRoll(doc, rollWidthMm: roll.widthMm);
        final expectedCopies = doc.pieces.fold<int>(
          0,
          (sum, p) => sum + (p.cutQuantity < 1 ? 1 : p.cutQuantity),
        );
        expect(layout.placed, hasLength(expectedCopies));
        expect(layout.estimatedMainMeters, inInclusiveRange(0.7, 3.0));
        expect(layout.efficiencyPercent, greaterThan(0));
        for (final p in layout.placed) {
          expect(p.positionMm.x, greaterThanOrEqualTo(0));
          expect(p.positionMm.y, greaterThanOrEqualTo(0));
        }
      }
    });

    test(
      'never rotates 45° bias Katori cup even when allowRotateStraight is true',
      () {
        final doc = engine.draftBlouse(
          BlouseDraftRequest(
            id: 'nest-katori',
            family: BlouseFamily.katori,
            measurements: standardBlouseMeasurementsForSize(40),
          ),
        );
        final layout = nestPatternForRoll(
          doc,
          rollWidthMm: FabricRollWidth.roll24In.widthMm,
          allowRotateStraight: true,
        );
        final cupPlacement = layout.placed.firstWhere(
          (p) => p.piece.id == 'katori_cup',
        );
        expect(cupPlacement.rotated90, isFalse);
      },
    );
  });

  group('vector exporters (.svg, .dxf, .plt)', () {
    final doc = engine.draftBlouse(
      BlouseDraftRequest(
        id: 'exp-40',
        title: 'Size 40 Export Test',
        measurements: standardBlouseMeasurementsForSize(40),
      ),
    );

    test(
      'SVG exports true-scale mm document with semantic layers & closed cuts',
      () {
        final res = exportPatternToSvg(doc);
        expect(res.extension, 'svg');
        expect(res.content, contains('<?xml version="1.0"'));
        expect(
          res.content,
          contains('width="${res.widthMm.toStringAsFixed(3)}mm"'),
        );
        expect(res.content, contains('id="layer-cut"'));
        expect(res.content, contains('id="layer-stitch"'));
        expect(res.content, contains('id="layer-darts"'));
        expect(res.content, contains('id="layer-notches"'));
        expect(res.content, contains('id="layer-grain"'));
        expect(res.content, contains(' Z"'));
        expect(res.totalCutLengthMm, greaterThan(1000));
      },
    );

    test('DXF exports balanced R12/AAMA file with all 7 ASTM D6673 layers', () {
      final res = exportPatternToDxf(doc);
      expect(res.extension, 'dxf');
      final text = res.content;
      expect(RegExp(r'\bSECTION\b').allMatches(text).length, 3);
      expect(RegExp(r'\bENDSEC\b').allMatches(text).length, 3);
      expect(text, contains(r'$MEASUREMENT'));
      expect(text, isNot(contains(r'$INSUNITS')));
      expect(text, contains('LTYPE'));
      expect(text, contains('ENTITIES'));
      expect(text.trimRight().endsWith('EOF'), isTrue);
      for (final layer in ['1', '4', '7', '8', '11', '13', '14']) {
        expect(
          text,
          contains('LAYER\n2\n$layer\n'),
          reason: 'Missing ASTM layer $layer',
        );
      }
    });

    test(
      'HPGL .plt emits balanced commands and strictly non-negative coords',
      () {
        final res = exportPatternToHpgl(doc);
        expect(res.extension, 'plt');
        expect(res.content.startsWith('IN;'), isTrue);
        expect(res.content.endsWith('PU0,0;SP0;'), isTrue);
        expect(res.content, contains('SP1;'));
        expect(res.content, contains('SP2;'));

        // Verify zero negative coordinates appear inside any PU/PD pair.
        final negCoord = RegExp(r'(PU|PD)[^;]*-\d');
        expect(negCoord.hasMatch(res.content), isFalse);
        expect(res.entityCount, greaterThan(10));
      },
    );
  });
}
