import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import '../flat_kit_core.dart';
import 'three_dart_spec.dart';

/// Hand-crafted **Batch S8 TailorTrix-exact 2D specs** for **Tie & Smocked
/// Sleeve Styles**:
///
/// - [BasicSleeveStyle.bowTieCuff]: Crisp elbow-length sleeve with small
///   outer cuff notch slit, slim tie band & sculpted double-loop ribbon bow
///   with fluttering angled tails!
/// - [BasicSleeveStyle.smockedElastic]: Softly billowing gathered elbow sleeve
///   cinched by a 3-row **shirred/smocked elastic cuff** with delicate wavy
///   ruffle hem flare underneath.
class S8BowSmockedSpec {
  const S8BowSmockedSpec._();

  static const Color bowTint = Color(0xFFF6D9DF);
  static const Color smockTint = Color(0xFFDCE8F3);
  static const Color goldTrim = Color(0xFF9E741E);

  static bool handles(BasicSleeveStyle style) =>
      style == BasicSleeveStyle.bowTieCuff ||
      style == BasicSleeveStyle.smockedElastic;

  /// Pure-white TailorTrix paired sleeve card flat for S8.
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
      canvas.rotate(-0.20);

      if (style == BasicSleeveStyle.bowTieCuff) {
        // Tapered elbow sleeve + narrow cuff tie band + crisp ribbon bow
        final slv = Path()
          ..moveTo(-unit * 0.046, -unit * 0.28)
          ..cubicTo(
            unit * 0.036,
            -unit * 0.30,
            unit * 0.098,
            -unit * 0.16,
            unit * 0.096,
            -unit * 0.02,
          )
          ..lineTo(unit * 0.072, unit * 0.22)
          ..lineTo(-unit * 0.056, unit * 0.22)
          ..close();
        canvas.drawPath(slv, fill);
        // Tiny keyhole slit notch above bow knot
        canvas.drawLine(Offset(unit * 0.042, unit * 0.10), Offset(unit * 0.042, unit * 0.22), fold);
        canvas.drawPath(slv, ink);

        // Slim tie band cuff
        final band = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(unit * 0.008, unit * 0.236), width: unit * 0.132, height: unit * 0.036),
          Radius.circular(1.1 * strokeScale),
        );
        canvas.drawRRect(band, Paint()..color = bowTint.withValues(alpha: 0.72));
        canvas.drawRRect(band, ink);

        // Sculpted twin-loop bow & hanging angled tails at outer wrist edge
        _paintRibbonBow(
          canvas,
          Offset(unit * 0.058, unit * 0.236),
          unit * 0.115,
          strokeScale: strokeScale,
          bowFill: bowTint,
        );
      } else {
        // Smocked Elastic: billowy gathered sleeve + 3 shirring rows + fluted mini ruffle hem
        final slv = Path()
          ..moveTo(-unit * 0.048, -unit * 0.28)
          ..cubicTo(
            unit * 0.050,
            -unit * 0.31,
            unit * 0.155,
            -unit * 0.08,
            unit * 0.118,
            unit * 0.08,
          )
          ..quadraticBezierTo(unit * 0.096, unit * 0.13, unit * 0.074, unit * 0.16)
          ..lineTo(-unit * 0.064, unit * 0.16)
          ..quadraticBezierTo(-unit * 0.088, unit * 0.08, -unit * 0.088, -unit * 0.04)
          ..cubicTo(
            -unit * 0.088,
            -unit * 0.15,
            -unit * 0.072,
            -unit * 0.23,
            -unit * 0.048,
            -unit * 0.28,
          )
          ..close();
        canvas.drawPath(slv, fill);
        for (final (cxF, exF) in const [(-0.04, -0.025), (0.015, 0.008), (0.075, 0.042)]) {
          canvas.drawPath(
            Path()
              ..moveTo(unit * (exF * 0.7), -unit * 0.24)
              ..quadraticBezierTo(unit * cxF, -unit * 0.02, unit * exF, unit * 0.15),
            fold,
          );
        }
        canvas.drawPath(slv, ink);

        // Shirred 3-row smocked elastic cuff band
        final smockRect = Rect.fromLTRB(-unit * 0.068, unit * 0.16, unit * 0.078, unit * 0.265);
        canvas.drawRect(smockRect, Paint()..color = smockTint.withValues(alpha: 0.72));
        for (final f in const [0.25, 0.50, 0.75]) {
          final ry = smockRect.top + smockRect.height * f;
          canvas.drawLine(Offset(smockRect.left + 1, ry), Offset(smockRect.right - 1, ry), fold);
        }
        canvas.drawRect(smockRect, ink);

        // Tiny wavy elastic ruffle frill below smocked band
        final frill = Path()
          ..moveTo(smockRect.left, smockRect.bottom)
          ..lineTo(smockRect.right, smockRect.bottom)
          ..lineTo(smockRect.right + unit * 0.024, smockRect.bottom + unit * 0.056)
          ..quadraticBezierTo(unit * 0.045, smockRect.bottom + unit * 0.080, unit * 0.005, smockRect.bottom + unit * 0.054)
          ..quadraticBezierTo(-unit * 0.035, smockRect.bottom + unit * 0.080, smockRect.left - unit * 0.024, smockRect.bottom + unit * 0.056)
          ..close();
        canvas.drawPath(frill, fill);
        canvas.drawPath(frill, ink);
      }

      canvas.restore();
    }
  }

  /// Paints attached **Batch S8** sleeves onto [ThreeDartSpec].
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
      ..strokeWidth = 0.90 * strokeScale
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    if (style == BasicSleeveStyle.bowTieCuff) {
      final pOuter = Offset(shX + sign * h * 0.470, shY + h * 0.765);
      final pInner = Offset(pOuter.dx - sign * h * 0.175, pOuter.dy + h * 0.105);
      final pJoin = Offset(shX + sign * h * 0.290, shY + h * 0.265);
      final dSeg = pOuter - pJoin;
      final c2 = pJoin - (dSeg / math.max(1.0, dSeg.distance)) * (h * 0.095);

      final slv = Path()
        ..moveTo(shX - sign * 1.4, shY)
        ..cubicTo(shX + sign * h * 0.165, shY + h * 0.022, c2.dx, c2.dy, pJoin.dx, pJoin.dy)
        ..lineTo(pOuter.dx, pOuter.dy)
        ..lineTo(pInner.dx, pInner.dy)
        ..lineTo(armX, armY)
        ..close();
      canvas.drawPath(slv, fill);
      // Small outer keyhole slit
      final slitBot = Offset.lerp(pOuter, pInner, 0.24)!;
      final slitTop = Offset.lerp(Offset.lerp(pJoin, Offset(armX, armY), 0.24)!, slitBot, 0.78)!;
      canvas.drawLine(slitTop, slitBot, fold);
      canvas.drawPath(slv, ink);

      // Thin blush tie band + crisp double-loop bow at outer edge
      final bandLine = Paint()
        ..color = goldTrim
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.65 * strokeScale
        ..strokeCap = StrokeCap.round
        ..isAntiAlias = true;
      canvas.drawLine(pOuter, pInner, bandLine);
      _paintRibbonBow(
        canvas,
        pOuter,
        h * 0.16,
        strokeScale: strokeScale,
        bowFill: bowTint,
      );
      return;
    }

    // --- SMOCKED ELASTIC: billowing elbow sleeve + 3-row shirred cuff + mini ruffle ---
    final cOuter = Offset(shX + sign * h * 0.455, shY + h * 0.700);
    final cInner = Offset(cOuter.dx - sign * h * 0.185, cOuter.dy + h * 0.105);
    final slv = Path()
      ..moveTo(shX - sign * 1.2, shY)
      ..cubicTo(shX + sign * h * 0.24, shY + h * 0.00, shX + sign * h * 0.56, shY + h * 0.42, cOuter.dx, cOuter.dy)
      ..lineTo(cInner.dx, cInner.dy)
      ..cubicTo(shX + sign * h * 0.10, shY + h * 0.72, shX + sign * h * 0.04, shY + h * 0.50, armX, armY)
      ..close();
    canvas.drawPath(slv, fill);
    for (final (sxF, cxF, tCuff) in const [(0.10, 0.20, 0.74), (0.16, 0.34, 0.48), (0.22, 0.46, 0.22)]) {
      final ePt = Offset.lerp(cOuter, cInner, tCuff)!;
      canvas.drawPath(
        Path()
          ..moveTo(shX + sign * h * sxF, shY + h * (0.20 + (1 - tCuff) * 0.08))
          ..quadraticBezierTo(shX + sign * h * cxF, shY + h * 0.52, ePt.dx, ePt.dy - 1),
        fold,
      );
    }
    canvas.drawPath(slv, ink);

    // 3-row smocked elastic cuff band pointing downward along the arm
    final d = cInner - cOuter;
    final n = Offset(sign * d.dy, -sign * d.dx);
    final nu = n / math.max(1.0, n.distance);
    final bOuter = cOuter + nu * (h * 0.125);
    final bInner = cInner + nu * (h * 0.125);
    final smock = Path()
      ..moveTo(cOuter.dx, cOuter.dy)
      ..lineTo(cInner.dx, cInner.dy)
      ..lineTo(bInner.dx, bInner.dy)
      ..lineTo(bOuter.dx, bOuter.dy)
      ..close();
    canvas.drawPath(smock, Paint()..color = smockTint.withValues(alpha: 0.65));
    for (final f in const [0.25, 0.50, 0.75]) {
      canvas.drawLine(
        Offset.lerp(cOuter, bOuter, f)!,
        Offset.lerp(cInner, bInner, f)!,
        fold,
      );
    }
    canvas.drawPath(smock, ink);

    // Fluted mini ruffle hem below smocked cuff
    final rOuter = bOuter + nu * (h * 0.075) + Offset(sign * h * 0.032, 0);
    final rInner = bInner + nu * (h * 0.075) - Offset(sign * h * 0.032, 0);
    final rMid = (rOuter + rInner) * 0.5;
    final frill = Path()
      ..moveTo(bOuter.dx, bOuter.dy)
      ..lineTo(bInner.dx, bInner.dy)
      ..lineTo(rInner.dx, rInner.dy)
      ..quadraticBezierTo((rInner.dx + rMid.dx) * 0.5, rMid.dy + h * 0.025, rMid.dx, rMid.dy - h * 0.006)
      ..quadraticBezierTo((rOuter.dx + rMid.dx) * 0.5, rMid.dy + h * 0.025, rOuter.dx, rOuter.dy)
      ..close();
    canvas.drawPath(frill, fill);
    canvas.drawPath(frill, ink);
  }

  static void _paintRibbonBow(
    Canvas canvas,
    Offset center,
    double span, {
    required double strokeScale,
    required Color bowFill,
  }) {
    final fill = Paint()..color = bowFill;
    final ink = Paint()
      ..color = ThreeDartSpec.inkOuter
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25 * strokeScale
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    for (final s in const [-1.0, 1.0]) {
      final loop = Path()
        ..moveTo(center.dx, center.dy)
        ..cubicTo(
          center.dx + s * span * 0.52,
          center.dy - span * 0.42,
          center.dx + s * span * 0.58,
          center.dy + span * 0.22,
          center.dx,
          center.dy,
        )
        ..close();
      canvas.drawPath(loop, fill);
      canvas.drawPath(loop, ink);
      // Angled hanging ribbon tail
      final tail = Path()
        ..moveTo(center.dx, center.dy)
        ..lineTo(center.dx + s * span * 0.42, center.dy + span * 0.62)
        ..lineTo(center.dx + s * span * 0.16, center.dy + span * 0.52)
        ..close();
      canvas.drawPath(tail, fill);
      canvas.drawPath(tail, ink);
    }
    canvas.drawCircle(center, math.max(1.8, span * 0.12), Paint()..color = goldTrim);
  }
}
