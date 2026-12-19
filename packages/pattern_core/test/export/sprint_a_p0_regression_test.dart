import 'dart:math' as math;

import 'package:pattern_core/pattern_core.dart';
import 'package:test/test.dart';

void main() {
  const engine = DraftingEngine();

  group('Sprint A P0 regressions (pattern_core)', () {
    test(
      'P0-01: fabric_nester expands cut quantities and unfolded fold pieces',
      () {
        final doc = engine.draftBlouse(
          BlouseDraftRequest(
            id: 'nest-40-bo',
            family: BlouseFamily.threeDart,
            opening: BlouseOpening.backOpen,
            hasPatti: true,
            measurements: standardBlouseMeasurementsForSize(40),
          ),
        );
        final layout36 = nestPatternForRoll(
          doc,
          rollWidthMm: FabricRollWidth.cloth36In.widthMm,
        );
        final layout44 = nestPatternForRoll(
          doc,
          rollWidthMm: FabricRollWidth.cloth44In.widthMm,
        );

        // 2 backs + 1 unfolded front + 2 cross pattis + 2 sleeves = 7 cut copies
        expect(layout36.placed, hasLength(7));
        expect(layout36.placed.any((p) => p.isUnfoldedOnFold), isTrue);
        expect(layout36.estimatedMainMeters, greaterThanOrEqualTo(1.10));
        expect(layout44.estimatedMainMeters, greaterThanOrEqualTo(0.95));
        expect(layout44.hasOverflow, isFalse);
      },
    );

    test('P0-02: fabric_nester flags pieces wider than roll width', () {
      final doc = engine.draftBlouse(
        BlouseDraftRequest(
          id: 'bell-46',
          sleeveStyle: BasicSleeveStyle.bell,
          measurements: standardBlouseMeasurementsForSize(46),
        ),
      );
      final layout24 = nestPatternForRoll(
        doc,
        rollWidthMm: FabricRollWidth.roll24In.widthMm,
      );
      expect(layout24.hasOverflow, isTrue);
      expect(layout24.overflowingPieceIds, contains('sleeve'));
    });

    test('P0-03: formerly crashing clamp edge cases never throw', () {
      final cases = [
        // blouse_helpers.dart shoulder clamp
        BlouseDraftRequest(
          id: 'c1',
          measurements: standardBlouseMeasurementsForSize(28).copyWith(
            upperChestMm: inchToMm(28),
            fullShoulderMm: inchToMm(11.5),
            strapWidthMm: inchToMm(3.5),
          ),
        ),
        // three_dart_blouse.dart patti stitchDip clamp (3-Dart & 4-Dart)
        BlouseDraftRequest(
          id: 'c2',
          family: BlouseFamily.threeDart,
          measurements: standardBlouseMeasurementsForSize(36),
          customization: const BlouseCustomization(
            pattiHookSideHeightMm: 10,
            pattiStitchSideHeightMm: 40,
          ),
        ),
        BlouseDraftRequest(
          id: 'c3',
          family: BlouseFamily.fourDart,
          measurements: standardBlouseMeasurementsForSize(36),
          customization: const BlouseCustomization(
            pattiHookSideHeightMm: 10,
            pattiStitchSideHeightMm: 40,
          ),
        ),
        // three_dart_blouse.dart apexY clamp
        BlouseDraftRequest(
          id: 'c4',
          measurements: standardBlouseMeasurementsForSize(36),
          customization: BlouseCustomization(middleDartHeightMm: inchToMm(3.5)),
        ),
        // katori_blouse.dart cradleInnerX clamp
        BlouseDraftRequest(
          id: 'c5',
          family: BlouseFamily.katori,
          measurements: standardBlouseMeasurementsForSize(38).copyWith(
            upperChestMm: inchToMm(40),
            centerChestMm: inchToMm(26),
            strapWidthMm: inchToMm(1.0),
          ),
        ),
      ];

      for (final req in cases) {
        final doc = engine.draftBlouse(req);
        expect(doc.pieces, isNotEmpty, reason: 'Failed case ${req.id}');
        for (final p in doc.pieces) {
          expect(
            p.cutContour.isFinite,
            isTrue,
            reason: 'NaN in ${req.id}/${p.id}',
          );
        }
      }
    });

    test(
      'P0-04: Katori cup matches cradle arc length exactly and dart legs sit on y=0',
      () {
        for (final size in [28, 36, 40, 46]) {
          final doc = engine.draftBlouse(
            BlouseDraftRequest(
              id: 'katori-$size',
              family: BlouseFamily.katori,
              measurements: standardBlouseMeasurementsForSize(size),
            ),
          );
          expect(doc.computedMetricsMm['katoriSeamDiff'], closeTo(0.0, 0.01));
          expect(
            doc.computedMetricsMm['katoriBottomVsPattiDiff']!,
            lessThan(19.0),
            reason: 'Katori bottom vs patti too far off on size $size',
          );
          final cup = doc.pieceById('katori_cup')!;
          final cupBox = cup.boundingBox();
          final dart = cup.darts.single;
          expect(dart.legStart.y, closeTo(cupBox.minY, 0.05));
          expect(dart.legEnd.y, closeTo(cupBox.minY, 0.05));
        }
      },
    );

    test(
      'P0-05: Sabyasachi bodice + belt matches blouse length without +4" bloat',
      () {
        final doc = engine.draftBlouse(
          BlouseDraftRequest(
            id: 'sabya-40',
            family: BlouseFamily.sabyasachi,
            measurements: standardBlouseMeasurementsForSize(40),
          ),
        );
        final sabyaCenter = doc.pieceById('sabya_center')!;
        final sabyaBelt = doc.pieceById('sabya_belt')!;
        // Size 40 length = 15.0"; upper bodice + belt net should stay close (~15"–17.5").
        final combinedIn =
            mmToInch(sabyaCenter.boundingBox().height) +
            mmToInch(sabyaBelt.boundingBox().width) -
            1.0; // approx seam allowances
        expect(combinedIn, lessThan(18.0));
        expect(sabyaCenter.cutContour.id, 'sabya_center_cut');
        expect(doc.pieceById('sabya_side')!.cutContour.id, 'sabya_side_cut');

        // Honors custom pattiHookSideHeightMm
        final customDoc = engine.draftBlouse(
          BlouseDraftRequest(
            id: 'sabya-custom',
            family: BlouseFamily.sabyasachi,
            measurements: standardBlouseMeasurementsForSize(40),
            customization: BlouseCustomization(
              pattiHookSideHeightMm: inchToMm(3.0),
            ),
          ),
        );
        expect(
          mmToInch(customDoc.pieceById('sabya_belt')!.boundingBox().width),
          closeTo(3.0, 0.05),
        );
      },
    );

    test(
      'P0-06: 4-Dart side dart legs lie strictly on the slanted side seam segment',
      () {
        for (final hasPatti in [true, false]) {
          final doc = engine.draftBlouse(
            BlouseDraftRequest(
              id: '4dart-wp-$hasPatti',
              family: BlouseFamily.fourDart,
              hasPatti: hasPatti,
              measurements: standardBlouseMeasurementsForSize(40),
            ),
          );
          final front = doc.pieceById('front')!;
          final sideDart = front.darts.firstWhere(
            (d) => d.id == 'front_side_dart',
          );

          // Find rightmost descending side-seam LineSegment
          LineSegment? sideSeg;
          var bestMidX = double.negativeInfinity;
          for (final seg
              in front.cutContour.segments.whereType<LineSegment>()) {
            if ((seg.end.y - seg.start.y).abs() < inchToMm(2.0)) continue;
            final midX = 0.5 * (seg.start.x + seg.end.x);
            if (midX > bestMidX) {
              bestMidX = midX;
              sideSeg = seg;
            }
          }
          expect(sideSeg, isNotNull);

          double distToLine(Vec2 pt, Vec2 a, Vec2 b) {
            final ab = b - a;
            final len = math.max(1e-9, ab.length);
            return ((pt.x - a.x) * ab.y - (pt.y - a.y) * ab.x).abs() / len;
          }

          expect(
            distToLine(sideDart.legStart, sideSeg!.start, sideSeg.end),
            lessThan(0.05),
          );
          expect(
            distToLine(sideDart.legEnd, sideSeg.start, sideSeg.end),
            lessThan(0.05),
          );
        }
      },
    );
  });
}
