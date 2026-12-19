import 'package:pattern_core/pattern_core.dart';
import 'package:test/test.dart';

void main() {
  group('validateBlouseMeasurements', () {
    List<PatternDiagnostic> size40({
      double? backNeckIn,
      double? centerChestIn,
      double? upperChestIn,
      double? waistIn,
      MeasureSource source = MeasureSource.body,
    }) => validateBlouseMeasurements(
      lengthMm: inchToMm(15),
      upperChestMm: inchToMm(upperChestIn ?? 40),
      centerChestMm: inchToMm(centerChestIn ?? 40),
      waistMm: inchToMm(waistIn ?? 34),
      fullShoulderMm: inchToMm(15.5),
      strapWidthMm: inchToMm(2.5),
      frontNeckDepthMm: inchToMm(7),
      backNeckDepthMm: inchToMm(backNeckIn ?? 10),
      frontDartPointMm: inchToMm(10),
      armholeRoundMm: inchToMm(18),
      sleeveLengthMm: inchToMm(7),
      sleeveRoundMm: inchToMm(12.5),
      middleHandRoundMm: inchToMm(13.5),
      source: source,
    );

    test('accepts standard Size 40 with deep-back info reminder only', () {
      final diags = size40();
      expect(
        diags.where((d) => d.severity == DiagnosticSeverity.error),
        isEmpty,
      );
      expect(
        diags.where((d) => d.severity == DiagnosticSeverity.warning),
        isEmpty,
      );
      expect(diags.any((d) => d.code == 'DEEP_BACK_HARDWARE_TIP'), isTrue);
    });

    test('blocks impossible back neck >= blouse length', () {
      final diags = size40(backNeckIn: 16);
      expect(diags.any((d) => d.code == 'BACK_NECK_EXCEEDS_LENGTH'), isTrue);
    });

    test('warns on heavy bust cup delta and waist > chest', () {
      final diags = size40(upperChestIn: 36, centerChestIn: 40, waistIn: 41);
      expect(diags.any((d) => d.code == 'HEAVY_BUST_CUP_DELTA'), isTrue);
      expect(diags.any((d) => d.code == 'WAIST_GREATER_THAN_CHEST'), isTrue);
    });

    test('adds stitched source notice when copying old blouse', () {
      final diags = size40(source: MeasureSource.stitchedGarment);
      expect(diags.any((d) => d.code == 'STITCHED_SOURCE_NO_EASE'), isTrue);
    });
  });

  group('validatePatternDocument & ASTM layers', () {
    test('exposes official ASTM D6673 layer numbers', () {
      expect(PatternLayer.cut.astmLayer, 1);
      expect(PatternLayer.notch.astmLayer, 4);
      expect(PatternLayer.grain.astmLayer, 7);
      expect(PatternLayer.internal.astmLayer, 8);
      expect(PatternLayer.cutout.astmLayer, 11);
      expect(PatternLayer.drill.astmLayer, 13);
      expect(PatternLayer.stitch.astmLayer, 14);
    });

    test('accepts closed valid rectangle piece', () {
      final piece = PatternPiece(
        id: 'back',
        name: 'Back Part',
        cutContour: ContourPath.fromPoints(const [
          Vec2(0, 0),
          Vec2(300, 0),
          Vec2(300, 400),
          Vec2(0, 400),
        ], isClosed: true),
      );
      final doc = PatternDocument(
        id: 'd1',
        title: 'Test',
        garmentCategory: 'blouse',
        templateId: 'blouse.3dart.bo.wp',
        formulaVersion: '1.0.0',
        pieces: [piece],
      );
      expect(validatePatternDocument(doc), isEmpty);
    });

    test('rejects open cut contour (Gen 1 reference bug)', () {
      final openPiece = PatternPiece(
        id: 'front_open_bug',
        name: 'Front Broken',
        cutContour: ContourPath.fromPoints(const [
          Vec2(0, 0),
          Vec2(300, 0),
          Vec2(300, 400),
          Vec2(0, 400),
        ], isClosed: false),
      );
      final diags = validatePatternPiece(openPiece);
      expect(diags.any((d) => d.code == 'OPEN_CUT_CONTOUR'), isTrue);
    });

    test('rejects self-intersecting cut contour', () {
      final bad = PatternPiece(
        id: 'bowtie',
        name: 'Bowtie',
        cutContour: ContourPath.fromPoints(const [
          Vec2(0, 0),
          Vec2(200, 200),
          Vec2(200, 0),
          Vec2(0, 200),
        ], isClosed: true),
      );
      final diags = validatePatternPiece(bad);
      expect(diags.any((d) => d.code == 'SELF_INTERSECTING_CUT'), isTrue);
    });

    test('checkSeamMatch flags armhole vs sleeve cap mismatch', () {
      expect(
        checkSeamMatch(
          pairName: 'Armhole vs Cap',
          lengthAMm: inchToMm(18.0),
          lengthBMm: inchToMm(18.6),
          minEaseMm: inchToMm(0.25),
          maxEaseMm: inchToMm(1.0),
        ),
        isNull,
      );
      expect(
        checkSeamMatch(
          pairName: 'Armhole vs Cap',
          lengthAMm: inchToMm(18.0),
          lengthBMm: inchToMm(20.5),
          minEaseMm: inchToMm(0.25),
          maxEaseMm: inchToMm(1.0),
        ),
        isNotNull,
      );
    });
  });
}
