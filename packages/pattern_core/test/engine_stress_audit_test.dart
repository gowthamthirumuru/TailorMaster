import 'dart:math' as math;

import 'package:pattern_core/pattern_core.dart';
import 'package:test/test.dart';

double _minDistToPolygonBoundary(Vec2 pt, List<Vec2> poly) {
  var minDist = double.infinity;
  for (var i = 0; i < poly.length; i++) {
    final a = poly[i];
    final b = poly[(i + 1) % poly.length];
    final ab = b - a;
    final lenSq = ab.x * ab.x + ab.y * ab.y;
    final t = lenSq > 1e-9
        ? (((pt.x - a.x) * ab.x + (pt.y - a.y) * ab.y) / lenSq).clamp(0.0, 1.0)
        : 0.0;
    final proj = Vec2(a.x + ab.x * t, a.y + ab.y * t);
    final d = pt.distanceTo(proj);
    if (d < minDist) minDist = d;
  }
  return minDist;
}

void main() {
  const engine = DraftingEngine();

  group('Final production engine stress audit', () {
    test(
      'all 380 canonical drafts have zero hard errors, zero self-intersections, and stitch inside cut',
      () {
        for (final family in BlouseFamily.values) {
          for (final opening in BlouseOpening.values) {
            for (final hasPatti in [false, true]) {
              for (var size = 28; size <= 46; size++) {
                final ctx =
                    '${family.name}/${opening.code}/${hasPatti ? "WP" : "WOP"}/sz$size';
                final doc = engine.draftBlouse(
                  BlouseDraftRequest(
                    id: ctx,
                    family: family,
                    opening: opening,
                    hasPatti: hasPatti,
                    measurements: standardBlouseMeasurementsForSize(size),
                  ),
                );

                expect(doc.hasErrors, isFalse, reason: 'Hard error on $ctx');
                expect(
                  doc.diagnostics.where(
                    (d) => d.code.startsWith('SELF_INTERSECT'),
                  ),
                  isEmpty,
                  reason: 'Self-intersection warning on $ctx',
                );

                for (final pc in doc.pieces) {
                  expect(
                    pc.stitchContour,
                    isNotNull,
                    reason: 'Missing stitchContour on $ctx/${pc.id}',
                  );
                  expect(
                    pc.cutContour.isGeometricallyClosed(toleranceMm: 0.25),
                    isTrue,
                    reason: 'Open cutContour on $ctx/${pc.id}',
                  );
                  expect(
                    pc.stitchContour!.isGeometricallyClosed(toleranceMm: 0.25),
                    isTrue,
                    reason: 'Open stitchContour on $ctx/${pc.id}',
                  );

                  final cutPts = pc.cutContour.flatten(maxErrorMm: 0.3);
                  final stitchPts = pc.stitchContour!.flatten(maxErrorMm: 0.3);
                  for (final sp in stitchPts) {
                    if (!pointInPolygon(sp, cutPts)) {
                      final d = _minDistToPolygonBoundary(sp, cutPts);
                      expect(
                        d,
                        lessThanOrEqualTo(1.2),
                        reason:
                            'Stitch escapes cut by ${d.toStringAsFixed(2)}mm on $ctx/${pc.id} at $sp',
                      );
                    }
                  }

                  for (final dart in pc.darts) {
                    expect(
                      pointInPolygon(dart.apex, cutPts),
                      isTrue,
                      reason: 'Dart apex outside cut on $ctx/${pc.id}',
                    );
                  }
                }
              }
            }
          }
        }
      },
    );

    test(
      'katori cup & side have zero self-intersections across all 14 neck styles and extreme bust/waist',
      () {
        for (final neck in BasicNeckStyle.values) {
          final doc = engine.draftBlouse(
            BlouseDraftRequest(
              id: 'katori-neck-${neck.name}',
              family: BlouseFamily.katori,
              frontNeckStyle: neck,
              backNeckStyle: neck,
              measurements: standardBlouseMeasurementsForSize(38),
            ),
          );
          expect(doc.hasErrors, isFalse, reason: 'Error on neck ${neck.name}');
          expect(
            doc.diagnostics.where((d) => d.code.startsWith('SELF_INTERSECT')),
            isEmpty,
            reason: 'Self-intersection on katori neck ${neck.name}',
          );
          for (final pc in doc.pieces) {
            final cutPts = pc.cutContour.flatten(maxErrorMm: 0.3);
            for (final sp in pc.stitchContour!.flatten(maxErrorMm: 0.3)) {
              if (!pointInPolygon(sp, cutPts)) {
                expect(
                  _minDistToPolygonBoundary(sp, cutPts),
                  lessThanOrEqualTo(1.2),
                  reason:
                      'Stitch escapes cut on katori/${neck.name}/${pc.id} at $sp',
                );
              }
            }
          }
        }

        final extreme = engine.draftBlouse(
          BlouseDraftRequest(
            id: 'katori-heavy-bust',
            family: BlouseFamily.katori,
            measurements: standardBlouseMeasurementsForSize(36).copyWith(
              upperChestMm: inchToMm(36),
              centerChestMm: inchToMm(46),
              waistMm: inchToMm(28),
            ),
            customization: const BlouseCustomization(
              paddedCups: true,
              cutGrain: GrainType.crossBias45,
              pattiHookSideHeightMm: 38.1,
              pattiStitchSideHeightMm: 12.7,
            ),
          ),
        );
        expect(
          extreme.diagnostics.where((d) => d.code.startsWith('SELF_INTERSECT')),
          isEmpty,
        );
        for (final pc in extreme.pieces) {
          final cutPts = pc.cutContour.flatten(maxErrorMm: 0.3);
          for (final sp in pc.stitchContour!.flatten(maxErrorMm: 0.3)) {
            if (!pointInPolygon(sp, cutPts)) {
              expect(
                _minDistToPolygonBoundary(sp, cutPts),
                lessThanOrEqualTo(1.2),
                reason: 'Stitch escapes cut on extreme katori/${pc.id} at $sp',
              );
            }
          }
        }
      },
    );

    test(
      'puff sleeve gathers stay inside tolerance on all 5 blouse families',
      () {
        for (final family in BlouseFamily.values) {
          for (final sz in [28, 38, 46]) {
            final doc = engine.draftBlouse(
              BlouseDraftRequest(
                id: 'puff-${family.name}-$sz',
                family: family,
                sleeveStyle: BasicSleeveStyle.puff,
                measurements: standardBlouseMeasurementsForSize(sz),
              ),
            );
            expect(
              doc.diagnostics.where(
                (d) =>
                    d.code == 'SEAM_LENGTH_MISMATCH' &&
                    (d.field ?? '').contains('Sleeve Cap'),
              ),
              isEmpty,
              reason: 'Unexpected puff sleeve warning on ${family.name}/sz$sz',
            );
          }
        }
      },
    );

    test(
      'zero side seam allowance keeps sleeve and front stitch inside cut',
      () {
        final doc = engine.draftBlouse(
          BlouseDraftRequest(
            id: 'zero-sa-check',
            family: BlouseFamily.fourDart,
            measurements: standardBlouseMeasurementsForSize(
              36,
            ).copyWith(source: MeasureSource.stitchedGarment),
            customization: const BlouseCustomization(
              sideSeamMm: 0.0,
              includeFrontSeamAllowance: false,
              includeBackSeamAllowance: false,
            ),
          ),
        );
        for (final pc in doc.pieces) {
          final cutPts = pc.cutContour.flatten(maxErrorMm: 0.3);
          for (final sp in pc.stitchContour!.flatten(maxErrorMm: 0.3)) {
            if (!pointInPolygon(sp, cutPts)) {
              expect(
                _minDistToPolygonBoundary(sp, cutPts),
                lessThanOrEqualTo(1.2),
                reason: 'Zero-SA stitch escapes cut on ${pc.id} at $sp',
              );
            }
          }
        }
      },
    );

    test('back vs front+patti side seam lengths match across all 5 families', () {
      for (final family in BlouseFamily.values) {
        if (family == BlouseFamily.halterCholi ||
            family == BlouseFamily.corsetBustier ||
            family == BlouseFamily.angrakhaWrap) {
          // Dedicated multi-panel/wrap/back-wing families are verified in
          // catalog_195_stress_test.dart with family-specific seam invariants.
          continue;
        }
        final doc = engine.draftBlouse(
          BlouseDraftRequest(
            id: 'sideseam-${family.name}',
            family: family,
            opening: BlouseOpening.frontOpen,
            hasPatti: true,
            measurements: standardBlouseMeasurementsForSize(36),
          ),
        );
        final back = doc.pieceById('back')!;
        final backSide = back.stitchContour!.segments
            .whereType<LineSegment>()
            .where(
              (s) => (s.start.x - s.end.x).abs() < 60 && s.start.y > s.end.y,
            )
            .fold<double>(0.0, (m, s) => math.max(m, s.arcLength()));
        final front = doc.pieceById('front') ??
            doc.pieceById('princess_side') ??
            doc.pieceById('shoulder_princess_side') ??
            doc.pieceById('sabya_side') ??
            doc.pieceById('katori_side')!;
        final frontSide = front.stitchContour!.segments
            .whereType<LineSegment>()
            .where(
              (s) => (s.start.x - s.end.x).abs() < 60 && s.start.y > s.end.y,
            )
            .fold<double>(0.0, (m, s) => math.max(m, s.arcLength()));
        final hasBelt =
            doc.pieceById('cross_patti') != null ||
            doc.pieceById('sabya_belt') != null;
        final pattiNet = !hasBelt
            ? 0.0
            : computePattiNetSideHeightMm(
                customization: family == BlouseFamily.madrasiBelt
                    ? BlouseCustomization(
                        pattiHookSideHeightMm: inchToMm(4.5),
                        pattiStitchSideHeightMm: inchToMm(1.25),
                      )
                    : const BlouseCustomization(),
                overrideHookSideHeightMm: (family == BlouseFamily.sabyasachi ||
                        family == BlouseFamily.asymmetricPleatedSabyasachi)
                    ? inchToMm(4.25)
                    : null,
              );
        // Sewn front side length accounts for any closed side-seam dart intake
        // added to the uncut side contour (e.g., 4-Dart 4th side-seam dart).
        final extraSideDartIntake =
            doc.computedMetricsMm['extraSideDartIntake'] ?? 0.0;
        final sewnFrontSide = frontSide - extraSideDartIntake;
        expect(
          (backSide - (sewnFrontSide + pattiNet)).abs(),
          lessThanOrEqualTo(2.5),
          reason:
              'Side seam mismatch on ${family.name}: back=$backSide front=$frontSide dartIntake=$extraSideDartIntake patti=$pattiNet',
        );
      }
    });

    test('back-open cross patti is explicitly marked cut on fold', () {
      final doc = engine.draftBlouse(
        BlouseDraftRequest(
          id: 'bo-patti-fold',
          family: BlouseFamily.threeDart,
          opening: BlouseOpening.backOpen,
          hasPatti: true,
          measurements: standardBlouseMeasurementsForSize(36),
        ),
      );
      final patti = doc.pieceById('cross_patti')!;
      expect(patti.isCutOnFold, isTrue);
      expect(patti.isMirroredPair, isFalse);
      expect(patti.foldEdges, isNotEmpty);
    });
  });
}
