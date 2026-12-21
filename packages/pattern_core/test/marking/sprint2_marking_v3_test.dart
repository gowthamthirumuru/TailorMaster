import 'package:pattern_core/pattern_core.dart';
import 'package:test/test.dart';

void main() {
  group('Tailor Measuring-Tape Fractions', () {
    test('rounds accurately to nearest 1/8 inch with Unicode glyphs', () {
      expect(formatTailorFractionInches(inchToMm(0.0)), '0"');
      expect(formatTailorFractionInches(inchToMm(0.125)), '⅛"');
      expect(formatTailorFractionInches(inchToMm(0.25)), '¼"');
      expect(formatTailorFractionInches(inchToMm(0.375)), '⅜"');
      expect(formatTailorFractionInches(inchToMm(0.5)), '½"');
      expect(formatTailorFractionInches(inchToMm(0.625)), '⅝"');
      expect(formatTailorFractionInches(inchToMm(0.75)), '¾"');
      expect(formatTailorFractionInches(inchToMm(0.875)), '⅞"');
      expect(formatTailorFractionInches(inchToMm(10.25)), '10¼"');
      expect(formatTailorFractionInches(inchToMm(5.38)), '5⅜"');
      expect(formatTailorFractionInches(inchToMm(3.98)), '4"');
    });

    test('formatDisplayMeasurement respects decimal, fraction, and cm', () {
      final mm = inchToMm(10.25);
      expect(
        formatWithDisplayFormat(mm, MeasurementDisplayFormat.inchesDecimal),
        '10.25 in',
      );
      expect(
        formatWithDisplayFormat(mm, MeasurementDisplayFormat.inchesFraction),
        '10¼"',
      );
      expect(
        formatWithDisplayFormat(mm, MeasurementDisplayFormat.centimeters),
        formatMeasurement(mm, DisplayUnit.centimeters),
      );
    });
  });

  group('Marking Guide v3 Specialized Builders', () {
    const engine = DraftingEngine();
    final size36 = standardBlouseMeasurementsForSize(36);

    test('double katori uses dedicated equator split steps & fractions', () {
      final doc = engine.draftBlouse(
        BlouseDraftRequest(
          id: 'mk_dk',
          family: BlouseFamily.doubleKatori,
          measurements: size36,
        ),
      );
      final plan = const MarkingEngine().generate(
        doc,
        unit: DisplayUnit.inches,
        useFractions: true,
      );
      final upper = plan.pieceById('double_katori_upper')!;
      expect(upper.steps.length, 2);
      expect(upper.steps.first.title, contains('45° Cross Bias'));
      expect(upper.steps.last.title, contains('Equator'));
      expect(upper.steps.first.shortAction, contains('"'));
    });

    test('peplum & collar & back cutout emit specialized v3 steps', () {
      final doc = engine.draftBlouse(
        BlouseDraftRequest(
          id: 'mk_pep',
          family: BlouseFamily.peplum,
          collarStyle: CollarStyle.mandarinStand,
          backDropStyle: BackDropStyle.keyholeDrop,
          backNeckStyle: BasicNeckStyle.close,
          measurements: size36,
        ),
      );
      final plan = const MarkingEngine().generate(doc);
      final peplum = plan.pieceById('peplum_skirt')!;
      expect(peplum.steps.first.title, contains('Compass-Swing'));
      final back = plan.pieceById('back')!;
      expect(
        back.steps.any((s) => s.stableId == 'back:v3:backdrop_cutout'),
        isTrue,
      );
      final collar = plan.pieces.firstWhere((p) => p.pieceId.startsWith('collar_'));
      expect(collar.steps.first.stableId, contains(':v3:arc_check'));
    });

    test('angrakha & corset & shoulder princess emit dedicated steps', () {
      final ang = engine.draftBlouse(
        BlouseDraftRequest(
          id: 'mk_ang',
          family: BlouseFamily.angrakhaWrap,
          measurements: size36,
        ),
      );
      expect(
        const MarkingEngine()
            .generate(ang)
            .pieceById('angrakha_front')!
            .steps
            .first
            .stableId,
        'angrakha_front:v3:wrap_guide',
      );

      final corset = engine.draftBlouse(
        BlouseDraftRequest(
          id: 'mk_cor',
          family: BlouseFamily.corsetBustier,
          measurements: size36,
        ),
      );
      expect(
        const MarkingEngine()
            .generate(corset)
            .pieceById('corset_cf')!
            .steps
            .first
            .stableId,
        'corset_cf:v3:corset_mark',
      );

      final sp = engine.draftBlouse(
        BlouseDraftRequest(
          id: 'mk_sp',
          family: BlouseFamily.shoulderPrincess,
          measurements: size36,
        ),
      );
      expect(
        const MarkingEngine()
            .generate(sp)
            .pieceById('shoulder_princess_center')!
            .steps
            .first
            .stableId,
        'shoulder_princess_center:v3:panel_outline',
      );
    });
  });
}
