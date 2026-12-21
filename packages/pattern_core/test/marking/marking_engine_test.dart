import 'package:pattern_core/pattern_core.dart';
import 'package:test/test.dart';

void main() {
  const draftEngine = DraftingEngine();
  const markEngine = MarkingEngine();

  group('MarkingEngine v2 stress & accuracy audit', () {
    test(
      'keeps optimal 18-24 step sweet spot across all 5 blouse families',
      () {
        final expected = <({BlouseFamily f, bool p, int total})>[
          (f: BlouseFamily.threeDart, p: false, total: 18),
          (f: BlouseFamily.threeDart, p: true, total: 21),
          (f: BlouseFamily.fourDart, p: false, total: 18),
          (f: BlouseFamily.fourDart, p: true, total: 21),
          (f: BlouseFamily.princess, p: false, total: 21),
          (f: BlouseFamily.princess, p: true, total: 24),
          (f: BlouseFamily.katori, p: true, total: 24),
          (f: BlouseFamily.sabyasachi, p: true, total: 24),
        ];

        for (final c in expected) {
          final doc = draftEngine.draftBlouse(
            BlouseDraftRequest(
              id: '${c.f.name}-${c.p}',
              family: c.f,
              hasPatti: c.p,
              measurements: standardBlouseMeasurementsForSize(36),
            ),
          );
          final plan = markEngine.generate(doc);
          expect(
            plan.allSteps.length,
            c.total,
            reason: 'Step count mismatch on ${c.f.name} patti=${c.p}',
          );
        }
      },
    );

    test(
      'Back Part Step 1 center line NEVER extends above neckBottomY (fixes screenshot bug)',
      () {
        for (final opening in BlouseOpening.values) {
          for (final sz in [28, 36, 46]) {
            final doc = draftEngine.draftBlouse(
              BlouseDraftRequest(
                id: 'back-edge-${opening.code}-$sz',
                opening: opening,
                measurements: standardBlouseMeasurementsForSize(sz),
              ),
            );
            final back = doc.pieceById('back')!;
            final an = extractBodiceAnatomy(back);
            final plan = markEngine.generate(doc).pieceById('back')!;
            final step1 = plan.steps.first;
            final centerSeg = step1.primitives
                .whereType<MarkingSegmentPrimitive>()
                .first;

            expect(
              centerSeg.to.y,
              lessThanOrEqualTo(an.centerNeckBottom.y + 0.01),
              reason:
                  'Center back line overshot neck bottom on ${opening.code}/sz$sz',
            );
          }
        }
      },
    );

    test(
      'all 14 neck styles emit finite curve dots & 45° diagonal with accurate plot coverage',
      () {
        for (final neck in BasicNeckStyle.values) {
          final doc = draftEngine.draftBlouse(
            BlouseDraftRequest(
              id: 'neck-${neck.name}',
              backNeckStyle: neck,
              frontNeckStyle: neck,
              measurements: standardBlouseMeasurementsForSize(38),
            ),
          );
          final plan = markEngine.generate(
            doc,
            precision: MarkingPrecision.high,
          );
          final backNeckStep = plan
              .pieceById('back')!
              .steps
              .firstWhere((s) => s.stableId == 'back:v2:neck_curve');
          final backAn = extractBodiceAnatomy(doc.pieceById('back')!);
          final backPoly = flattenSegments(backAn.neckSegments);

          expect(backNeckStep.curvePoints, isNotEmpty, reason: neck.name);
          for (final dot in backNeckStep.curvePoints) {
            expect(dot.position.isFinite, isTrue);
            expect(dot.alongDistanceMm.isFinite, isTrue);
            expect(dot.offsetDistanceMm.isFinite, isTrue);
          }
          if (backNeckStep.diagonalGuide case final diag?) {
            expect(diag.distanceMm.isFinite, isTrue);
            expect(diag.distanceMm, greaterThan(0));
          }
          final err = maxCurvePlotErrorMm(backPoly, backNeckStep.curvePoints);
          expect(
            err,
            lessThanOrEqualTo(6.0),
            reason:
                'Excessive plot deviation (${err.toStringAsFixed(2)}mm) on neck ${neck.name}',
          );
        }
      },
    );

    test(
      'all 380 canonical drafts emit unique stableIds, finite dots, and valid progressive build-up',
      () {
        for (final family in BlouseFamily.values) {
          for (final opening in BlouseOpening.values) {
            for (final hasPatti in [false, true]) {
              for (var size = 28; size <= 46; size++) {
                final ctx = '${family.name}/${opening.code}/$hasPatti/sz$size';
                final doc = draftEngine.draftBlouse(
                  BlouseDraftRequest(
                    id: ctx,
                    family: family,
                    opening: opening,
                    hasPatti: hasPatti,
                    measurements: standardBlouseMeasurementsForSize(size),
                  ),
                );
                final plan = markEngine.generate(doc);
                final seenKeys = <String>{};
                for (final pp in plan.pieces) {
                  expect(
                    pp.steps,
                    isNotEmpty,
                    reason: 'Empty steps on $ctx/${pp.pieceId}',
                  );
                  expect(pp.verifyChecks, isNotEmpty);
                  for (var i = 0; i < pp.steps.length; i++) {
                    final s = pp.steps[i];
                    expect(s.stepNumber, i + 1);
                    expect(
                      seenKeys.add(s.key),
                      isTrue,
                      reason: 'Duplicate stableId ${s.key} on $ctx',
                    );
                    for (final dot in s.curvePoints) {
                      expect(dot.position.isFinite, isTrue);
                      expect(dot.alongDistanceMm.isFinite, isTrue);
                      expect(dot.offsetDistanceMm.isFinite, isTrue);
                    }
                  }
                }
              }
            }
          }
        }
      },
    );

    test(
      'all 10 sleeve styles accurately distinguish flared hem from bicep',
      () {
        for (final style in BasicSleeveStyle.values) {
          final doc = draftEngine.draftBlouse(
            BlouseDraftRequest(
              id: 'slv-${style.name}',
              sleeveStyle: style,
              measurements: standardBlouseMeasurementsForSize(38),
            ),
          );
          final slv = markEngine.generate(doc).pieceById('sleeve');
          if (slv == null) continue;
          expect(slv.steps, hasLength(5));
          final hemStep = slv.steps[1];
          if (style == BasicSleeveStyle.bell ||
              style == BasicSleeveStyle.angel ||
              style == BasicSleeveStyle.bishop) {
            expect(
              hemStep.title,
              contains('Flared Hem'),
              reason: '${style.name} should label hem as Flared Hem',
            );
          }
          final capStep = slv.steps[2];
          expect(capStep.curvePoints.any((d) => d.tag.startsWith('F')), isTrue);
          expect(capStep.curvePoints.any((d) => d.tag.startsWith('B')), isTrue);
        }
      },
    );

    test(
      'in <-> cm switch preserves stableIds while updating formatted units',
      () {
        final doc = draftEngine.draftBlouse(
          BlouseDraftRequest(
            id: 'unit-check',
            measurements: standardBlouseMeasurementsForSize(36),
          ),
        );
        final planIn = markEngine.generate(doc, unit: DisplayUnit.inches);
        final planCm = markEngine.generate(doc, unit: DisplayUnit.centimeters);
        final keysIn = planIn.allSteps.map((s) => s.key).toList();
        final keysCm = planCm.allSteps.map((s) => s.key).toList();
        expect(keysIn, equals(keysCm));
        expect(planIn.allSteps.first.instruction, contains(' in'));
        expect(planCm.allSteps.first.instruction, contains(' cm'));
      },
    );
  });
}
