import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import '../flat_kit_core.dart';
import 'three_dart_spec.dart';

/// Hand-crafted **Batch S6 TailorTrix-exact 2D specs** for the **Balloon,
/// Lantern & Signature Pliegues Sleeve Family**:
///
/// - [BasicSleeveStyle.balloonBulb]: Rounded elbow-length bulb balloon gathered
///   into a neat narrow elastic cuff band.
/// - [BasicSleeveStyle.lantern]: Structured two-piece architectural lantern
///   flaring gently to a crisp mid-arm seam ridge, then tapering sharply back
///   into a snug wrist cuff.
/// - [BasicSleeveStyle.plieguesAccordion]: Pixel-inspired hero **Pliegues
///   Sleeve** from TailorTrix's uploaded screenshot
///   (`media_1797831767522_15225399.jpg`): sleek fitted upper sleeve dropping
///   into a lush symmetrical pleated lower accordion balloon with 5 curved
///   vertical fold ribs & a tall tapered wrist cuff!
class S6LanternPlieguesSpec {
  const S6LanternPlieguesSpec._();

  static bool handles(BasicSleeveStyle style) =>
      style == BasicSleeveStyle.balloonBulb ||
      style == BasicSleeveStyle.lantern ||
      style == BasicSleeveStyle.plieguesAccordion;

  /// Pure-white TailorTrix paired sleeve card flat for S6.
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

      if (style == BasicSleeveStyle.plieguesAccordion) {
        // Exact TailorTrix Pliegues picker icon: slender upper arm -> pleated bulb -> tall cuff
        canvas.rotate(-0.16);
        final upper = Path()
          ..moveTo(-unit * 0.044, -unit * 0.36)
          ..cubicTo(
            unit * 0.030,
            -unit * 0.38,
            unit * 0.072,
            -unit * 0.28,
            unit * 0.068,
            -unit * 0.06,
          )
          ..lineTo(-unit * 0.048, -unit * 0.06)
          ..close();
        canvas.drawPath(upper, fill);
        canvas.drawPath(upper, ink);

        final bulb = Path()
          ..moveTo(-unit * 0.048, -unit * 0.06)
          ..lineTo(unit * 0.068, -unit * 0.06)
          ..cubicTo(
            unit * 0.215,
            unit * 0.01,
            unit * 0.225,
            unit * 0.16,
            unit * 0.060,
            unit * 0.225,
          )
          ..lineTo(-unit * 0.042, unit * 0.225)
          ..cubicTo(
            -unit * 0.195,
            unit * 0.16,
            -unit * 0.185,
            unit * 0.01,
            -unit * 0.048,
            -unit * 0.06,
          )
          ..close();
        canvas.drawPath(bulb, fill);
        for (final (ctrlX, topX, botX) in const [
          (-0.125, -0.028, -0.024),
          (-0.055, -0.008, -0.006),
          (0.012, 0.010, 0.010),
          (0.078, 0.030, 0.026),
          (0.145, 0.050, 0.044),
        ]) {
          canvas.drawPath(
            Path()
              ..moveTo(unit * topX, -unit * 0.056)
              ..quadraticBezierTo(unit * ctrlX, unit * 0.085, unit * botX, unit * 0.220),
            fold,
          );
        }
        canvas.drawPath(bulb, ink);

        // Tall tapered cuff trapezoid
        final cuff = Path()
          ..moveTo(-unit * 0.042, unit * 0.225)
          ..lineTo(unit * 0.060, unit * 0.225)
          ..lineTo(unit * 0.044, unit * 0.365)
          ..lineTo(-unit * 0.026, unit * 0.365)
          ..close();
        canvas.drawPath(cuff, fill);
        canvas.drawPath(cuff, ink);
      } else if (style == BasicSleeveStyle.lantern) {
        // Two-piece architectural lantern flaring to mid-arm diamond ridge
        canvas.rotate(-0.16);
        final midY = unit * 0.06;
        final upper = Path()
          ..moveTo(-unit * 0.046, -unit * 0.34)
          ..cubicTo(
            unit * 0.038,
            -unit * 0.37,
            unit * 0.095,
            -unit * 0.22,
            unit * 0.175,
            midY,
          )
          ..lineTo(-unit * 0.135, midY)
          ..lineTo(-unit * 0.054, -unit * 0.12)
          ..close();
        canvas.drawPath(upper, fill);
        canvas.drawPath(upper, ink);

        final lower = Path()
          ..moveTo(-unit * 0.135, midY)
          ..lineTo(unit * 0.175, midY)
          ..lineTo(unit * 0.062, unit * 0.28)
          ..lineTo(-unit * 0.042, unit * 0.28)
          ..close();
        canvas.drawPath(lower, fill);
        canvas.drawPath(lower, ink);

        // Snug lower cuff band
        final cuff = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(unit * 0.010, unit * 0.312), width: unit * 0.106, height: unit * 0.062),
          Radius.circular(1.3 * strokeScale),
        );
        canvas.drawRRect(cuff, fill);
        canvas.drawRRect(cuff, ink);
        // Subtle seam accent along mid-lantern ridge
        canvas.drawLine(Offset(-unit * 0.125, midY - unit * 0.018), Offset(unit * 0.165, midY - unit * 0.018), fold);
      } else {
        // Balloon (Bulb): short plump rounded bulb gathered into slim elastic cuff
        canvas.rotate(-0.18);
        final bulb = Path()
          ..moveTo(-unit * 0.055, -unit * 0.25)
          ..cubicTo(
            unit * 0.065,
            -unit * 0.28,
            unit * 0.215,
            -unit * 0.06,
            unit * 0.175,
            unit * 0.12,
          )
          ..cubicTo(
            unit * 0.155,
            unit * 0.20,
            unit * 0.115,
            unit * 0.22,
            unit * 0.075,
            unit * 0.22,
          )
          ..lineTo(-unit * 0.065, unit * 0.22)
          ..cubicTo(
            -unit * 0.145,
            unit * 0.21,
            -unit * 0.165,
            unit * 0.04,
            -unit * 0.055,
            -unit * 0.25,
          )
          ..close();
        canvas.drawPath(bulb, fill);
        for (final (ctrlX, botX) in const [(-0.08, -0.04), (-0.01, 0.00), (0.06, 0.03), (0.13, 0.055)]) {
          canvas.drawPath(
            Path()
              ..moveTo(unit * (ctrlX * 0.25), -unit * 0.21)
              ..quadraticBezierTo(unit * ctrlX, unit * 0.08, unit * botX, unit * 0.21),
            fold,
          );
        }
        canvas.drawPath(bulb, ink);
        final cuff = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(unit * 0.005, unit * 0.252), width: unit * 0.142, height: unit * 0.060),
          Radius.circular(1.3 * strokeScale),
        );
        canvas.drawRRect(cuff, fill);
        canvas.drawRRect(cuff, ink);
      }

      canvas.restore();
    }
  }

  /// Paints attached **Batch S6** sleeves onto [ThreeDartSpec]'s exact
  /// pixel-verified shoulder tip & armhole seam.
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

    void drawDownBand(Offset c0, Offset c1, double depthFrac, {double taper = 1.0}) {
      final d = c1 - c0;
      final n = Offset(sign * d.dy, -sign * d.dx);
      final nLen = math.max(1.0, n.distance);
      final step = (n / nLen) * (h * depthFrac);
      final mid = (c0 + c1) * 0.5 + step;
      final halfVec = (c1 - c0) * (0.5 * taper);
      final band = Path()
        ..moveTo(c0.dx, c0.dy)
        ..lineTo(c1.dx, c1.dy)
        ..lineTo(mid.dx + halfVec.dx, mid.dy + halfVec.dy)
        ..lineTo(mid.dx - halfVec.dx, mid.dy - halfVec.dy)
        ..close();
      canvas.drawPath(band, fill);
      canvas.drawPath(band, ink);
    }

    if (style == BasicSleeveStyle.plieguesAccordion) {
      // Exact TailorTrix Pliegues hero sleeve (`media_1797831767522_15225399.jpg`):
      // 1) Sleek fitted upper sleeve from shoulder down to elbow join
      final jOuter = Offset(shX + sign * h * 0.315, shY + h * 0.435);
      final jInner = Offset(armX + sign * h * 0.145, armY + h * 0.125);
      final upper = Path()
        ..moveTo(shX - sign * 1.0, shY)
        ..cubicTo(
          shX + sign * h * 0.18,
          shY + h * 0.02,
          shX + sign * h * 0.25,
          shY + h * 0.18,
          jOuter.dx,
          jOuter.dy,
        )
        ..lineTo(jInner.dx, jInner.dy)
        ..lineTo(armX, armY)
        ..close();
      canvas.drawPath(upper, fill);
      canvas.drawPath(upper, ink);

      // 2) Dramatic wide pleated accordion balloon between elbow & tall wrist cuff
      final cOuter = Offset(shX + sign * h * 0.555, shY + h * 1.060);
      final cInner = Offset(shX + sign * h * 0.405, shY + h * 1.115);

      // Compute perpendicular axis for symmetrical wide accordion swell
      final jMid = (jOuter + jInner) * 0.5;
      final cMid = (cOuter + cInner) * 0.5;
      final axis = cMid - jMid;
      final aLen = math.max(1.0, axis.distance);
      final axU = axis / aLen;
      final outN = Offset(sign * axU.dy, -sign * axU.dx); // points strictly outward from body?
      // Verify outward direction explicitly via sign against arm center:
      final perp = (outN.dx * sign > 0) ? outN : -outN;
      final midBulge = (jMid + cMid) * 0.5;
      final outerPeak = midBulge + perp * (h * 0.295);
      final innerPeak = midBulge - perp * (h * 0.255);

      final bulb = Path()
        ..moveTo(jOuter.dx, jOuter.dy)
        ..cubicTo(
          jOuter.dx + perp.dx * h * 0.22 + axU.dx * h * 0.06,
          jOuter.dy + perp.dy * h * 0.22 + axU.dy * h * 0.06,
          outerPeak.dx + axU.dx * h * 0.20,
          outerPeak.dy + axU.dy * h * 0.20,
          cOuter.dx,
          cOuter.dy,
        )
        ..lineTo(cInner.dx, cInner.dy)
        ..cubicTo(
          innerPeak.dx + axU.dx * h * 0.20,
          innerPeak.dy + axU.dy * h * 0.20,
          jInner.dx - perp.dx * h * 0.20 + axU.dx * h * 0.06,
          jInner.dy - perp.dy * h * 0.20 + axU.dy * h * 0.06,
          jInner.dx,
          jInner.dy,
        )
        ..close();
      canvas.drawPath(bulb, fill);

      // 5 crisp curved accordion slice ribs radiating across the balloon
      for (final t in const [0.16, 0.34, 0.50, 0.66, 0.84]) {
        final sPt = Offset.lerp(jOuter, jInner, t)!;
        final ePt = Offset.lerp(cOuter, cInner, t)!;
        final swell = (0.5 - t) * 2.0; // +1 at outer, -1 at inner
        final ctrl = (sPt + ePt) * 0.5 + perp * (swell * h * 0.22);
        canvas.drawPath(
          Path()
            ..moveTo(sPt.dx, sPt.dy + 1)
            ..quadraticBezierTo(ctrl.dx, ctrl.dy, ePt.dx, ePt.dy - 1),
          fold,
        );
      }

      canvas.drawPath(bulb, ink);

      // 3) Tall tapered TailorTrix wrist cuff
      drawDownBand(cOuter, cInner, 0.165, taper: 0.72);
      return;
    }

    if (style == BasicSleeveStyle.lantern) {
      // Structured two-piece architectural lantern sleeve (elbow flare seam -> tapered cuff)
      final rOuter = Offset(shX + sign * h * 0.560, shY + h * 0.690);
      final rInner = Offset(shX + sign * h * 0.135, shY + h * 0.865);
      final cOuter = Offset(shX + sign * h * 0.595, shY + h * 1.130);
      final cInner = Offset(shX + sign * h * 0.455, shY + h * 1.185);

      final upper = Path()
        ..moveTo(shX - sign * 1.2, shY)
        ..cubicTo(
          shX + sign * h * 0.22,
          shY + h * 0.02,
          shX + sign * h * 0.36,
          shY + h * 0.28,
          rOuter.dx,
          rOuter.dy,
        )
        ..lineTo(rInner.dx, rInner.dy)
        ..lineTo(armX, armY)
        ..close();
      canvas.drawPath(upper, fill);
      canvas.drawPath(upper, ink);

      final lower = Path()
        ..moveTo(rOuter.dx, rOuter.dy)
        ..lineTo(cOuter.dx, cOuter.dy)
        ..lineTo(cInner.dx, cInner.dy)
        ..lineTo(rInner.dx, rInner.dy)
        ..close();
      canvas.drawPath(lower, fill);
      // Delicate center-arm crease tick along lantern seam
      canvas.drawLine(
        Offset.lerp(rOuter, rInner, 0.08)! - Offset(0, h * 0.015),
        Offset.lerp(rOuter, rInner, 0.92)! - Offset(0, h * 0.015),
        fold,
      );
      canvas.drawPath(lower, ink);

      drawDownBand(cOuter, cInner, 0.072);
      return;
    }

    // --- BALLOON (BULB): lush rounded elbow-length bulb gathered into slim elastic cuff ---
    final cOuter = Offset(shX + sign * h * 0.435, shY + h * 0.720);
    final cInner = Offset(shX + sign * h * 0.255, shY + h * 0.805);
    final bulb = Path()
      ..moveTo(shX - sign * 1.2, shY)
      ..cubicTo(
        shX + sign * h * 0.26,
        shY - h * 0.02,
        shX + sign * h * 0.60,
        shY + h * 0.44,
        cOuter.dx,
        cOuter.dy,
      )
      ..lineTo(cInner.dx, cInner.dy)
      ..cubicTo(
        shX + sign * h * 0.08,
        shY + h * 0.76,
        shX + sign * h * 0.02,
        shY + h * 0.54,
        armX,
        armY,
      )
      ..close();
    canvas.drawPath(bulb, fill);

    for (final (sxF, cxF, tCuff) in const [
      (0.08, 0.16, 0.80),
      (0.14, 0.30, 0.56),
      (0.19, 0.44, 0.32),
      (0.24, 0.52, 0.14),
    ]) {
      final ePt = Offset.lerp(cOuter, cInner, tCuff)!;
      canvas.drawPath(
        Path()
          ..moveTo(shX + sign * h * sxF, shY + h * (0.20 + (1 - tCuff) * 0.08))
          ..quadraticBezierTo(
            shX + sign * h * cxF,
            shY + h * 0.58,
            ePt.dx,
            ePt.dy - 1,
          ),
        fold,
      );
    }

    canvas.drawPath(bulb, ink);
    drawDownBand(cOuter, cInner, 0.062);
  }
}
