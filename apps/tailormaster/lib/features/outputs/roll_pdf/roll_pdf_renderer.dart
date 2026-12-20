import 'dart:typed_data';

import 'package:pattern_core/pattern_core.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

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

/// Generates a single continuous wide-format true-scale PDF (`1 mm = 72/25.4 pt`)
/// for A0 or 24"/36"/44"/60" copy-shop roll plotters.
Future<Uint8List> generateRollPatternPdf({
  required PatternDocument document,
  required NestedLayout layout,
  DisplayUnit unit = DisplayUnit.inches,
}) async {
  const headerBandMm = 68.0; // Space at top for title, meterage & 2"x2" check.
  final totalHeightMm = layout.usedLengthMm + headerBandMm;
  final pageW = layout.rollWidthMm * _kMmToPt;
  final pageH = totalHeightMm * _kMmToPt;
  // ISO 32000 PDF viewers enforce a hard 14,400 pt (5.08 m) single-page limit.
  if (pageH > 14400.0 || pageW > 14400.0) {
    throw StateError(
      'Roll layout (${totalHeightMm.toStringAsFixed(0)} mm) exceeds the 14,400 pt '
      '(5.08 m) PDF single-page limit. Select a wider fabric roll (e.g. 44" or 60").',
    );
  }
  final showSquares = pageW >= 540 * _kMmToPt;

  final pdf = pw.Document(
    title: '${document.title} (Roll)',
    author: 'TailorMaster Pattern Studio',
    subject: 'True-Scale Continuous Roll Pattern',
  );

  final worldPieces = layout.toWorldPieces();

  pdf.addPage(
    pw.Page(
      pageFormat: PdfPageFormat(pageW, pageH, marginAll: 0),
      build: (ctx) => pw.Stack(
        children: [
          pw.Positioned.fill(
            child: pw.CustomPaint(
              painter: (canvas, size) {
                double tx(double x) => x * _kMmToPt;
                double ty(double y) => y * _kMmToPt;

                // Roll border outline
                canvas
                  ..setStrokeColor(PdfColor.fromInt(0xFFCBD5E1))
                  ..setLineWidth(0.6)
                  ..drawRect(0.5, 0.5, pageW - 1, pageH - 1)
                  ..strokePath();

                // Header calibration squares (exact 2" x 2" & 5 x 5 cm)
                final sqY = (totalHeightMm - headerBandMm + 8) * _kMmToPt;
                const twoInPt = 50.8 * _kMmToPt;
                const fiveCmPt = 50.0 * _kMmToPt;
                final sqX1 = pageW - 125 * _kMmToPt;
                final sqX2 = pageW - 64 * _kMmToPt;
                if (showSquares) {
                  canvas
                    ..setStrokeColor(_navy)
                    ..setLineWidth(1.2)
                    ..drawRect(sqX1, sqY, twoInPt, twoInPt)
                    ..strokePath()
                    ..setStrokeColor(_stitchColor)
                    ..setLineWidth(1.2)
                    ..drawRect(sqX2, sqY, fiveCmPt, fiveCmPt)
                    ..strokePath();
                }

                // Render every expanded cut copy in exact world mm!
                for (final placedItem in layout.placed) {
                  final piece = placedItem.toWorldPiece();
                  if (placedItem.isUnfoldedOnFold) {
                    // Reserve visible dashed silhouette for the unfolded mirror half
                    final b = piece.boundingBox();
                    canvas
                      ..setStrokeColor(_gold)
                      ..setLineWidth(0.75)
                      ..setLineDashPattern([5, 3])
                      ..drawRect(
                        tx(b.maxX),
                        ty(b.minY),
                        b.width * _kMmToPt,
                        b.height * _kMmToPt,
                      )
                      ..strokePath()
                      ..setLineDashPattern([]);
                  }
                  _trace(canvas, piece.cutContour, tx, ty);
                  canvas
                    ..setFillColor(_seamTint)
                    ..fillPath();

                  if (piece.stitchContour != null) {
                    _trace(canvas, piece.stitchContour!, tx, ty);
                    canvas
                      ..setStrokeColor(_stitchColor)
                      ..setLineWidth(0.85)
                      ..setLineDashPattern([4, 2.5])
                      ..strokePath()
                      ..setLineDashPattern([]);
                  }

                  _trace(canvas, piece.cutContour, tx, ty);
                  canvas
                    ..setStrokeColor(_cutColor)
                    ..setLineWidth(1.25)
                    ..strokePath();

                  // Internal closed cutouts (ASTM 11)
                  for (final hole in piece.internalCutouts) {
                    _trace(canvas, hole, tx, ty);
                    canvas
                      ..setStrokeColor(_cutColor)
                      ..setLineWidth(1.0)
                      ..strokePath();
                  }

                  // Internal reference lines (ASTM 8)
                  for (final line in piece.internalLines) {
                    _trace(canvas, line, tx, ty);
                    canvas
                      ..setStrokeColor(_muted)
                      ..setLineWidth(0.75)
                      ..setLineDashPattern([3, 2])
                      ..strokePath()
                      ..setLineDashPattern([]);
                  }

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
                      final stop = dart.stitchStopPoint!;
                      canvas
                        ..setFillColor(_dartColor)
                        ..drawEllipse(tx(stop.x), ty(stop.y), 1.8, 1.8)
                        ..fillPath();
                    }
                  }

                  // Drill holes / bust apex marks (ASTM 13)
                  for (final dh in piece.drillHoles) {
                    canvas
                      ..setStrokeColor(_dartColor)
                      ..setLineWidth(0.85)
                      ..drawEllipse(tx(dh.x), ty(dh.y), 3.0, 3.0)
                      ..strokePath()
                      ..setFillColor(_dartColor)
                      ..drawEllipse(tx(dh.x), ty(dh.y), 1.2, 1.2)
                      ..fillPath();
                  }

                  for (final n in piece.notches) {
                    final tip = n.position + n.inwardNormal * n.depthMm;
                    final tang =
                        Vec2(-n.inwardNormal.y, n.inwardNormal.x) * 2.0;
                    canvas
                      ..setStrokeColor(_cutColor)
                      ..setLineWidth(0.95);
                    if (n.style == NotchStyle.double) {
                      canvas
                        ..drawLine(
                          tx(n.position.x + tang.x),
                          ty(n.position.y + tang.y),
                          tx(tip.x + tang.x),
                          ty(tip.y + tang.y),
                        )
                        ..drawLine(
                          tx(n.position.x - tang.x),
                          ty(n.position.y - tang.y),
                          tx(tip.x - tang.x),
                          ty(tip.y - tang.y),
                        )
                        ..strokePath();
                    } else if (n.style == NotchStyle.centerTick) {
                      canvas
                        ..drawLine(
                          tx(n.position.x),
                          ty(n.position.y),
                          tx(tip.x),
                          ty(tip.y),
                        )
                        ..drawLine(
                          tx(tip.x + tang.x),
                          ty(tip.y + tang.y),
                          tx(tip.x - tang.x),
                          ty(tip.y - tang.y),
                        )
                        ..strokePath();
                    } else {
                      canvas
                        ..drawLine(
                          tx(n.position.x),
                          ty(n.position.y),
                          tx(tip.x),
                          ty(tip.y),
                        )
                        ..strokePath();
                    }
                  }

                  if (piece.grainline != null) {
                    final g = piece.grainline!;
                    canvas
                      ..setStrokeColor(_grainColor)
                      ..setLineWidth(0.9)
                      ..drawLine(
                        tx(g.start.x),
                        ty(g.start.y),
                        tx(g.end.x),
                        ty(g.end.y),
                      )
                      ..strokePath();
                    final dir = g.end - g.start;
                    final len = dir.length;
                    if (len > 10.0) {
                      final u = dir / len;
                      final n = Vec2(-u.y, u.x);
                      for (final sign in const [1.0, -1.0]) {
                        final tip = sign > 0 ? g.end : g.start;
                        final back = tip - u * (4.0 * sign);
                        canvas
                          ..drawLine(
                            tx(tip.x),
                            ty(tip.y),
                            tx(back.x + n.x * 2.0),
                            ty(back.y + n.y * 2.0),
                          )
                          ..drawLine(
                            tx(tip.x),
                            ty(tip.y),
                            tx(back.x - n.x * 2.0),
                            ty(back.y - n.y * 2.0),
                          )
                          ..strokePath();
                      }
                    }
                  }
                }
              },
            ),
          ),
          if (showSquares) ...[
            pw.Positioned(
              right: 74 * _kMmToPt,
              top: 30 * _kMmToPt,
              child: pw.SizedBox(
                width: 50.8 * _kMmToPt,
                child: pw.Text(
                  '2" x 2"',
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(
                    fontSize: 7,
                    fontWeight: pw.FontWeight.bold,
                    color: _navy,
                  ),
                ),
              ),
            ),
            pw.Positioned(
              right: 14 * _kMmToPt,
              top: 30 * _kMmToPt,
              child: pw.SizedBox(
                width: 50.0 * _kMmToPt,
                child: pw.Text(
                  '5 x 5 cm',
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(
                    fontSize: 7,
                    fontWeight: pw.FontWeight.bold,
                    color: _stitchColor,
                  ),
                ),
              ),
            ),
          ],
          // Header metadata strip at top
          pw.Positioned(
            left: 16 * _kMmToPt,
            top: 12 * _kMmToPt,
            right: showSquares ? 136 * _kMmToPt : 16 * _kMmToPt,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'TAILORMASTER | WIDE-FORMAT ROLL PDF (100% TRUE SCALE)',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                    color: _gold,
                  ),
                ),
                pw.SizedBox(height: 3),
                pw.Text(
                  document.title,
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                    color: _navy,
                  ),
                ),
                pw.SizedBox(height: 3),
                pw.Text(
                  'Roll: ${layout.rollWidthMm.toStringAsFixed(0)} mm x ${totalHeightMm.toStringAsFixed(0)} mm  |  '
                  'Est. Main: ${layout.estimatedMainMeters.toStringAsFixed(2)} m  |  '
                  'Lining: ${layout.estimatedLiningMeters.toStringAsFixed(2)} m  |  '
                  'Fill: ${layout.efficiencyPercent.toStringAsFixed(1)}%',
                  style: pw.TextStyle(fontSize: 10, color: _muted),
                ),
              ],
            ),
          ),
          // Piece labels (matching expanded copy names)
          for (var i = 0; i < layout.placed.length; i++)
            pw.Positioned(
              left:
                  (worldPieces[i].labelPosition ??
                              worldPieces[i].boundingBox().center)
                          .x *
                      _kMmToPt -
                  48,
              bottom:
                  (worldPieces[i].labelPosition ??
                              worldPieces[i].boundingBox().center)
                          .y *
                      _kMmToPt -
                  10,
              child: pw.SizedBox(
                width: 96,
                child: pw.Column(
                  children: [
                    pw.Text(
                      layout.placed[i].displayName.toUpperCase(),
                      textAlign: pw.TextAlign.center,
                      style: pw.TextStyle(
                        fontSize: 8.5,
                        fontWeight: pw.FontWeight.bold,
                        color: _navy,
                      ),
                    ),
                    pw.Text(
                      layout.placed[i].isUnfoldedOnFold
                          ? 'UNFOLDED ON FOLD'
                          : (layout.placed[i].isMirroredCopy
                                ? 'MIRRORED COPY'
                                : worldPieces[i].cutInstruction),
                      textAlign: pw.TextAlign.center,
                      style: pw.TextStyle(fontSize: 6.5, color: _muted),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  );

  return pdf.save();
}

void _trace(
  PdfGraphics canvas,
  ContourPath contour,
  double Function(double) tx,
  double Function(double) ty,
) {
  final pts = contour.flatten(maxErrorMm: 0.25);
  if (pts.length < 2) return;
  canvas.moveTo(tx(pts.first.x), ty(pts.first.y));
  for (final p in pts.skip(1)) {
    canvas.lineTo(tx(p.x), ty(p.y));
  }
  if (contour.isClosed) canvas.closePath();
}
