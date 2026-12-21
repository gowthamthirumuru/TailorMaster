import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import '../flat_kit_core.dart';
import 'three_dart_spec.dart';

/// Hand-crafted **Batch S7 TailorTrix-exact 2D specs** for the **Tailored
/// Cuffed Sleeve Family** (`bishop`, `shirtCuffed`, `gauntletForearm`):
///
/// - [BasicSleeveStyle.bishop]: Smooth set-in shoulder billowing down to a
///   softly gathered lower forearm held by a crisp wrist cuff (`1.75"`).
/// - [BasicSleeveStyle.shirtCuffed]: Tailored full shirt sleeve with neat
///   tower placket slit, antique-gold button & perpendicular `2.25"` cuff.
/// - [BasicSleeveStyle.gauntletForearm]: Sleek full sleeve anchored into a
///   tall `5.5"` structured forearm gauntlet cuff with 4 gold buttons.
class S7CuffedSleevesSpec {
  const S7CuffedSleevesSpec._();

  static const Color cuffTint = Color(0xFFDCE8F3);
  static const Color goldTrim = Color(0xFF9E741E);

  static bool handles(BasicSleeveStyle style) =>
      style == BasicSleeveStyle.bishop ||
      style == BasicSleeveStyle.shirtCuffed ||
      style == BasicSleeveStyle.gauntletForearm;

  /// Pure-white TailorTrix paired sleeve card flat for S7.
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
    final goldDot = Paint()..color = goldTrim;

    for (final s in const [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(cx + s * w * 0.225, cy);
      if (s < 0) canvas.scale(-1.0, 1.0);
      canvas.rotate(-0.16);

      if (style == BasicSleeveStyle.bishop) {
        // Billowy blouson silhouette swelling toward wrist cuff
        final slv = Path()
          ..moveTo(-unit * 0.044, -unit * 0.36)
          ..cubicTo(
            unit * 0.036,
            -unit * 0.38,
            unit * 0.095,
            -unit * 0.16,
            unit * 0.145,
            unit * 0.18,
          )
          ..cubicTo(
            unit * 0.155,
            unit * 0.27,
            unit * 0.105,
            unit * 0.31,
            unit * 0.052,
            unit * 0.31,
          )
          ..lineTo(-unit * 0.040, unit * 0.31)
          ..cubicTo(
            -unit * 0.095,
            unit * 0.30,
            -unit * 0.095,
            unit * 0.16,
            -unit * 0.068,
            -unit * 0.12,
          )
          ..close();
        canvas.drawPath(slv, fill);
        for (final (ctrlX, endX) in const [(-0.045, -0.02), (0.025, 0.006), (0.095, 0.032)]) {
          canvas.drawPath(
            Path()
              ..moveTo(unit * (endX * 0.6), -unit * 0.06)
              ..quadraticBezierTo(unit * ctrlX, unit * 0.18, unit * endX, unit * 0.30),
            fold,
          );
        }
        canvas.drawPath(slv, ink);
        final cuff = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(unit * 0.006, unit * 0.342), width: unit * 0.098, height: unit * 0.062),
          Radius.circular(1.3 * strokeScale),
        );
        canvas.drawRRect(cuff, fill);
        canvas.drawRRect(cuff, ink);
        canvas.drawCircle(Offset(unit * 0.032, unit * 0.342), 1.4 * strokeScale, goldDot);
      } else if (style == BasicSleeveStyle.shirtCuffed) {
        // Tailored shirt sleeve with wrist pleats, placket slit & structured button cuff
        final slv = Path()
          ..moveTo(-unit * 0.044, -unit * 0.36)
          ..cubicTo(
            unit * 0.032,
            -unit * 0.38,
            unit * 0.088,
            -unit * 0.24,
            unit * 0.086,
            -unit * 0.12,
          )
          ..lineTo(unit * 0.056, unit * 0.26)
          ..lineTo(-unit * 0.038, unit * 0.26)
          ..cubicTo(
            -unit * 0.052,
            unit * 0.08,
            -unit * 0.060,
            -unit * 0.18,
            -unit * 0.044,
            -unit * 0.36,
          )
          ..close();
        canvas.drawPath(slv, fill);
        // Short placket slit & subtle twin wrist pleats
        canvas.drawLine(Offset(unit * 0.022, unit * 0.11), Offset(unit * 0.022, unit * 0.26), fold);
        canvas.drawLine(Offset(-unit * 0.010, unit * 0.19), Offset(-unit * 0.010, unit * 0.26), fold);
        canvas.drawPath(slv, ink);

        // Structured shirt cuff with soft blue tint & antique-gold button
        final cuff = Path()
          ..moveTo(-unit * 0.042, unit * 0.26)
          ..lineTo(unit * 0.060, unit * 0.26)
          ..lineTo(unit * 0.054, unit * 0.365)
          ..lineTo(-unit * 0.036, unit * 0.365)
          ..close();
        canvas.drawPath(cuff, Paint()..color = cuffTint.withValues(alpha: 0.72));
        canvas.drawPath(cuff, ink);
        canvas.drawCircle(Offset(unit * 0.026, unit * 0.312), 1.7 * strokeScale, goldDot);
      } else {
        // Gauntlet Forearm: sleek upper sleeve + tall structured 4-button gauntlet cuff
        final upper = Path()
          ..moveTo(-unit * 0.044, -unit * 0.36)
          ..cubicTo(
            unit * 0.032,
            -unit * 0.38,
            unit * 0.088,
            -unit * 0.24,
            unit * 0.086,
            -unit * 0.12,
          )
          ..lineTo(unit * 0.062, unit * 0.09)
          ..lineTo(-unit * 0.046, unit * 0.09)
          ..close();
        canvas.drawPath(upper, fill);
        canvas.drawPath(upper, ink);

        final cuff = Path()
          ..moveTo(-unit * 0.046, unit * 0.09)
          ..lineTo(unit * 0.062, unit * 0.09)
          ..lineTo(unit * 0.044, unit * 0.365)
          ..lineTo(-unit * 0.028, unit * 0.365)
          ..close();
        canvas.drawPath(cuff, Paint()..color = cuffTint.withValues(alpha: 0.72));
        canvas.drawPath(cuff, ink);
        for (var i = 0; i < 4; i++) {
          final t = 0.18 + i * 0.21;
          final by = unit * (0.09 + t * 0.275);
          final bx = unit * (0.040 - t * 0.015);
          canvas.drawCircle(Offset(bx, by), 1.55 * strokeScale, goldDot);
        }
      }

      canvas.restore();
    }
  }

  /// Paints attached **Batch S7** tailored cuffed sleeves onto [ThreeDartSpec].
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
    final goldDot = Paint()..color = goldTrim;

    Path downBand(Offset c0, Offset c1, double depthFrac, {double taper = 1.0}) {
      final d = c1 - c0;
      final n = Offset(sign * d.dy, -sign * d.dx);
      final nLen = math.max(1.0, n.distance);
      final step = (n / nLen) * (h * depthFrac);
      final mid = (c0 + c1) * 0.5 + step;
      final halfVec = (c1 - c0) * (0.5 * taper);
      return Path()
        ..moveTo(c0.dx, c0.dy)
        ..lineTo(c1.dx, c1.dy)
        ..lineTo(mid.dx + halfVec.dx, mid.dy + halfVec.dy)
        ..lineTo(mid.dx - halfVec.dx, mid.dy - halfVec.dy)
        ..close();
    }

    if (style == BasicSleeveStyle.bishop) {
      final cOuter = Offset(shX + sign * h * 0.620, shY + h * 1.150);
      final cInner = Offset(shX + sign * h * 0.475, shY + h * 1.210);
      final slv = Path()
        ..moveTo(shX - sign * 1.0, shY)
        ..cubicTo(
          shX + sign * h * 0.22,
          shY + h * 0.02,
          shX + sign * h * 0.46,
          shY + h * 0.44,
          shX + sign * h * 0.68,
          shY + h * 0.92,
        )
        ..cubicTo(
          shX + sign * h * 0.72,
          shY + h * 1.08,
          shX + sign * h * 0.68,
          shY + h * 1.14,
          cOuter.dx,
          cOuter.dy,
        )
        ..lineTo(cInner.dx, cInner.dy)
        ..cubicTo(
          shX + sign * h * 0.30,
          shY + h * 1.18,
          shX + sign * h * 0.20,
          shY + h * 0.88,
          armX,
          armY,
        )
        ..close();
      canvas.drawPath(slv, fill);
      for (final (sxF, cxF, tCuff) in const [
        (0.14, 0.34, 0.78),
        (0.20, 0.48, 0.50),
        (0.26, 0.60, 0.24),
      ]) {
        final ePt = Offset.lerp(cOuter, cInner, tCuff)!;
        canvas.drawPath(
          Path()
            ..moveTo(shX + sign * h * sxF, shY + h * (0.48 + (1 - tCuff) * 0.08))
            ..quadraticBezierTo(
              shX + sign * h * cxF,
              shY + h * 0.98,
              ePt.dx,
              ePt.dy - 1,
            ),
          fold,
        );
      }
      canvas.drawPath(slv, ink);
      final band = downBand(cOuter, cInner, 0.078);
      canvas.drawPath(band, fill);
      canvas.drawPath(band, ink);
      canvas.drawCircle(
        Offset.lerp(cOuter, cInner, 0.30)! + Offset(sign * h * 0.02, h * 0.036),
        math.max(1.8, h * 0.018),
        goldDot,
      );
      return;
    }

    // --- SHIRT-CUFFED & GAUNTLET FOREARM: sleek C1-tangent tailored sleeve ---
    final isGauntlet = style == BasicSleeveStyle.gauntletForearm;
    final pOuter = Offset(shX + sign * h * 0.640, shY + h * 1.220);
    final pInner = Offset(pOuter.dx - sign * h * 0.132, pOuter.dy + h * 0.072);
    final pJoin = Offset(shX + sign * h * 0.290, shY + h * 0.265);
    final dSeg = pOuter - pJoin;
    final dLen = math.max(1.0, dSeg.distance);
    final c2 = pJoin - (dSeg / dLen) * (h * 0.095);

    final cuffStartT = isGauntlet ? 0.62 : 0.87;
    final c0 = Offset.lerp(pJoin, pOuter, cuffStartT)!;
    final c1 = Offset.lerp(Offset(armX, armY), pInner, cuffStartT)!;

    final slv = Path()
      ..moveTo(shX - sign * 1.4, shY)
      ..cubicTo(
        shX + sign * h * 0.165,
        shY + h * 0.022,
        c2.dx,
        c2.dy,
        pJoin.dx,
        pJoin.dy,
      )
      ..lineTo(pOuter.dx, pOuter.dy)
      ..lineTo(pInner.dx, pInner.dy)
      ..lineTo(armX, armY)
      ..close();
    canvas.drawPath(slv, fill);

    // Subtle tower placket slit on Shirt-Cuffed sleeve
    if (!isGauntlet) {
      final plBot = Offset.lerp(c0, c1, 0.36)!;
      final plTop = Offset.lerp(
        Offset.lerp(pJoin, Offset(armX, armY), 0.36)!,
        plBot,
        0.72,
      )!;
      canvas.drawLine(plTop, plBot, fold);
    }

    canvas.drawPath(slv, ink);

    // Structured tinted cuff overlay
    final cuff = Path()
      ..moveTo(c0.dx, c0.dy)
      ..lineTo(pOuter.dx, pOuter.dy)
      ..lineTo(pInner.dx, pInner.dy)
      ..lineTo(c1.dx, c1.dy)
      ..close();
    canvas.drawPath(cuff, Paint()..color = cuffTint.withValues(alpha: 0.42));
    canvas.drawPath(cuff, ink);

    if (isGauntlet) {
      for (var i = 0; i < 4; i++) {
        final t = 0.16 + i * 0.22;
        final edgePt = Offset.lerp(c0, pOuter, t)!;
        final inPt = Offset.lerp(c1, pInner, t)!;
        canvas.drawCircle(
          Offset.lerp(edgePt, inPt, 0.28)!,
          math.max(1.7, h * 0.017),
          goldDot,
        );
      }
    } else {
      final m0 = Offset.lerp(c0, pOuter, 0.50)!;
      final m1 = Offset.lerp(c1, pInner, 0.50)!;
      canvas.drawCircle(
        Offset.lerp(m0, m1, 0.36)!,
        math.max(1.9, h * 0.019),
        goldDot,
      );
    }
  }
}
