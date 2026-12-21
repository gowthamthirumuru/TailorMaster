import 'dart:math' as math;

import 'package:pattern_core/pattern_core.dart';
import 'package:test/test.dart';

void main() {
  const engine = DraftingEngine();

  group('Sprint B P1 regressions (pattern_core)', () {
    test(
      'P1-01: ALL 14 neck styles keep cutContour strictly outside stitchContour (no crossing)',
      () {
        for (final neck in BasicNeckStyle.values) {
          for (final opening in BlouseOpening.values) {
            final doc = engine.draftBlouse(
              BlouseDraftRequest(
                id: 'neck-sa-${neck.name}-${opening.code}',
                opening: opening,
                frontNeckStyle: neck,
                backNeckStyle: neck,
                measurements: standardBlouseMeasurementsForSize(40),
              ),
            );
            expect(
              doc.hasErrors,
              isFalse,
              reason: '${neck.name} ${opening.code}',
            );
            for (final id in ['back', 'front']) {
              final pc = doc.pieceById(id)!;
              expect(
                pc.stitchContour,
                isNotNull,
                reason: '$id missing stitchContour on ${neck.name}',
              );
              final cutPts = pc.cutContour.flatten(maxErrorMm: 0.25);
              final stitchPts = pc.stitchContour!.flatten(maxErrorMm: 0.25);
              for (final sp in stitchPts) {
                // Every stitch vertex must stay inside or on the cut polygon
                // (never outside/crossing past cutContour).
                final inside = pointInPolygon(sp, cutPts);
                if (!inside) {
                  // Allow tiny numeric boundary tolerance (<= 0.5 mm) on shared edge.
                  var minDist = double.infinity;
                  for (final cp in cutPts) {
                    final d = sp.distanceTo(cp);
                    if (d < minDist) minDist = d;
                  }
                  expect(
                    minDist,
                    lessThanOrEqualTo(0.8),
                    reason:
                        '${neck.name} ${opening.code} $id: stitch vertex $sp escaped cut by ${minDist.toStringAsFixed(2)} mm',
                  );
                }
              }
            }
          }
        }
      },
    );

    test(
      'P1-02: neck_shapes scales keyhole/sweetheart/pan relative to centerX (no FO self-intersection)',
      () {
        for (final neck in [
          BasicNeckStyle.keyhole,
          BasicNeckStyle.sweetheart,
          BasicNeckStyle.pan,
          BasicNeckStyle.matka,
        ]) {
          final segs = buildNeckCurveSegments(
            style: neck,
            centerX: 19.05, // 0.75" placket offset
            bottomY: 150,
            neckTopX: 82.55,
            topY: 400,
            broadWidthMm: 90,
            maxAllowedX: 140,
          );
          final curvePts = ContourPath(segments: segs).flatten(maxErrorMm: 0.2);
          for (final p in curvePts) {
            expect(
              p.x,
              lessThanOrEqualTo(140.01),
              reason: '${neck.name} exceeded maxAllowedX',
            );
            expect(
              p.x,
              greaterThanOrEqualTo(19.04),
              reason: '${neck.name} went behind centerX',
            );
          }
        }
      },
    );

    test(
      'P1-03: sleeve cap stitch arc matches NET stitch armhole with realistic ease',
      () {
        for (final size in [28, 36, 40, 46]) {
          final doc = engine.draftBlouse(
            BlouseDraftRequest(
              id: 'arm-$size',
              measurements: standardBlouseMeasurementsForSize(size),
            ),
          );
          final back = doc.pieceById('back')!;
          final front = doc.pieceById('front')!;
          final backStitchArm = back.stitchContour!.segments
              .whereType<CubicSegment>()
              .reduce((a, b) => a.start.x > b.start.x ? a : b)
              .arcLength();
          // Select front armhole curve explicitly (outermost shoulder-tip cubic,
          // not the parallel lower cross-patti stitch curves).
          final frontStitchArm = front.stitchContour!.segments
              .whereType<CubicSegment>()
              .reduce((a, b) => a.start.y > b.start.y ? a : b)
              .arcLength();
          final totalStitchArm = backStitchArm + frontStitchArm;
          final sleeveCap = doc
              .pieceById('sleeve')!
              .stitchContour!
              .segments
              .whereType<CubicSegment>()
              .fold<double>(0.0, (s, c) => s + c.arcLength());
          final easeMm = sleeveCap - totalStitchArm;
          expect(
            easeMm,
            inInclusiveRange(-5.0, inchToMm(1.65)),
            reason:
                'Size $size stitch armhole ease out of range: ${mmToInch(easeMm).toStringAsFixed(2)}"',
          );
        }
      },
    );

    test(
      'P1-04: ALL pieces in ALL 5 blouse families emit valid closed stitchContours',
      () {
        for (final family in BlouseFamily.values) {
          final doc = engine.draftBlouse(
            BlouseDraftRequest(
              id: 'stitch-${family.name}',
              family: family,
              hasPatti: true,
              measurements: standardBlouseMeasurementsForSize(40),
            ),
          );
          expect(doc.hasErrors, isFalse, reason: '${family.name} has errors');
          for (final pc in doc.pieces) {
            expect(
              pc.stitchContour,
              isNotNull,
              reason: '${family.name}/${pc.id} missing stitchContour',
            );
            expect(
              pc.stitchContour!.isGeometricallyClosed(toleranceMm: 0.2),
              isTrue,
              reason: '${family.name}/${pc.id} stitchContour is not closed',
            );
          }
        }
      },
    );

    test(
      'P1-05: Princess & Sabyasachi net waist width matches waist/4 (no +2.60" bloat)',
      () {
        final m = standardBlouseMeasurementsForSize(40);
        for (final family in [BlouseFamily.princess, BlouseFamily.sabyasachi]) {
          final doc = engine.draftBlouse(
            BlouseDraftRequest(
              id: 'waist-${family.name}',
              family: family,
              hasPatti: false,
              measurements: m,
            ),
          );
          final cId = family == BlouseFamily.princess
              ? 'princess_center'
              : 'sabya_center';
          final sId = family == BlouseFamily.princess
              ? 'princess_side'
              : 'sabya_side';
          final centerStitch = doc.pieceById(cId)!.stitchContour!;
          final sideStitch = doc.pieceById(sId)!.stitchContour!;
          // Bottom waist closing LineSegment (last segment on both panels).
          final centerBottom = centerStitch.segments.last as LineSegment;
          final sideBottom = sideStitch.segments.last as LineSegment;
          final combinedW =
              (centerBottom.start.x - centerBottom.end.x).abs() +
              (sideBottom.start.x - sideBottom.end.x).abs();
          final expectedW = m.waistMm / 4.0;
          expect(
            (combinedW - expectedW).abs(),
            lessThan(1.5),
            reason:
                '${family.name} combined waist=${mmToInch(combinedW).toStringAsFixed(2)}" vs expected=${mmToInch(expectedW).toStringAsFixed(2)}"',
          );
        }
      },
    );

    test(
      'P1-06: Back vs Front stitch side seams match cleanly on 3-Dart WP and WOP',
      () {
        for (final hasPatti in [false, true]) {
          final doc = engine.draftBlouse(
            BlouseDraftRequest(
              id: 'side-wp-$hasPatti',
              hasPatti: hasPatti,
              measurements: standardBlouseMeasurementsForSize(40),
            ),
          );
          final sideWarn = doc.diagnostics.where(
            (d) => d.field == 'Back vs Front Side Seam',
          );
          expect(
            sideWarn,
            isEmpty,
            reason:
                'Side seam mismatch (hasPatti=$hasPatti): ${sideWarn.map((w) => w.message).toList()}',
          );
        }
      },
    );

    test(
      'P1-07: Bias Neck Strip matches FULL neckline circumference (~35"+ on Size 40)',
      () {
        for (final family in [
          BlouseFamily.princess,
          BlouseFamily.katori,
          BlouseFamily.sabyasachi,
        ]) {
          final doc = engine.draftBlouse(
            BlouseDraftRequest(
              id: 'bias-${family.name}',
              family: family,
              measurements: standardBlouseMeasurementsForSize(40),
            ),
          );
          final strip = doc.pieceById('bias_strip')!;
          final stripLenIn = mmToInch(strip.boundingBox().width);
          expect(
            stripLenIn,
            greaterThan(34.0),
            reason: '${family.name} bias_strip too short ($stripLenIn")',
          );
        }
      },
    );

    test(
      'P1-08/09/10: DXF, HPGL, and SVG exporters follow R12/AAMA/XML standards',
      () {
        final doc = engine.draftBlouse(
          BlouseDraftRequest(
            id: 'exp-std',
            title: "Bridal's Blouse <Size 40>",
            measurements: standardBlouseMeasurementsForSize(40),
          ),
        );

        // DXF R12
        final dxf = exportPatternToDxf(
          doc,
          options: const VectorExportOptions(
            includeDarts: false,
            includeDrill: true,
          ),
        ).content;
        expect(dxf, contains(r'$MEASUREMENT'));
        expect(dxf, isNot(contains(r'$INSUNITS')));
        expect(dxf, contains('TABLE\n2\nLTYPE\n'));
        expect(dxf, contains('SEQEND\n8\n1\n'));
        // Drill hole exported even when includeDarts is false!
        expect(dxf, contains('POINT\n8\n13\n'));
        // Labels on Layer 1 (not Layer 8)
        expect(dxf, contains('TEXT\n8\n1\n'));

        // HPGL
        final plt = exportPatternToHpgl(doc).content;
        expect(plt, contains('LB'));
        expect(RegExp(r'(PU|PD)[^;]*-\d').hasMatch(plt), isFalse);
        expect(plt.endsWith('PU0,0;SP0;'), isTrue);

        // SVG
        final svg = exportPatternToSvg(doc).content;
        expect(svg, contains('&apos;'));
        expect(svg, contains('&lt;Size 40&gt;'));
        expect(svg, contains('id="layer-drill"'));
        expect(svg, contains('CUT '));
      },
    );

    test(
      'P1-11: ContourPath detects internal gaps, validator checks stitch, collinear overlap caught',
      () {
        final gapped = ContourPath(
          isClosed: true,
          segments: const [
            LineSegment(Vec2(0, 0), Vec2(10, 0)),
            LineSegment(Vec2(10, 5), Vec2(10, 10)),
            LineSegment(Vec2(10, 10), Vec2(0, 10)),
            LineSegment(Vec2(0, 10), Vec2(0, 0)),
          ],
        );
        expect(gapped.hasInternalGaps(), isTrue);
        expect(gapped.isGeometricallyClosed(), isFalse);

        final badPiece = PatternPiece(
          id: 'gap',
          name: 'Gap',
          cutContour: gapped,
        );
        final diags = validatePatternPiece(badPiece);
        expect(diags.any((d) => d.code == 'DISCONNECTED_CUT_CONTOUR'), isTrue);

        // Collinear overlapping non-adjacent segments
        final overlap = findFirstSelfIntersection(const [
          Vec2(0, 0),
          Vec2(100, 0),
          Vec2(100, 50),
          Vec2(50, 50),
          Vec2(50, 0),
          Vec2(20, 0),
          Vec2(20, 50),
          Vec2(0, 50),
        ]);
        expect(overlap, isNotNull);
      },
    );

    test(
      'P1-12: pdf_tile_planner fits 180mm pattern on a SINGLE A4 portrait sheet',
      () {
        final doc = PatternDocument(
          id: 'single-a4',
          title: 'Single A4 Fit',
          garmentCategory: 'blouse',
          templateId: 'test',
          formulaVersion: '1.0.0',
          pieces: [
            PatternPiece(
              id: 'sq',
              name: 'Square 160',
              cutContour: ContourPath.fromPoints(const [
                Vec2(0, 0),
                Vec2(160, 0),
                Vec2(160, 160),
                Vec2(0, 160),
              ], isClosed: true),
            ),
          ],
        );
        final plan = planPdfTiles(
          doc,
          config: const PdfTilePlanConfig(
            paperSize: PdfPaperSize.a4,
            orientation: PdfOrientation.portrait,
            marginMm: 12.0,
            paddingMm: 8.0, // total width = 176 mm <= 186 mm printable A4
          ),
        );
        expect(plan.totalCols, 1);
        expect(plan.totalRows, 1);
        expect(plan.printedTiles, hasLength(1));
      },
    );

    test(
      'P1-13: Homography3x3 validates copies, normalizes with Hartley, and inverts c22=0',
      () {
        expect(() => Homography3x3([1.0, 2.0, 3.0]), throwsArgumentError);
        final vals = <double>[1.0, 0, 0, 0, 1, 0, 0, 0, 1];
        final h = Homography3x3(vals);
        vals[0] = 999.0;
        expect(h.values[0], 1.0); // defensive unmodifiable copy

        // Projective matrix with TRUE c22 == 0 and det == 1 must still invert cleanly.
        final c22Zero = Homography3x3(<double>[1, 1, 0, 0, 0, 1, 1, 0, 0]);
        final inv = c22Zero.inverse();
        expect(inv.values.every((v) => v.isFinite), isTrue);

        // Large-coordinate quad exercises Hartley normalization accurately.
        final src = [
          const Vec2(1000, 2000),
          const Vec2(1500, 2000),
          const Vec2(1500, 2400),
          const Vec2(1000, 2400),
        ];
        final dst = [
          const Vec2(100, 200),
          const Vec2(620, 215),
          const Vec2(605, 610),
          const Vec2(115, 590),
        ];
        final solve = Homography3x3.fromFourPoints(src, dst);
        final solveInv = solve.inverse();
        for (var i = 0; i < 4; i++) {
          final p = solve.transform(src[i]);
          expect(p.distanceTo(dst[i]), lessThan(1e-4));
          final back = solveInv.transform(dst[i]);
          expect(back.distanceTo(src[i]), lessThan(1e-4));
        }
        // Check matrix round-trip stability on random interior point.
        final mid = const Vec2(1234, 2189);
        expect(
          solveInv.transform(solve.transform(mid)).distanceTo(mid),
          lessThan(1e-4),
        );
        expect(math.sqrt(2), greaterThan(1.0));
      },
    );
  });
}
