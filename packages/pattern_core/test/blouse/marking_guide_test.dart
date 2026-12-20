import 'package:pattern_core/pattern_core.dart';
import 'package:test/test.dart';

void main() {
  group('generateMarkingSteps', () {
    const engine = DraftingEngine();

    BlouseDraftRequest size40Request({
      BlouseOpening opening = BlouseOpening.backOpen,
      bool hasPatti = true,
      bool isBias = false,
      double backNeckDepthMm = 241.3,
    }) {
      final base = standardBlouseMeasurementsForSize(40);
      return BlouseDraftRequest(
        id: 'test-40',
        title: 'Size 40 Test',
        measurements: base.copyWith(backNeckDepthMm: backNeckDepthMm),
        opening: opening,
        hasPatti: hasPatti,
        customization: BlouseCustomization(
          cutGrain: isBias ? GrainType.crossBias45 : GrainType.straight,
        ),
      );
    }

    test('emits ordered chalk-marking steps for all 4 BO WP pieces', () {
      final doc = engine.draftBlouse(size40Request());
      final stepsIn = generateMarkingSteps(doc, unit: DisplayUnit.inches);
      final stepsCm = generateMarkingSteps(doc, unit: DisplayUnit.centimeters);

      for (final pieceId in ['back', 'front', 'cross_patti', 'sleeve']) {
        final pieceSteps = markingStepsForPiece(stepsIn, pieceId);
        expect(pieceSteps, isNotEmpty, reason: 'Missing steps for $pieceId');
        for (var i = 0; i < pieceSteps.length; i++) {
          expect(pieceSteps[i].stepNumber, i + 1);
        }
      }

      // Check inches vs centimeters formatting differs in instructions.
      final backLenIn = markingStepsForPiece(stepsIn, 'back').first.instruction;
      final backLenCm = markingStepsForPiece(stepsCm, 'back').first.instruction;
      expect(backLenIn, contains(' in'));
      expect(backLenCm, contains(' cm'));
    });

    test('includes 45° BIAS tip when front piece is cut on cross bias', () {
      final doc = engine.draftBlouse(size40Request(isBias: true));
      final frontSteps = markingStepsForPiece(
        generateMarkingSteps(doc),
        'front',
      );

      expect(frontSteps.first.title, contains('45°'));
      expect(frontSteps.first.tip, contains('Staystitch'));
    });

    test('includes deep-back shoulder reduction tip on deep neck drafts', () {
      final doc = engine.draftBlouse(size40Request(backNeckDepthMm: 254.0));
      final backSteps = markingStepsForPiece(generateMarkingSteps(doc), 'back');
      final shoulderStep = backSteps[2];

      expect(shoulderStep.tip, contains('Reduced by'));
    });

    test('exposes complete 9-step easy stitching checklist', () {
      expect(kEasyStitchingChecklist, hasLength(9));
      expect(kEasyStitchingChecklist.first.title, contains('Staystitch'));
      expect(kEasyStitchingChecklist.last.title, contains('Hook & Eye'));
    });

    test('omits cross_patti steps when drafted without patti', () {
      final doc = engine.draftBlouse(size40Request(hasPatti: false));
      final steps = generateMarkingSteps(doc);
      expect(markingStepsForPiece(steps, 'cross_patti'), isEmpty);
      expect(markingStepsForPiece(steps, 'front'), isNotEmpty);
    });
  });
}
