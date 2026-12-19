import 'package:pattern_core/pattern_core.dart';
import 'package:test/test.dart';

void main() {
  group('planPdfTiles', () {
    const engine = DraftingEngine();

    test('computes exact A4 dimensions in PDF points (595.28 x 841.89)', () {
      expect(PdfPaperSize.a4.shortSidePt, closeTo(595.28, 0.02));
      expect(PdfPaperSize.a4.longSidePt, closeTo(841.89, 0.02));
    });

    test('auto orientation picks minimum printed pages for Size 40 BO WP', () {
      final doc = engine.draftBlouse(
        BlouseDraftRequest(
          id: 't40',
          measurements: standardBlouseMeasurementsForSize(40),
        ),
      );
      final autoPlan = planPdfTiles(doc);
      final portraitPlan = planPdfTiles(
        doc,
        config: const PdfTilePlanConfig(orientation: PdfOrientation.portrait),
      );
      final landscapePlan = planPdfTiles(
        doc,
        config: const PdfTilePlanConfig(orientation: PdfOrientation.landscape),
      );

      expect(autoPlan.printedTiles, isNotEmpty);
      expect(
        autoPlan.printedTiles.length,
        lessThanOrEqualTo(portraitPlan.printedTiles.length),
      );
      expect(
        autoPlan.printedTiles.length,
        lessThanOrEqualTo(landscapePlan.printedTiles.length),
      );

      // Every printed tile gets sequential printIndex 1..N.
      for (var i = 0; i < autoPlan.printedTiles.length; i++) {
        expect(autoPlan.printedTiles[i].printIndex, i + 1);
      }
    });

    test('suppressBlankTiles skips empty gap tiles while keeping geometry', () {
      // Two small distant rectangles guarantee blank gap tiles between them.
      final p1 = PatternPiece(
        id: 'p1',
        name: 'Piece 1',
        cutQuantity: 1,
        cutContour: ContourPath.fromPoints(const [
          Vec2(0, 0),
          Vec2(100, 0),
          Vec2(100, 100),
          Vec2(0, 100),
        ], isClosed: true),
      );
      final p2 = PatternPiece(
        id: 'p2',
        name: 'Piece 2',
        cutQuantity: 1,
        cutContour: ContourPath.fromPoints(const [
          Vec2(600, 500),
          Vec2(700, 500),
          Vec2(700, 600),
          Vec2(600, 600),
        ], isClosed: true),
      );
      final doc = PatternDocument(
        id: 'gap-test',
        title: 'Gap Test',
        garmentCategory: 'blouse',
        templateId: 'test',
        formulaVersion: '1.0.0',
        pieces: [p1, p2],
      );

      final suppressed = planPdfTiles(
        doc,
        config: const PdfTilePlanConfig(
          paperSize: PdfPaperSize.a4,
          orientation: PdfOrientation.portrait,
          suppressBlankTiles: true,
        ),
      );
      final unsuppressed = planPdfTiles(
        doc,
        config: const PdfTilePlanConfig(
          paperSize: PdfPaperSize.a4,
          orientation: PdfOrientation.portrait,
          suppressBlankTiles: false,
        ),
      );

      expect(suppressed.suppressedBlankCount, greaterThan(0));
      expect(
        suppressed.printedTiles.length,
        lessThan(unsuppressed.printedTiles.length),
      );
      expect(suppressed.printedTiles.length, greaterThanOrEqualTo(2));
      for (final tile in suppressed.printedTiles) {
        final hitsPiece = doc.pieces.any((p) {
          final b = p.boundingBox();
          return b.maxX >= tile.worldBounds.minX &&
              b.minX <= tile.worldBounds.maxX &&
              b.maxY >= tile.worldBounds.minY &&
              b.minY <= tile.worldBounds.maxY;
        });
        expect(
          hitsPiece,
          isTrue,
          reason: 'Printed tile ${tile.label} is empty',
        );
      }
    });

    test('A3 requires fewer or equal sheets than A4 for Size 40', () {
      final doc = engine.draftBlouse(
        BlouseDraftRequest(
          id: 'a3-vs-a4',
          measurements: standardBlouseMeasurementsForSize(40),
        ),
      );
      final a4 = planPdfTiles(
        doc,
        config: const PdfTilePlanConfig(paperSize: PdfPaperSize.a4),
      );
      final a3 = planPdfTiles(
        doc,
        config: const PdfTilePlanConfig(paperSize: PdfPaperSize.a3),
      );

      expect(a3.printedTiles.length, lessThanOrEqualTo(a4.printedTiles.length));
    });
  });
}
