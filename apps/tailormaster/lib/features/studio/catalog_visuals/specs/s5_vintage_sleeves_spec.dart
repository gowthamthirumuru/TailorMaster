import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import '../flat_kit_core.dart';
import 'three_dart_spec.dart';

/// Hand-crafted **Batch S5 TailorTrix-exact 2D specs** for the **Vintage
/// Silhouette Sleeve Family**:
///
/// - [BasicSleeveStyle.victorian]: Pixel-inspired **Victorius Sleeve** from
///   TailorTrix's uploaded screenshot (`media_1797831763605_a399be63.jpg`):
///   smooth rounded shoulder expanding into a billowing teardrop lantern
///   gathered smoothly into a crisp narrow wrist cuff!
/// - [BasicSleeveStyle.legOfMutton]: **Gigot / Leg-of-Mutton** — inverted pear:
///   voluminous gathered shoulder puff tapering abruptly to a fitted wrist.
/// - [BasicSleeveStyle.juliet]: Fitted full-length forearm topped by a distinct
///   short gathered shoulder puff separated by a crisp mid-bicep seam band.
class S5VintageSleevesSpec {
  const S5VintageSleevesSpec._();

  static bool handles(BasicSleeveStyle style) =>
      style == BasicSleeveStyle.victorian ||
      style == BasicSleeveStyle.legOfMutton ||
      style == BasicSleeveStyle.juliet;

  /// Pure-white TailorTrix paired sleeve card flat for S5.
  static void paintPairCard(Canvas canvas, Size size, BasicSleeveStyle style) {
    FlatKitPalette.paintCardBackground(canvas, size);
    final w = size.width;
    final h = size.height;
    final unit = math.min(w, h);
    final strokeScale = (unit / 100.0).clamp(0.75, 2.0);
    final cx = w * 0.5;
    final cy = h * 0.50;

    final fill = FlatKitPalette.fill(FlatKitPalette.paper);
    final ink = Paint()
      ..color = ThreeDartSpec.inkOuter
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.42 * strokeScale
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    final fold = Paint()
      ..color = ThreeDartSpec.inkFine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85 * strokeScale
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    for (final s in const [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(cx + s * w * 0.22, cy);
      if (s < 0) canvas.scale(-1.0, 1.0);
      canvas.rotate(-0.15);

      if (style == BasicSleeveStyle.victorian) {
        // Exact TailorTrix Victorius teardrop balloon flaring toward wrist cuff
        final slv = Path()
          ..moveTo(-unit * 0.045, -unit * 0.36)
          ..cubicTo(
            unit * 0.055,
            -unit * 0.38,
            unit * 0.145,
            -unit * 0.10,
            unit * 0.185,
            unit * 0.12,
          )
          ..cubicTo(
            unit * 0.205,
            unit * 0.26,
            unit * 0.135,
            unit * 0.32,
            unit * 0.055,
            unit * 0.32,
          )
          ..lineTo(-unit * 0.045, unit * 0.32)
          ..cubicTo(
            -unit * 0.125,
            unit * 0.30,
            -unit * 0.115,
            unit * 0.14,
            -unit * 0.085,
            -unit * 0.06,
          )
          ..cubicTo(
            -unit * 0.065,
            -unit * 0.20,
            -unit * 0.062,
            -unit * 0.30,
            -unit * 0.045,
            -unit * 0.36,
          )
          ..close();
        canvas.drawPath(slv, fill);
        for (final (ctrlX, endX) in const [(-0.04, -0.02), (0.04, 0.005), (0.12, 0.03)]) {
          canvas.drawPath(
            Path()
              ..moveTo(unit * 0.005, -unit * 0.32)
              ..quadraticBezierTo(unit * ctrlX, unit * 0.12, unit * endX, unit * 0.30),
            fold,
          );
        }
        canvas.drawPath(slv, ink);
        final cuff = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(unit * 0.005, unit * 0.352), width: unit * 0.105, height: unit * 0.058),
          Radius.circular(1.3 * strokeScale),
        );
        canvas.drawRRect(cuff, fill);
        canvas.drawRRect(cuff, ink);
      } else if (style == BasicSleeveStyle.legOfMutton) {
        // Gigot: dramatic upper balloon tapering crisply to slender wrist
        final slv = Path()
          ..moveTo(-unit * 0.055, -unit * 0.35)
          ..cubicTo(
            unit * 0.10,
            -unit * 0.42,
            unit * 0.24,
            -unit * 0.18,
            unit * 0.12,
            unit * 0.00,
          )
          ..lineTo(unit * 0.048, unit * 0.36)
          ..lineTo(-unit * 0.038, unit * 0.36)
          ..lineTo(-unit * 0.070, unit * 0.00)
          ..cubicTo(
            -unit * 0.12,
            -unit * 0.14,
            -unit * 0.10,
            -unit * 0.29,
            -unit * 0.055,
            -unit * 0.35,
          )
          ..close();
        canvas.drawPath(slv, fill);
        for (var i = 0; i < 4; i++) {
          final t = -0.75 + i * 0.5;
          canvas.drawPath(
            Path()
              ..moveTo(unit * (0.01 + t * 0.04), -unit * 0.35)
              ..quadraticBezierTo(unit * (0.03 + t * 0.12), -unit * 0.18, unit * (0.01 + t * 0.05), unit * 0.01),
            fold,
          );
        }
        canvas.drawPath(slv, ink);
        canvas.drawLine(Offset(-unit * 0.034, unit * 0.32), Offset(unit * 0.044, unit * 0.32), fold);
      } else {
        // Juliet: sleek full tapered sleeve + distinct top puff cap + band
        final arm = Path()
          ..moveTo(-unit * 0.050, -unit * 0.10)
          ..lineTo(unit * 0.068, -unit * 0.10)
          ..lineTo(unit * 0.044, unit * 0.36)
          ..lineTo(-unit * 0.034, unit * 0.36)
          ..close();
        canvas.drawPath(arm, fill);
        canvas.drawPath(arm, ink);
        canvas.drawLine(Offset(-unit * 0.030, unit * 0.32), Offset(unit * 0.040, unit * 0.32), fold);

        final puff = Path()
          ..moveTo(-unit * 0.045, -unit * 0.34)
          ..cubicTo(
            unit * 0.10,
            -unit * 0.38,
            unit * 0.20,
            -unit * 0.22,
            unit * 0.09,
            -unit * 0.10,
          )
          ..lineTo(-unit * 0.06, -unit * 0.10)
          ..cubicTo(
            -unit * 0.12,
            -unit * 0.18,
            -unit * 0.10,
            -unit * 0.30,
            -unit * 0.045,
            -unit * 0.34,
          )
          ..close();
        canvas.drawPath(puff, fill);
        for (var i = 0; i < 4; i++) {
          final t = -0.75 + i * 0.5;
          canvas.drawPath(
            Path()
              ..moveTo(unit * (0.01 + t * 0.04), -unit * 0.33)
              ..quadraticBezierTo(unit * (0.02 + t * 0.09), -unit * 0.22, unit * (0.01 + t * 0.05), -unit * 0.12),
            fold,
          );
        }
        canvas.drawPath(puff, ink);
        final band = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(unit * 0.012, -unit * 0.088), width: unit * 0.155, height: unit * 0.036),
          Radius.circular(1.2 * strokeScale),
        );
        canvas.drawRRect(band, fill);
        canvas.drawRRect(band, ink);
      }

      canvas.restore();
    }
  }

  /// Paints attached **Batch S5** vintage silhouettes onto [ThreeDartSpec].
  static void paintAttached(
    Canvas canvas,
    FlatBodiceBox b, {
    required double sign,
    required BasicSleeveStyle style,
    required double strokeScale,
    Color fillColor = FlatKitPalette.paper,
    bool isFront = true,
  }) {
    final h = b.height;
    final shX = b.cx + sign * h * (isFront ? 0.480 : 0.494);
    final shY = b.topY + h * (isFront ? 0.025 : 0.022);
    final armX = b.cx + sign * h * (isFront ? 0.478 : 0.510);
    final armY = b.topY + h * (isFront ? 0.390 : 0.490);

    final fill = FlatKitPalette.fill(fillColor);
    final ink = Paint()
      ..color = ThreeDartSpec.inkOuter
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.72 * strokeScale
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    final fold = Paint()
      ..color = ThreeDartSpec.inkFine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.92 * strokeScale
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    void drawDownBand(Offset c0, Offset c1, double depthFrac) {
      final d = c1 - c0;
      final n = Offset(sign * d.dy, -sign * d.dx);
      final nLen = math.max(1.0, n.distance);
      final step = (n / nLen) * (h * depthFrac);
      final band = Path()
        ..moveTo(c0.dx, c0.dy)
        ..lineTo(c1.dx, c1.dy)
        ..lineTo(c1.dx + step.dx, c1.dy + step.dy)
        ..lineTo(c0.dx + step.dx, c0.dy + step.dy)
        ..close();
      canvas.drawPath(band, fill);
      canvas.drawPath(band, ink);
    }

    if (style == BasicSleeveStyle.victorian) {
      // Exact TailorTrix Victorius billowing teardrop down into narrow wrist cuff!
      final cOuter = Offset(shX + sign * h * 0.620, shY + h * 1.155);
      final cInner = Offset(shX + sign * h * 0.460, shY + h * 1.195);
      final slv = Path()
        ..moveTo(shX - sign * 1.0, shY)
        // Smooth shoulder cap swelling gracefully outward down toward wrist
        ..cubicTo(
          shX + sign * h * 0.24,
          shY + h * 0.02,
          shX + sign * h * 0.44,
          shY + h * 0.34,
          shX + sign * h * 0.68,
          shY + h * 0.80,
        )
        // Lush billowing lower balloon gathering sharply into cuff
        ..cubicTo(
          shX + sign * h * 0.78,
          shY + h * 1.04,
          shX + sign * h * 0.72,
          shY + h * 1.14,
          cOuter.dx,
          cOuter.dy,
        )
        ..lineTo(cInner.dx, cInner.dy)
        // Soft curved inner balloon swell tapering cleanly back up to armhole
        ..cubicTo(
          shX + sign * h * 0.26,
          shY + h * 1.16,
          shX + sign * h * 0.16,
          shY + h * 0.90,
          armX,
          armY,
        )
        ..close();

      canvas.drawPath(slv, fill);

      // 4 graceful sweeping vertical gather folds flowing from mid-arm into wrist cuff
      for (final (sxF, cxF, tCuff) in const [
        (0.08, 0.28, 0.82),
        (0.14, 0.41, 0.56),
        (0.20, 0.54, 0.32),
        (0.24, 0.64, 0.14),
      ]) {
        final ePt = Offset.lerp(cOuter, cInner, tCuff)!;
        canvas.drawPath(
          Path()
            ..moveTo(shX + sign * h * sxF, shY + h * (0.34 + (1 - tCuff) * 0.10))
            ..quadraticBezierTo(
              shX + sign * h * cxF,
              shY + h * 0.96,
              ePt.dx,
              ePt.dy - 2,
            ),
          fold,
        );
      }

      canvas.drawPath(slv, ink);
      drawDownBand(cOuter, cInner, 0.068);
      return;
    }

    if (style == BasicSleeveStyle.legOfMutton) {
      // Dramatic high shoulder balloon tapering crisply to sleek fitted wrist
      final cOuter = Offset(shX + sign * h * 0.600, shY + h * 1.210);
      final cInner = Offset(cOuter.dx - sign * h * 0.125, cOuter.dy + h * 0.068);
      final jOuter = Offset(shX + sign * h * 0.365, shY + h * 0.580);
      final jInner = Offset(armX + sign * h * 0.115, armY + h * 0.180);

      final slv = Path()
        ..moveTo(shX - sign * 1.2, shY)
        ..cubicTo(
          shX + sign * h * 0.30,
          shY - h * 0.135, // dramatic gigot loft
          shX + sign * h * 0.54,
          shY + h * 0.18,
          jOuter.dx,
          jOuter.dy,
        )
        ..lineTo(cOuter.dx, cOuter.dy)
        ..lineTo(cInner.dx, cInner.dy)
        ..lineTo(jInner.dx, jInner.dy)
        ..lineTo(armX, armY)
        ..close();

      canvas.drawPath(slv, fill);
      for (var i = 0; i < 4; i++) {
        final t = (i + 1) / 5.0;
        final ePt = Offset.lerp(jOuter, jInner, t)!;
        canvas.drawPath(
          Path()
            ..moveTo(shX + sign * h * (0.04 + t * 0.04), shY + h * (0.01 + t * 0.08))
            ..quadraticBezierTo(
              shX + sign * h * (0.44 - t * 0.24),
              shY + h * 0.22,
              ePt.dx,
              ePt.dy,
            ),
          fold,
        );
      }
      canvas.drawPath(slv, ink);
      // Wrist hem top-stitch
      canvas.drawLine(
        Offset.lerp(jOuter, cOuter, 0.93)!,
        Offset.lerp(jInner, cInner, 0.93)!,
        fold,
      );
      return;
    }

    // --- JULIET SLEEVE: fitted full arm + discrete upper puff cap & band ---
    final cOuter = Offset(shX + sign * h * 0.620, shY + h * 1.220);
    final cInner = Offset(cOuter.dx - sign * h * 0.125, cOuter.dy + h * 0.070);
    final mOut = Offset(shX + sign * h * 0.295, shY + h * 0.365);
    final mIn = Offset(armX + sign * h * 0.085, armY + h * 0.085);

    final arm = Path()
      ..moveTo(mOut.dx, mOut.dy)
      ..lineTo(cOuter.dx, cOuter.dy)
      ..lineTo(cInner.dx, cInner.dy)
      ..lineTo(mIn.dx, mIn.dy)
      ..close();
    canvas.drawPath(arm, fill);
    canvas.drawPath(arm, ink);
    canvas.drawLine(
      Offset.lerp(mOut, cOuter, 0.93)!,
      Offset.lerp(mIn, cInner, 0.93)!,
      fold,
    );

    final cap = Path()
      ..moveTo(shX - sign * 1.2, shY)
      ..cubicTo(
        shX + sign * h * 0.24,
        shY - h * 0.085,
        shX + sign * h * 0.42,
        shY + h * 0.16,
        mOut.dx,
        mOut.dy,
      )
      ..lineTo(mIn.dx, mIn.dy)
      ..lineTo(armX, armY)
      ..close();
    canvas.drawPath(cap, fill);
    for (var i = 0; i < 4; i++) {
      final t = (i + 1) / 5.0;
      final ePt = Offset.lerp(mOut, mIn, t)!;
      canvas.drawPath(
        Path()
          ..moveTo(shX + sign * h * (0.04 + t * 0.04), shY + h * (0.02 + t * 0.10))
          ..quadraticBezierTo(
            (shX + ePt.dx) * 0.5 + sign * h * 0.08 * (1 - t),
            (shY + ePt.dy) * 0.5,
            ePt.dx,
            ePt.dy,
          ),
        fold,
      );
    }
    canvas.drawPath(cap, ink);
    drawDownBand(mOut, mIn, 0.045);
  }
}
