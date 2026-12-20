import 'dart:math' as math;
import 'dart:typed_data';

import 'package:pattern_core/pattern_core.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Exact conversion constant: 1 mm = 72 / 25.4 PDF points.
const double _kMmToPt = 72.0 / 25.4;

final PdfColor _cutColor = PdfColor.fromInt(0xFF0F172A);
final PdfColor _stitchColor = PdfColor.fromInt(0xFF2F55D4);
final PdfColor _seamTint = PdfColor.fromInt(0x142F55D4);
final PdfColor _foldColor = PdfColor.fromInt(0xFFB91C1C);
final PdfColor _dartColor = PdfColor.fromInt(0xFFB45309);
final PdfColor _grainColor = PdfColor.fromInt(0xFF0F766E);
final PdfColor _navy = PdfColor.fromInt(0xFF162A46);
final PdfColor _gold = PdfColor.fromInt(0xFFB88A2E);
final PdfColor _muted = PdfColor.fromInt(0xFF64748B);
final PdfColor _gridLine = PdfColor.fromInt(0xFFCBD5E1);
final PdfColor _warnBg = PdfColor.fromInt(0xFFFFFBEB);
final PdfColor _warnBorder = PdfColor.fromInt(0xFFD97706);

/// Generates a true-scale (`1 mm = 72/25.4 pt`) multi-page tiled PDF ready for
/// home/office A4, A3, or US Letter printers.
Future<Uint8List> generateTiledPatternPdf({
  required PatternDocument document,
  required PdfTilePlan plan,
  DisplayUnit unit = DisplayUnit.inches,
  bool includeAssemblyCover = true,
}) async {
  final pdf = pw.Document(
    title: document.title,
    author: 'TailorMaster Pattern Studio',
    subject: 'True-Scale 100% Tiled Sewing Pattern',
  );

  final pageFormat = PdfPageFormat(
    plan.pageWidthMm * _kMmToPt,
    plan.pageHeightMm * _kMmToPt,
    marginAll: 0,
  );

  if (includeAssemblyCover) {
    pdf.addPage(
      _buildCoverAndCalibrationPage(
        document: document,
        plan: plan,
        pageFormat: pageFormat,
        unit: unit,
      ),
    );
  }

  final printed = plan.printedTiles;
  if (!includeAssemblyCover && printed.isEmpty) {
    // Guarantee at least 1 valid PDF page even for degenerate empty docs.
    pdf.addPage(
      pw.Page(
        pageFormat: pageFormat,
        build: (_) => pw.Center(
          child: pw.Text(
            'No printable pattern tiles generated for "${document.title}".',
            style: pw.TextStyle(fontSize: 12, color: _navy),
          ),
        ),
      ),
    );
  }
  for (final tile in printed) {
    pdf.addPage(
      _buildTilePage(
        document: document,
        plan: plan,
        tile: tile,
        totalPrinted: printed.length,
        pageFormat: pageFormat,
      ),
    );
  }

  return pdf.save();
}

/// Generates a standalone 1-page true-scale calibration test sheet featuring
/// exact `2" x 2"`, `5 cm x 5 cm` squares and graduated metric/imperial rulers.
Future<Uint8List> generateCalibrationRulerPdf({
  PdfPaperSize paperSize = PdfPaperSize.a4,
}) async {
  final pdf = pw.Document(
    title: 'TailorMaster Calibration Ruler Test',
    author: 'TailorMaster Pattern Studio',
    subject: '100% Scale Printer Calibration Sheet',
  );

  final pageFormat = PdfPageFormat(
    paperSize.shortSideMm * _kMmToPt,
    paperSize.longSideMm * _kMmToPt,
    marginAll: 0,
  );

  pdf.addPage(
    pw.Page(
      pageFormat: pageFormat,
      build: (context) => pw.Padding(
        padding: const pw.EdgeInsets.all(14 * _kMmToPt),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'TAILORMASTER | PRINTER CALIBRATION CHECK',
              style: pw.TextStyle(
                fontSize: 16,
                fontWeight: pw.FontWeight.bold,
                color: _navy,
              ),
            ),
            pw.SizedBox(height: 6),
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                color: _warnBg,
                border: pw.Border.all(color: _warnBorder, width: 1.2),
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Text(
                'PRINT AT 100% / ACTUAL SIZE -- DO NOT "FIT TO PAGE" OR "SCALE TO FIT".\n'
                'Measure BOTH squares and rulers below with a steel ruler before printing patterns.',
                style: pw.TextStyle(
                  fontSize: 9.5,
                  fontWeight: pw.FontWeight.bold,
                  color: _cutColor,
                ),
              ),
            ),
            pw.SizedBox(height: 18),
            pw.Text(
              '1. True-Scale Reference Squares (tolerance +/- 0.5 mm)',
              style: pw.TextStyle(
                fontSize: 11,
                fontWeight: pw.FontWeight.bold,
                color: _navy,
              ),
            ),
            pw.SizedBox(height: 10),
            _calibrationSquaresWidget(),
            pw.SizedBox(height: 24),
            pw.Text(
              '2. Graduated 15 cm Metric Steel-Ruler Check',
              style: pw.TextStyle(
                fontSize: 11,
                fontWeight: pw.FontWeight.bold,
                color: _navy,
              ),
            ),
            pw.SizedBox(height: 8),
            pw.SizedBox(
              width: 168 * _kMmToPt,
              height: 24 * _kMmToPt,
              child: pw.Stack(
                children: [
                  pw.Positioned(
                    left: 0,
                    bottom: 8 * _kMmToPt,
                    child: pw.CustomPaint(
                      size: const PdfPoint(168 * _kMmToPt, 14 * _kMmToPt),
                      painter: (canvas, size) {
                        const ox = 8 * _kMmToPt;
                        const baseY = 0.5;
                        canvas
                          ..setStrokeColor(_navy)
                          ..setLineWidth(1.0)
                          ..drawLine(ox, baseY, ox + 150 * _kMmToPt, baseY)
                          ..strokePath();
                        for (var mm = 0; mm <= 150; mm++) {
                          final x = ox + mm * _kMmToPt;
                          final isCm = mm % 10 == 0;
                          final isHalf = mm % 5 == 0;
                          final h = isCm
                              ? 8 * _kMmToPt
                              : (isHalf ? 5.5 * _kMmToPt : 3.2 * _kMmToPt);
                          canvas
                            ..setStrokeColor(isCm ? _navy : _muted)
                            ..setLineWidth(isCm ? 0.9 : 0.45)
                            ..drawLine(x, baseY, x, baseY + h)
                            ..strokePath();
                        }
                      },
                    ),
                  ),
                  for (var cm = 0; cm <= 15; cm++)
                    pw.Positioned(
                      left: (8 + cm * 10) * _kMmToPt - 10,
                      bottom: 0,
                      child: pw.SizedBox(
                        width: 20,
                        child: pw.Text(
                          cm == 0 || cm % 3 == 0 ? '$cm cm' : '$cm',
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(
                            fontSize: 6.5,
                            fontWeight: cm % 3 == 0
                                ? pw.FontWeight.bold
                                : pw.FontWeight.normal,
                            color: _navy,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            pw.SizedBox(height: 24),
            pw.Text(
              '3. Graduated 6 in Imperial Steel-Ruler Check',
              style: pw.TextStyle(
                fontSize: 11,
                fontWeight: pw.FontWeight.bold,
                color: _navy,
              ),
            ),
            pw.SizedBox(height: 8),
            pw.SizedBox(
              width: 170 * _kMmToPt,
              height: 24 * _kMmToPt,
              child: pw.Stack(
                children: [
                  pw.Positioned(
                    left: 0,
                    bottom: 8 * _kMmToPt,
                    child: pw.CustomPaint(
                      size: const PdfPoint(170 * _kMmToPt, 14 * _kMmToPt),
                      painter: (canvas, size) {
                        const ox = 8 * _kMmToPt;
                        const baseY = 0.5;
                        const sixInPt = 6 * 25.4 * _kMmToPt;
                        canvas
                          ..setStrokeColor(_navy)
                          ..setLineWidth(1.0)
                          ..drawLine(ox, baseY, ox + sixInPt, baseY)
                          ..strokePath();
                        // 1/8" ticks up to 6"
                        for (var eighth = 0; eighth <= 48; eighth++) {
                          final x = ox + (eighth / 8.0) * 25.4 * _kMmToPt;
                          final isInch = eighth % 8 == 0;
                          final isHalf = eighth % 4 == 0;
                          final isQuarter = eighth % 2 == 0;
                          final h = isInch
                              ? 8.5 * _kMmToPt
                              : (isHalf
                                    ? 6.0 * _kMmToPt
                                    : (isQuarter
                                          ? 4.5 * _kMmToPt
                                          : 3.0 * _kMmToPt));
                          canvas
                            ..setStrokeColor(isInch ? _navy : _muted)
                            ..setLineWidth(isInch ? 0.9 : 0.45)
                            ..drawLine(x, baseY, x, baseY + h)
                            ..strokePath();
                        }
                      },
                    ),
                  ),
                  for (var inch = 0; inch <= 6; inch++)
                    pw.Positioned(
                      left: (8 + inch * 25.4) * _kMmToPt - 10,
                      bottom: 0,
                      child: pw.SizedBox(
                        width: 20,
                        child: pw.Text(
                          '$inch"',
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(
                            fontSize: 7.5,
                            fontWeight: pw.FontWeight.bold,
                            color: _navy,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            pw.Spacer(),
            pw.Divider(color: _gridLine),
            pw.Text(
              'Paper: ${paperSize.label} (${paperSize.shortSideMm.toStringAsFixed(1)} x ${paperSize.longSideMm.toStringAsFixed(1)} mm) | '
              'Scale constant: 1 mm = 72/25.4 pt | TailorMaster v1.0.0',
              style: pw.TextStyle(fontSize: 8, color: _muted),
            ),
          ],
        ),
      ),
    ),
  );

  return pdf.save();
}

pw.Widget _calibrationSquaresWidget() {
  const twoInPt = 50.8 * _kMmToPt;
  const fiveCmPt = 50.0 * _kMmToPt;

  return pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Column(
        children: [
          pw.CustomPaint(
            size: const PdfPoint(twoInPt + 4, twoInPt + 4),
            painter: (canvas, size) {
              const pad = 2.0;
              canvas
                ..setStrokeColor(_navy)
                ..setLineWidth(1.2)
                ..drawRect(pad, pad, twoInPt, twoInPt)
                ..strokePath()
                // Crosshair ticks at 1"
                ..setStrokeColor(_gold)
                ..setLineWidth(0.6)
                ..drawLine(
                  pad + twoInPt * 0.5,
                  pad,
                  pad + twoInPt * 0.5,
                  pad + 6,
                )
                ..drawLine(
                  pad + twoInPt * 0.5,
                  pad + twoInPt - 6,
                  pad + twoInPt * 0.5,
                  pad + twoInPt,
                )
                ..drawLine(
                  pad,
                  pad + twoInPt * 0.5,
                  pad + 6,
                  pad + twoInPt * 0.5,
                )
                ..drawLine(
                  pad + twoInPt - 6,
                  pad + twoInPt * 0.5,
                  pad + twoInPt,
                  pad + twoInPt * 0.5,
                )
                ..strokePath();
            },
          ),
          pw.SizedBox(height: 3),
          pw.Text(
            '2.0 in x 2.0 in (50.8 mm)',
            style: pw.TextStyle(
              fontSize: 8,
              fontWeight: pw.FontWeight.bold,
              color: _navy,
            ),
          ),
        ],
      ),
      pw.SizedBox(width: 24),
      pw.Column(
        children: [
          pw.CustomPaint(
            size: const PdfPoint(fiveCmPt + 4, fiveCmPt + 4),
            painter: (canvas, size) {
              const pad = 2.0;
              canvas
                ..setStrokeColor(_stitchColor)
                ..setLineWidth(1.2)
                ..drawRect(pad, pad, fiveCmPt, fiveCmPt)
                ..strokePath()
                // 1 cm ticks along bottom edge
                ..setStrokeColor(_stitchColor)
                ..setLineWidth(0.6);
              for (var cm = 1; cm < 5; cm++) {
                final x = pad + cm * 10 * _kMmToPt;
                canvas
                  ..drawLine(x, pad, x, pad + 4.5)
                  ..drawLine(x, pad + fiveCmPt - 4.5, x, pad + fiveCmPt)
                  ..strokePath();
              }
            },
          ),
          pw.SizedBox(height: 3),
          pw.Text(
            '5.0 cm x 5.0 cm (50.0 mm)',
            style: pw.TextStyle(
              fontSize: 8,
              fontWeight: pw.FontWeight.bold,
              color: _stitchColor,
            ),
          ),
        ],
      ),
    ],
  );
}

pw.Page _buildCoverAndCalibrationPage({
  required PatternDocument document,
  required PdfTilePlan plan,
  required PdfPageFormat pageFormat,
  required DisplayUnit unit,
}) {
  final printed = plan.printedTiles.length;
  final skipped = plan.suppressedBlankCount;
  final orientLabel = plan.isLandscape ? 'Landscape' : 'Portrait';
  final mapMaxW = (plan.pageWidthMm - 28) * _kMmToPt;
  final mapMaxH = (plan.isLandscape ? 60.0 : 95.0) * _kMmToPt;

  return pw.Page(
    pageFormat: pageFormat,
    build: (context) => pw.Padding(
      padding: const pw.EdgeInsets.all(14 * _kMmToPt),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'TAILORMASTER | TRUE-SCALE PATTERN',
                      style: pw.TextStyle(
                        fontSize: 9,
                        fontWeight: pw.FontWeight.bold,
                        color: _gold,
                        letterSpacing: 1.2,
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      document.title,
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                        color: _navy,
                      ),
                    ),
                  ],
                ),
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    '${plan.paperSize.label} | $orientLabel',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      color: _navy,
                    ),
                  ),
                  pw.Text(
                    '$printed pattern sheets${skipped > 0 ? " ($skipped blank skipped)" : ""}',
                    style: pw.TextStyle(fontSize: 8.5, color: _muted),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 8),
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: pw.BoxDecoration(
              color: _warnBg,
              border: pw.Border.all(color: _warnBorder, width: 1.0),
              borderRadius: pw.BorderRadius.circular(3),
            ),
            child: pw.Text(
              'PRINT AT 100% / ACTUAL SIZE -- DO NOT "FIT TO PAGE".  '
              'Verify the squares below with a steel ruler (+/- 0.5 mm) before cutting fabric.',
              style: pw.TextStyle(
                fontSize: 8.5,
                fontWeight: pw.FontWeight.bold,
                color: _cutColor,
              ),
            ),
          ),
          pw.SizedBox(height: 12),
          _calibrationSquaresWidget(),
          pw.SizedBox(height: 12),
          pw.Text(
            'Assembly Map (${plan.totalRows} rows x ${plan.totalCols} cols | Overlap ${plan.overlapMm.toStringAsFixed(0)} mm)',
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: _navy,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.CustomPaint(
            size: PdfPoint(mapMaxW, mapMaxH),
            painter: (canvas, size) => _paintAssemblyMap(
              canvas: canvas,
              size: size,
              document: document,
              plan: plan,
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Text(
            'Pattern Pieces',
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: _navy,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(
              fontSize: 8,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            headerDecoration: pw.BoxDecoration(color: _navy),
            cellStyle: pw.TextStyle(fontSize: 7.8, color: _cutColor),
            cellPadding: const pw.EdgeInsets.symmetric(
              horizontal: 6,
              vertical: 3,
            ),
            headers: const [
              'Piece',
              'Cut Instruction',
              'Width x Height',
              'Grain',
            ],
            data: [
              for (final p in document.pieces)
                [
                  p.name,
                  p.cutInstruction,
                  '${formatMeasurement(p.boundingBox().width, unit, fractionDigits: 2)} x '
                      '${formatMeasurement(p.boundingBox().height, unit, fractionDigits: 2)}',
                  p.grainType == GrainType.crossBias45
                      ? '45 deg Bias'
                      : 'Straight',
                ],
            ],
          ),
          pw.Spacer(),
          pw.Divider(color: _gridLine),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Lines:  Cut = solid dark  |  Stitch = dashed blue  |  Fold = red  |  Dart = amber  |  Grain = teal',
                style: pw.TextStyle(fontSize: 7.5, color: _muted),
              ),
              pw.Text(
                'v${document.formulaVersion}',
                style: pw.TextStyle(fontSize: 7.5, color: _muted),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

void _paintAssemblyMap({
  required PdfGraphics canvas,
  required PdfPoint size,
  required PatternDocument document,
  required PdfTilePlan plan,
}) {
  if (plan.allTiles.isEmpty) return;
  final minX = plan.allTiles.first.worldBounds.minX;
  final maxX = plan.allTiles.last.worldBounds.maxX;
  final maxY = plan.allTiles.first.worldBounds.maxY;
  final minY = plan.allTiles.last.worldBounds.minY;
  final gridW = math.max(1.0, maxX - minX);
  final gridH = math.max(1.0, maxY - minY);

  final scale = math.min((size.x - 4) / gridW, (size.y - 4) / gridH);
  final ox = (size.x - gridW * scale) * 0.5;
  final oy = (size.y - gridH * scale) * 0.5;

  double tx(double wx) => ox + (wx - minX) * scale;
  double ty(double wy) => oy + (wy - minY) * scale;

  // Draw pieces silhouette first
  for (final piece in document.pieces) {
    final pts = piece.cutContour.flatten(maxErrorMm: 1.5);
    if (pts.length < 3) continue;
    canvas.setFillColor(_seamTint);
    canvas.moveTo(tx(pts.first.x), ty(pts.first.y));
    for (final p in pts.skip(1)) {
      canvas.lineTo(tx(p.x), ty(p.y));
    }
    canvas.closePath();
    canvas.fillPath();

    canvas.setStrokeColor(_navy);
    canvas.setLineWidth(0.7);
    canvas.moveTo(tx(pts.first.x), ty(pts.first.y));
    for (final p in pts.skip(1)) {
      canvas.lineTo(tx(p.x), ty(p.y));
    }
    canvas.closePath();
    canvas.strokePath();
  }

  // Draw tile grid rectangles over the pieces
  for (final tile in plan.allTiles) {
    final x = tx(tile.trimBounds.minX);
    final y = ty(tile.trimBounds.minY);
    final w = tile.trimBounds.width * scale;
    final h = tile.trimBounds.height * scale;

    canvas.setStrokeColor(tile.shouldPrint ? _gold : _gridLine);
    canvas.setLineWidth(tile.shouldPrint ? 0.9 : 0.5);
    if (!tile.shouldPrint) {
      canvas.setLineDashPattern([3, 2]);
    } else {
      canvas.setLineDashPattern([]);
    }
    canvas.drawRect(x, y, w, h);
    canvas.strokePath();
  }
  canvas.setLineDashPattern([]);
}

pw.Page _buildTilePage({
  required PatternDocument document,
  required PdfTilePlan plan,
  required PdfTile tile,
  required int totalPrinted,
  required PdfPageFormat pageFormat,
}) {
  final marginPt = plan.marginMm * _kMmToPt;
  final printableWPt = plan.printableWidthMm * _kMmToPt;
  final printableHPt = plan.printableHeightMm * _kMmToPt;

  final hasRight = plan.tileAt(tile.row, tile.col + 1)?.shouldPrint ?? false;
  final hasLeft = plan.tileAt(tile.row, tile.col - 1)?.shouldPrint ?? false;
  final hasBelow = plan.tileAt(tile.row + 1, tile.col)?.shouldPrint ?? false;
  final hasAbove = plan.tileAt(tile.row - 1, tile.col)?.shouldPrint ?? false;

  final tapeHints = <String>[
    if (hasLeft) 'LEFT ${plan.tileAt(tile.row, tile.col - 1)!.label}',
    if (hasRight) 'RIGHT ${plan.tileAt(tile.row, tile.col + 1)!.label}',
    if (hasAbove) 'TOP ${plan.tileAt(tile.row - 1, tile.col)!.label}',
    if (hasBelow) 'BTM ${plan.tileAt(tile.row + 1, tile.col)!.label}',
  ];

  return pw.Page(
    pageFormat: pageFormat,
    build: (context) => pw.Stack(
      children: [
        pw.Positioned.fill(
          child: pw.CustomPaint(
            painter: (canvas, size) {
              // Helper mapping world mm directly onto true-scale PDF points!
              double tx(double wx) =>
                  marginPt + (wx - tile.worldBounds.minX) * _kMmToPt;
              double ty(double wy) =>
                  marginPt + (wy - tile.worldBounds.minY) * _kMmToPt;

              // Clip strictly inside the printable window.
              canvas.saveContext();
              canvas.drawRect(marginPt, marginPt, printableWPt, printableHPt);
              canvas.clipPath();

              // Subtle overlap trim guide box.
              final rx = tx(tile.trimBounds.minX);
              final ry = ty(tile.trimBounds.minY);
              final rw = tile.trimBounds.width * _kMmToPt;
              final rh = tile.trimBounds.height * _kMmToPt;

              canvas
                ..setStrokeColor(_gridLine)
                ..setLineWidth(0.5)
                ..setLineDashPattern([4, 3])
                ..drawRect(rx, ry, rw, rh)
                ..strokePath()
                ..setLineDashPattern([]);

              // Draw every pattern piece intersecting this tile.
              for (final piece in document.pieces) {
                final pBox = piece.boundingBox();
                if (pBox.maxX < tile.worldBounds.minX - 20 ||
                    pBox.minX > tile.worldBounds.maxX + 20 ||
                    pBox.maxY < tile.worldBounds.minY - 20 ||
                    pBox.minY > tile.worldBounds.maxY + 20) {
                  continue;
                }

                // Soft seam-allowance fill
                _traceContour(canvas, piece.cutContour, tx, ty);
                canvas.setFillColor(_seamTint);
                canvas.fillPath();

                // Stitch contour (ASTM 14 — dashed blue)
                if (piece.stitchContour != null) {
                  _traceContour(canvas, piece.stitchContour!, tx, ty);
                  canvas
                    ..setStrokeColor(_stitchColor)
                    ..setLineWidth(0.85)
                    ..setLineDashPattern([4, 2.5])
                    ..strokePath()
                    ..setLineDashPattern([]);
                }

                // Cut contour (ASTM 1 — solid dark)
                _traceContour(canvas, piece.cutContour, tx, ty);
                canvas
                  ..setStrokeColor(_cutColor)
                  ..setLineWidth(1.25)
                  ..strokePath();

                // Fold edges (dash-dot red)
                for (final fold in piece.foldEdges) {
                  canvas
                    ..setStrokeColor(_foldColor)
                    ..setLineWidth(1.4)
                    ..setLineDashPattern([6, 2, 1.5, 2])
                    ..drawLine(
                      tx(fold.start.x),
                      ty(fold.start.y),
                      tx(fold.end.x),
                      ty(fold.end.y),
                    )
                    ..strokePath()
                    ..setLineDashPattern([]);
                }

                // Internal cutouts (ASTM 11)
                for (final hole in piece.internalCutouts) {
                  _traceContour(canvas, hole, tx, ty);
                  canvas
                    ..setStrokeColor(_cutColor)
                    ..setLineWidth(1.0)
                    ..strokePath();
                }

                // Internal guide/alteration lines (ASTM 8)
                for (final line in piece.internalLines) {
                  _traceContour(canvas, line, tx, ty);
                  canvas
                    ..setStrokeColor(_muted)
                    ..setLineWidth(0.6)
                    ..setLineDashPattern([2, 2])
                    ..strokePath()
                    ..setLineDashPattern([]);
                }

                // Darts (amber + stitch-stop dot)
                for (final dart in piece.darts) {
                  canvas
                    ..setStrokeColor(_dartColor)
                    ..setLineWidth(0.95)
                    ..drawLine(
                      tx(dart.legStart.x),
                      ty(dart.legStart.y),
                      tx(dart.apex.x),
                      ty(dart.apex.y),
                    )
                    ..drawLine(
                      tx(dart.legEnd.x),
                      ty(dart.legEnd.y),
                      tx(dart.apex.x),
                      ty(dart.apex.y),
                    )
                    ..strokePath();

                  if (dart.stitchStopPoint != null) {
                    canvas
                      ..setFillColor(_dartColor)
                      ..drawEllipse(
                        tx(dart.stitchStopPoint!.x),
                        ty(dart.stitchStopPoint!.y),
                        1.7,
                        1.7,
                      )
                      ..fillPath();
                  }
                }

                // Notches (ASTM 4)
                for (final n in piece.notches) {
                  final base = n.position;
                  final tip = base + n.inwardNormal * n.depthMm;
                  final tang = Vec2(-n.inwardNormal.y, n.inwardNormal.x);
                  canvas
                    ..setStrokeColor(_cutColor)
                    ..setLineWidth(0.95);
                  if (n.style == NotchStyle.double) {
                    final o1 = tang * 2.0;
                    final o2 = tang * -2.0;
                    canvas
                      ..drawLine(
                        tx(base.x + o1.x),
                        ty(base.y + o1.y),
                        tx(tip.x + o1.x),
                        ty(tip.y + o1.y),
                      )
                      ..drawLine(
                        tx(base.x + o2.x),
                        ty(base.y + o2.y),
                        tx(tip.x + o2.x),
                        ty(tip.y + o2.y),
                      )
                      ..strokePath();
                  } else if (n.style == NotchStyle.centerTick) {
                    canvas
                      ..drawLine(tx(base.x), ty(base.y), tx(tip.x), ty(tip.y))
                      ..drawLine(
                        tx(tip.x - tang.x * 2.0),
                        ty(tip.y - tang.y * 2.0),
                        tx(tip.x + tang.x * 2.0),
                        ty(tip.y + tang.y * 2.0),
                      )
                      ..strokePath();
                  } else {
                    canvas
                      ..drawLine(tx(base.x), ty(base.y), tx(tip.x), ty(tip.y))
                      ..strokePath();
                  }
                }

                // Grainline arrow (ASTM 7 — teal)
                if (piece.grainline != null) {
                  final g = piece.grainline!;
                  final sx = tx(g.start.x), sy = ty(g.start.y);
                  final ex = tx(g.end.x), ey = ty(g.end.y);
                  final dir = (g.end - g.start).normalized();
                  final perp = Vec2(-dir.y, dir.x);
                  canvas
                    ..setStrokeColor(_grainColor)
                    ..setLineWidth(0.9)
                    ..drawLine(sx, sy, ex, ey)
                    ..drawLine(
                      ex,
                      ey,
                      ex - (dir.x * 5 - perp.x * 2.5),
                      ey - (dir.y * 5 - perp.y * 2.5),
                    )
                    ..drawLine(
                      ex,
                      ey,
                      ex - (dir.x * 5 + perp.x * 2.5),
                      ey - (dir.y * 5 + perp.y * 2.5),
                    )
                    ..strokePath();
                }

                // Bust apex drill holes (ASTM 13 — true piece.drillHoles only!)
                for (final hole in piece.drillHoles) {
                  canvas
                    ..setStrokeColor(_foldColor)
                    ..setLineWidth(0.8)
                    ..drawEllipse(tx(hole.x), ty(hole.y), 2.8, 2.8)
                    ..strokePath()
                    ..setFillColor(_foldColor)
                    ..drawEllipse(tx(hole.x), ty(hole.y), 1.0, 1.0)
                    ..fillPath();
                }
              }

              canvas.restoreContext();

              // Outer thin printable border + unclipped registration crosses (+)
              canvas
                ..setStrokeColor(_gridLine)
                ..setLineWidth(0.4)
                ..drawRect(marginPt, marginPt, printableWPt, printableHPt)
                ..strokePath();
              _drawCross(canvas, rx, ry);
              _drawCross(canvas, rx + rw, ry);
              _drawCross(canvas, rx, ry + rh);
              _drawCross(canvas, rx + rw, ry + rh);
            },
          ),
        ),
        // Piece center labels positioned accurately in PDF space
        for (final piece in document.pieces)
          if (tile.worldBounds.containsPoint(piece.boundingBox().center))
            pw.Positioned(
              left:
                  marginPt +
                  (piece.boundingBox().center.x - tile.worldBounds.minX) *
                      _kMmToPt -
                  45,
              bottom:
                  marginPt +
                  (piece.boundingBox().center.y - tile.worldBounds.minY) *
                      _kMmToPt -
                  12,
              child: pw.SizedBox(
                width: 90,
                child: pw.Column(
                  children: [
                    pw.Text(
                      piece.name.toUpperCase(),
                      textAlign: pw.TextAlign.center,
                      style: pw.TextStyle(
                        fontSize: 8.5,
                        fontWeight: pw.FontWeight.bold,
                        color: _navy,
                      ),
                    ),
                    pw.Text(
                      piece.cutInstruction,
                      textAlign: pw.TextAlign.center,
                      style: pw.TextStyle(fontSize: 6.5, color: _muted),
                    ),
                  ],
                ),
              ),
            ),
        // Subtle footer safely inside printer non-printable margin
        pw.Positioned(
          left: marginPt,
          right: marginPt,
          bottom: math.max(6.0, plan.marginMm * 0.5) * _kMmToPt,
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                '${tile.label}  |  Sheet ${tile.printIndex} of $totalPrinted  |  ${plan.paperSize.label} 100% Scale',
                style: pw.TextStyle(
                  fontSize: 7.5,
                  fontWeight: pw.FontWeight.bold,
                  color: _navy,
                ),
              ),
              if (tapeHints.isNotEmpty)
                pw.Text(
                  'Tape: ${tapeHints.join("  ")}',
                  style: pw.TextStyle(fontSize: 7.5, color: _muted),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

void _traceContour(
  PdfGraphics canvas,
  ContourPath contour,
  double Function(double) tx,
  double Function(double) ty,
) {
  final pts = contour.flatten(maxErrorMm: 0.2);
  if (pts.length < 2) return;
  canvas.moveTo(tx(pts.first.x), ty(pts.first.y));
  for (final p in pts.skip(1)) {
    canvas.lineTo(tx(p.x), ty(p.y));
  }
  if (contour.isClosed) {
    canvas.closePath();
  }
}

void _drawCross(PdfGraphics canvas, double cx, double cy) {
  const r = 5.0;
  canvas
    ..setStrokeColor(_navy)
    ..setLineWidth(0.75)
    ..drawLine(cx - r, cy, cx + r, cy)
    ..drawLine(cx, cy - r, cx, cy + r)
    ..strokePath();
}
