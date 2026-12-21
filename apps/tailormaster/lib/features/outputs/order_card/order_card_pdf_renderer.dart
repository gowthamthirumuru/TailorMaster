import 'dart:typed_data';

import 'package:pattern_core/pattern_core.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Generates a crisp 1-page printable **Customer Order Card / Receipt PDF**
/// using ASCII-safe Helvetica fonts.
Future<Uint8List> generateOrderCardPdf({
  required String customerName,
  required String statusLabel,
  required String familyLabel,
  required String openingLabel,
  required String sleeveLabel,
  required String frontNeckLabel,
  required String backNeckLabel,
  required BlouseMeasurements measurements,
  required double meters36,
  required double meters44,
  required int pieceCount,
  String? shopName,
  String? shopPhone,
  String? shopAddress,
  String? receiptFooter,
  DisplayUnit unit = DisplayUnit.inches,
}) async {
  final headerTitle = (shopName != null && shopName.trim().isNotEmpty)
      ? shopName.trim().toUpperCase()
      : 'TAILORMASTER';
  final footerText = (receiptFooter != null && receiptFooter.trim().isNotEmpty)
      ? receiptFooter.trim()
      : 'Generated offline by TailorMaster Pattern Studio. Double-check muslin fit & final neckline depth before cutting.';
  String f(double mm) => formatMeasurement(mm, unit, fractionDigits: 2);
  final pdf = pw.Document(title: 'Order Card — $customerName');

  final rows = <(String, String)>[
    ('Blouse Length', f(measurements.lengthMm)),
    ('Center Bust', f(measurements.centerChestMm)),
    ('Upper Chest', f(measurements.upperChestMm)),
    ('Waist Round', f(measurements.waistMm)),
    ('Full Shoulder', f(measurements.fullShoulderMm)),
    ('Strap Width', f(measurements.strapWidthMm)),
    ('Front Neck Depth', f(measurements.frontNeckDepthMm)),
    ('Back Neck Depth', f(measurements.backNeckDepthMm)),
    ('Armhole Round', f(measurements.armholeRoundMm)),
    ('Bust Apex Point', f(measurements.frontDartPointMm)),
    ('Sleeve Length', f(measurements.sleeveLengthMm)),
    ('Sleeve Round', f(measurements.sleeveRoundMm)),
    ('Mid-Arm Round', f(measurements.middleHandRoundMm)),
  ];

  pdf.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(28),
      build: (ctx) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    '$headerTitle — CUSTOMER ORDER CARD',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blueGrey900,
                    ),
                  ),
                  if ((shopPhone != null && shopPhone.trim().isNotEmpty) ||
                      (shopAddress != null && shopAddress.trim().isNotEmpty))
                    pw.Text(
                      [
                        if (shopPhone != null && shopPhone.trim().isNotEmpty)
                          shopPhone.trim(),
                        if (shopAddress != null &&
                            shopAddress.trim().isNotEmpty)
                          shopAddress.trim(),
                      ].join('  |  '),
                      style: const pw.TextStyle(
                        fontSize: 8.5,
                        color: PdfColors.blueGrey700,
                      ),
                    ),
                  pw.SizedBox(height: 3),
                  pw.Text(
                    customerName,
                    style: pw.TextStyle(
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: pw.BoxDecoration(
                  color: PdfColors.amber50,
                  border: pw.Border.all(color: PdfColors.amber700),
                  borderRadius: pw.BorderRadius.circular(12),
                ),
                child: pw.Text(
                  statusLabel.toUpperCase(),
                  style: pw.TextStyle(
                    fontSize: 9,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.amber900,
                  ),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 10),
          pw.Divider(color: PdfColors.grey400),
          pw.SizedBox(height: 8),

          // Style Summary
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey100,
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Style Details',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blueGrey900,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'Body: $familyLabel  |  Opening: $openingLabel  |  Pieces: $pieceCount',
                  style: const pw.TextStyle(fontSize: 9.5),
                ),
                pw.Text(
                  'Sleeve: $sleeveLabel  |  Front Neck: $frontNeckLabel  |  Back Neck: $backNeckLabel',
                  style: const pw.TextStyle(fontSize: 9.5),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'Estimated Cloth:  ${meters36.toStringAsFixed(2)} m (36" Cotton)   |   ${meters44.toStringAsFixed(2)} m (44" Silk)',
                  style: pw.TextStyle(
                    fontSize: 9.5,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.blueGrey900,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 12),

          // Measurements Table
          pw.Text(
            'Recorded Measurements (${unit == DisplayUnit.inches ? "Inches" : "Centimeters"})',
            style: pw.TextStyle(
              fontSize: 10.5,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
            ),
            cellStyle: const pw.TextStyle(fontSize: 9),
            cellPadding: const pw.EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 5,
            ),
            headers: const ['Measurement Field', 'Value'],
            data: [
              for (final r in rows) [r.$1, r.$2],
            ],
          ),
          pw.Spacer(),
          pw.Divider(color: PdfColors.grey400),
          pw.Text(
            footerText,
            style: const pw.TextStyle(fontSize: 7.5, color: PdfColors.grey600),
          ),
        ],
      ),
    ),
  );

  return pdf.save();
}
