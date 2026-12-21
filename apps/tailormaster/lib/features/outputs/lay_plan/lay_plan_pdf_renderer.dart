import 'dart:math' as math;
import 'dart:typed_data';

import 'package:pattern_core/pattern_core.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Generates a clean 1-page **A4 Cloth Lay-Plan & Pre-Cut Safety Sheet** PDF
/// showing the nested layout at scale, main + lining meterage, piece count,
/// grain rules, and tailor safety warnings (100% ASCII-safe Helvetica).
Future<Uint8List> generateClothLayPlanPdf({
  required PatternDocument document,
  required NestedLayout layout,
  required FabricRollWidth rollWidth,
  required List<PreCutCheckItem> safetyChecks,
  DisplayUnit unit = DisplayUnit.inches,
}) async {
  final pdf = pw.Document(title: '${document.title} — Cloth Lay-Plan');
  final usedStr = formatMeasurement(layout.usedLengthMm, unit, fractionDigits: 2);
  final widthStr = formatMeasurement(layout.rollWidthMm, unit, fractionDigits: 2);

  pdf.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(24),
      build: (ctx) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            // Header
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'TAILORMASTER — CLOTH LAY-PLAN',
                      style: pw.TextStyle(
                        fontSize: 15,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blueGrey900,
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      '${document.title}  |  ${rollWidth.label} ($widthStr)',
                      style: const pw.TextStyle(
                        fontSize: 9.5,
                        color: PdfColors.blueGrey700,
                      ),
                    ),
                  ],
                ),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.amber700),
                    borderRadius: pw.BorderRadius.circular(4),
                  ),
                  child: pw.Text(
                    'MAIN ${layout.estimatedMainMeters.toStringAsFixed(2)} m  |  LINING ${layout.estimatedLiningMeters.toStringAsFixed(2)} m',
                    style: pw.TextStyle(
                      fontSize: 8.5,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.amber900,
                    ),
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 8),
            pw.Divider(color: PdfColors.grey400),
            pw.SizedBox(height: 6),

            // KPI strip
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                _kpi('Roll Width', widthStr),
                _kpi('Used Length', usedStr),
                _kpi('Physical Cuts', '${layout.placed.length}'),
                _kpi(
                  'Efficiency',
                  '${layout.efficiencyPercent.toStringAsFixed(0)}%',
                ),
                _kpi(
                  'Overflow',
                  layout.hasOverflow ? 'YES - USE WIDER' : 'None',
                ),
              ],
            ),
            pw.SizedBox(height: 10),

            // Scaled Vector Cloth Layout Box
            pw.Expanded(
              child: pw.Container(
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey600, width: 1),
                  color: PdfColors.grey50,
                ),
                padding: const pw.EdgeInsets.all(8),
                child: pw.CustomPaint(
                  painter: (canvas, size) {
                    final scale = math.min(
                      size.x / math.max(1.0, layout.rollWidthMm),
                      size.y / math.max(1.0, layout.usedLengthMm),
                    );
                    final clothW = layout.rollWidthMm * scale;
                    final clothH = layout.usedLengthMm * scale;
                    final offX = (size.x - clothW) * 0.5;
                    final offY = (size.y - clothH) * 0.5;

                    // Cloth outline
                    canvas
                      ..setFillColor(PdfColors.white)
                      ..drawRect(offX, offY, clothW, clothH)
                      ..fillPath()
                      ..setStrokeColor(PdfColors.blueGrey700)
                      ..setLineWidth(1.0)
                      ..drawRect(offX, offY, clothW, clothH)
                      ..strokePath();

                    for (final p in layout.placed) {
                      final px = offX + p.positionMm.x * scale;
                      // PDF y-axis runs bottom -> top
                      final py =
                          offY +
                          clothH -
                          (p.positionMm.y + p.heightMm) * scale;
                      final pwMm = p.widthMm * scale;
                      final phMm = p.heightMm * scale;
                      final isBias = p.piece.grainType == GrainType.crossBias45;

                      final fill = p.overflowsRoll
                          ? PdfColors.red100
                          : (isBias ? PdfColors.amber100 : PdfColors.blue50);
                      final stroke = p.overflowsRoll
                          ? PdfColors.red700
                          : (isBias
                                ? PdfColors.amber800
                                : PdfColors.blueGrey800);

                      canvas
                        ..setFillColor(fill)
                        ..drawRect(px, py, pwMm, phMm)
                        ..fillPath()
                        ..setStrokeColor(stroke)
                        ..setLineWidth(0.7)
                        ..drawRect(px, py, pwMm, phMm)
                        ..strokePath();

                      if (p.isUnfoldedOnFold) {
                        canvas
                          ..setStrokeColor(PdfColors.red600)
                          ..setLineWidth(0.8)
                          ..drawLine(
                            px + pwMm * 0.5,
                            py,
                            px + pwMm * 0.5,
                            py + phMm,
                          )
                          ..strokePath();
                      }
                    }
                  },
                ),
              ),
            ),
            pw.SizedBox(height: 6),
            pw.Text(
              'Legend:  Blue = 0 deg Straight Grain   |   Amber = 45 deg Cross Bias   |   Red Center Line = Cut on Fold (Unfolded Width)',
              style: const pw.TextStyle(
                fontSize: 7.5,
                color: PdfColors.blueGrey600,
              ),
            ),
            pw.SizedBox(height: 8),

            // Pre-Cut Piece Table
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontSize: 7.5,
                fontWeight: pw.FontWeight.bold,
              ),
              cellStyle: const pw.TextStyle(fontSize: 7),
              cellPadding: const pw.EdgeInsets.symmetric(
                horizontal: 4,
                vertical: 2.5,
              ),
              headers: const ['Cut Piece', 'Size (W x H)', 'Grain', 'Notes'],
              data: [
                for (final p in layout.placed.take(16))
                  [
                    p.displayName,
                    '${formatMeasurement(p.widthMm, unit, fractionDigits: 1)} x ${formatMeasurement(p.heightMm, unit, fractionDigits: 1)}',
                    p.piece.grainType == GrainType.crossBias45
                        ? '45 deg Bias'
                        : 'Straight',
                    p.overflowsRoll
                        ? 'OVERFLOW'
                        : (p.isUnfoldedOnFold ? 'On Fold' : (p.rotated90 ? 'Rot 90' : '-')),
                  ],
              ],
            ),

            if (safetyChecks.isNotEmpty) ...[
              pw.SizedBox(height: 8),
              pw.Text(
                'Pre-Cut Safety Notes',
                style: pw.TextStyle(
                  fontSize: 9,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.blueGrey900,
                ),
              ),
              pw.SizedBox(height: 3),
              for (final s in safetyChecks.take(5))
                pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 2),
                  child: pw.Text(
                    '- [${s.isBlocking ? "STOP" : (s.isWarning ? "CHECK" : "TIP")}] ${s.title}: ${s.fixHint}',
                    style: const pw.TextStyle(
                      fontSize: 7.2,
                      color: PdfColors.blueGrey800,
                    ),
                  ),
                ),
            ],
          ],
        );
      },
    ),
  );

  return pdf.save();
}

pw.Widget _kpi(String label, String value) => pw.Column(
  crossAxisAlignment: pw.CrossAxisAlignment.start,
  children: [
    pw.Text(
      label,
      style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey600),
    ),
    pw.Text(
      value,
      style: pw.TextStyle(fontSize: 9.5, fontWeight: pw.FontWeight.bold),
    ),
  ],
);
