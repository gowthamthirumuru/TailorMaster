import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import '../flat_kit_core.dart';
import 'three_dart_spec.dart';

/// Hand-crafted **Batch S10 TailorTrix-exact 2D specs** for the **Flutter &
/// Ruffle Sleeve Family**:
///
/// - [BasicSleeveStyle.angel]: Soft billowing draped angel-wing sleeve with
///   curved open diagonal hem & sweeping drape folds.
/// - [BasicSleeveStyle.flutterButterfly]: Short airy butterfly wing sweeping
///   outward in a delicate scalloped sinusoidal ruffle edge.
/// - [BasicSleeveStyle.singleRuffleFrill]: Neat fitted upper sleeve base
///   finished with one lush undulating gathered ruffle frill.
/// - [BasicSleeveStyle.doubleMultiTierRuffle]: Two stacked cascading wavy
///   ruffle tiers with subtle lower-tier tint for instant depth clarity.
class S10FlutterRuffleSpec {
  const S10FlutterRuffleSpec._();

  static const Color tierTint = Color(0xFFDCE8F3);

  static bool handles(BasicSleeveStyle style) =>
      style == BasicSleeveStyle.angel ||
      style == BasicSleeveStyle.flutterButterfly ||
      style == BasicSleeveStyle.singleRuffleFrill ||
      style == BasicSleeveStyle.doubleMultiTierRuffle;

  /// Pure-white TailorTrix paired sleeve card flat for all 4 Flutter/Ruffle styles.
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
      canvas.translate(cx + s * w * 0.215, cy);
      if (s < 0) canvas.scale(-1.0, 1.0);
      canvas.rotate(-0.20);

      if (style == BasicSleeveStyle.angel) {
        // Graceful soft angel wing draping outward into curved diagonal open hem
        final p = Path()
          ..moveTo(-unit * 0.048, -unit * 0.24)
          ..cubicTo(
            unit * 0.075,
            -unit * 0.26,
            unit * 0.195,
            -unit * 0.02,
            unit * 0.225,
            unit * 0.18,
          )
          ..quadraticBezierTo(unit * 0.105, unit * 0.26, unit * 0.015, unit * 0.14)
          ..quadraticBezierTo(-unit * 0.045, unit * 0.18, -unit * 0.075, unit * 0.04)
          ..cubicTo(-unit * 0.085, -unit * 0.06, -unit * 0.072, -unit * 0.16, -unit * 0.048, -unit * 0.24)
          ..close();
        canvas.drawPath(p, fill);
        canvas.drawPath(
          Path()
            ..moveTo(-unit * 0.015, -unit * 0.18)
            ..quadraticBezierTo(unit * 0.08, unit * 0.00, unit * 0.135, unit * 0.19),
          fold,
        );
        canvas.drawPath(
          Path()
            ..moveTo(-unit * 0.040, -unit * 0.12)
            ..quadraticBezierTo(unit * 0.01, unit * 0.02, unit * 0.032, unit * 0.14),
          fold,
        );
        canvas.drawPath(p, ink);
      } else if (style == BasicSleeveStyle.flutterButterfly) {
        // Airy butterfly wing fanning outward with scalloped undulating edge
        final p = Path()
          ..moveTo(-unit * 0.050, -unit * 0.20)
          ..cubicTo(
            unit * 0.085,
            -unit * 0.24,
            unit * 0.225,
            -unit * 0.06,
            unit * 0.230,
            unit * 0.09,
          )
          ..quadraticBezierTo(unit * 0.175, unit * 0.155, unit * 0.115, unit * 0.105)
          ..quadraticBezierTo(unit * 0.060, unit * 0.170, unit * 0.000, unit * 0.115)
          ..quadraticBezierTo(-unit * 0.055, unit * 0.150, -unit * 0.090, unit * 0.065)
          ..cubicTo(-unit * 0.090, -unit * 0.03, -unit * 0.075, -unit * 0.14, -unit * 0.050, -unit * 0.20)
          ..close();
        canvas.drawPath(p, fill);
        for (final (ex, ey) in const [(0.14, 0.11), (0.04, 0.12), (-0.04, 0.09)]) {
          canvas.drawPath(
            Path()
              ..moveTo(-unit * 0.01, -unit * 0.16)
              ..quadraticBezierTo(unit * (ex * 0.55), -unit * 0.02, unit * ex, unit * ey),
            fold,
          );
        }
        canvas.drawPath(p, ink);
      } else if (style == BasicSleeveStyle.singleRuffleFrill) {
        // Short sleeve cap + single lush rippling ruffle frill
        final upper = Path()
          ..moveTo(-unit * 0.048, -unit * 0.25)
          ..cubicTo(unit * 0.048, -unit * 0.27, unit * 0.105, -unit * 0.14, unit * 0.098, -unit * 0.02)
          ..lineTo(-unit * 0.060, -unit * 0.02)
          ..close();
        canvas.drawPath(upper, fill);
        canvas.drawPath(upper, ink);

        final frill = Path()
          ..moveTo(-unit * 0.060, -unit * 0.02)
          ..lineTo(unit * 0.098, -unit * 0.02)
          ..lineTo(unit * 0.205, unit * 0.19)
          ..quadraticBezierTo(unit * 0.135, unit * 0.250, unit * 0.075, unit * 0.195)
          ..quadraticBezierTo(unit * 0.015, unit * 0.255, -unit * 0.045, unit * 0.198)
          ..quadraticBezierTo(-unit * 0.105, unit * 0.245, -unit * 0.160, unit * 0.185)
          ..close();
        canvas.drawPath(frill, fill);
        for (final (sx, ex) in const [(-0.02, -0.045), (0.02, 0.015), (0.06, 0.075)]) {
          canvas.drawLine(Offset(unit * sx, -unit * 0.01), Offset(unit * ex, unit * 0.190), fold);
        }
        canvas.drawPath(frill, ink);
      } else {
        // Double / Multi-Tier Ruffle: short cap + twin cascading wavy ruffle tiers
        final upper = Path()
          ..moveTo(-unit * 0.046, -unit * 0.30)
          ..cubicTo(unit * 0.042, -unit * 0.32, unit * 0.094, -unit * 0.19, unit * 0.088, -unit * 0.08)
          ..lineTo(-unit * 0.056, -unit * 0.08)
          ..close();
        canvas.drawPath(upper, fill);
        canvas.drawPath(upper, ink);

        // Lower ruffle tier (tinted subtly behind upper ruffle)
        final lower = Path()
          ..moveTo(-unit * 0.095, unit * 0.04)
          ..lineTo(unit * 0.125, unit * 0.04)
          ..lineTo(unit * 0.215, unit * 0.25)
          ..quadraticBezierTo(unit * 0.145, unit * 0.310, unit * 0.080, unit * 0.255)
          ..quadraticBezierTo(unit * 0.015, unit * 0.315, -unit * 0.050, unit * 0.258)
          ..quadraticBezierTo(-unit * 0.115, unit * 0.305, -unit * 0.175, unit * 0.245)
          ..close();
        canvas.drawPath(lower, Paint()..color = tierTint.withValues(alpha: 0.60));
        for (final ex in const [-0.050, 0.015, 0.080]) {
          canvas.drawLine(Offset(unit * (ex * 0.7), unit * 0.05), Offset(unit * ex, unit * 0.250), fold);
        }
        canvas.drawPath(lower, ink);

        // Upper overlapping ruffle tier
        final mid = Path()
          ..moveTo(-unit * 0.056, -unit * 0.08)
          ..lineTo(unit * 0.088, -unit * 0.08)
          ..lineTo(unit * 0.195, unit * 0.12)
          ..quadraticBezierTo(unit * 0.128, unit * 0.175, unit * 0.068, unit * 0.122)
          ..quadraticBezierTo(unit * 0.008, unit * 0.180, -unit * 0.052, unit * 0.125)
          ..quadraticBezierTo(-unit * 0.112, unit * 0.170, -unit * 0.160, unit * 0.115)
          ..close();
        canvas.drawPath(mid, fill);
        for (final ex in const [-0.052, 0.008, 0.068]) {
          canvas.drawLine(Offset(unit * (ex * 0.6), -unit * 0.07), Offset(unit * ex, unit * 0.118), fold);
        }
        canvas.drawPath(mid, ink);
      }

      canvas.restore();
    }
  }

  /// Paints attached **Batch S10** Flutter & Ruffle sleeves onto [ThreeDartSpec].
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

    void drawScallopHem(Path p, Offset hOut, Offset hIn, double waveDepth) {
      final p1 = Offset.lerp(hOut, hIn, 0.33)!;
      final p2 = Offset.lerp(hOut, hIn, 0.67)!;
      final n = Offset(sign * (hIn.dy - hOut.dy), -sign * (hIn.dx - hOut.dx));
      final nu = n / math.max(1.0, n.distance);
      final c1 = Offset.lerp(hOut, p1, 0.5)! + nu * waveDepth;
      final c2 = Offset.lerp(p1, p2, 0.5)! + nu * (waveDepth * 1.15);
      final c3 = Offset.lerp(p2, hIn, 0.5)! + nu * waveDepth;
      p
        ..quadraticBezierTo(c1.dx, c1.dy, p1.dx, p1.dy)
        ..quadraticBezierTo(c2.dx, c2.dy, p2.dx, p2.dy)
        ..quadraticBezierTo(c3.dx, c3.dy, hIn.dx, hIn.dy);
    }

    if (style == BasicSleeveStyle.angel || style == BasicSleeveStyle.flutterButterfly) {
      final isButterfly = style == BasicSleeveStyle.flutterButterfly;
      final hOut = Offset(shX + sign * h * (isButterfly ? 0.46 : 0.48), shY + h * (isButterfly ? 0.42 : 0.56));
      final hIn = Offset(armX + sign * h * (isButterfly ? 0.04 : 0.08), armY + h * (isButterfly ? 0.14 : 0.25));
      final p = Path()
        ..moveTo(shX - sign * 1.2, shY)
        ..cubicTo(
          shX + sign * h * (isButterfly ? 0.24 : 0.22),
          shY - h * 0.01,
          shX + sign * h * (isButterfly ? 0.40 : 0.38),
          shY + h * 0.18,
          hOut.dx,
          hOut.dy,
        );
      drawScallopHem(p, hOut, hIn, h * (isButterfly ? 0.060 : 0.048));
      p
        ..lineTo(armX, armY)
        ..close();
      canvas.drawPath(p, fill);
      for (final t in const [0.33, 0.67]) {
        final e = Offset.lerp(hOut, hIn, t)!;
        canvas.drawPath(
          Path()
            ..moveTo(shX + sign * h * (0.04 + (1 - t) * 0.06), shY + h * (0.04 + t * 0.12))
            ..quadraticBezierTo((shX + e.dx) * 0.5, (shY + e.dy) * 0.5, e.dx, e.dy),
          fold,
        );
      }
      canvas.drawPath(p, ink);
      return;
    }

    // --- SINGLE RUFFLE FRILL & DOUBLE / MULTI-TIER RUFFLE ---
    final isDouble = style == BasicSleeveStyle.doubleMultiTierRuffle;
    final jOut = Offset(shX + sign * h * 0.265, shY + h * 0.335);
    final jIn = Offset(armX + sign * h * 0.075, armY + h * 0.065);
    final upper = Path()
      ..moveTo(shX - sign * 1.2, shY)
      ..cubicTo(shX + sign * h * 0.16, shY + h * 0.02, shX + sign * h * 0.22, shY + h * 0.14, jOut.dx, jOut.dy)
      ..lineTo(jIn.dx, jIn.dy)
      ..lineTo(armX, armY)
      ..close();
    canvas.drawPath(upper, fill);
    canvas.drawPath(upper, ink);

    if (isDouble) {
      final lOut = Offset(shX + sign * h * 0.590, shY + h * 0.805);
      final lIn = Offset(shX + sign * h * 0.185, shY + h * 0.960);
      final lower = Path()
        ..moveTo(jOut.dx - sign * h * 0.015, jOut.dy + h * 0.14)
        ..lineTo(lOut.dx, lOut.dy);
      drawScallopHem(lower, lOut, lIn, h * 0.058);
      lower
        ..lineTo(jIn.dx + sign * h * 0.015, jIn.dy + h * 0.14)
        ..close();
      canvas.drawPath(lower, Paint()..color = Color.alphaBlend(tierTint.withValues(alpha: 0.48), fillColor));
      for (final t in const [0.33, 0.67]) {
        canvas.drawLine(
          Offset.lerp(jOut, jIn, t)! + Offset(0, h * 0.14),
          Offset.lerp(lOut, lIn, t)!,
          fold,
        );
      }
      canvas.drawPath(lower, ink);
    }

    final mOut = Offset(shX + sign * h * 0.535, shY + h * (isDouble ? 0.595 : 0.640));
    final mIn = Offset(shX + sign * h * 0.155, shY + h * (isDouble ? 0.740 : 0.785));
    final frill = Path()
      ..moveTo(jOut.dx, jOut.dy)
      ..lineTo(mOut.dx, mOut.dy);
    drawScallopHem(frill, mOut, mIn, h * 0.055);
    frill
      ..lineTo(jIn.dx, jIn.dy)
      ..close();
    canvas.drawPath(frill, fill);
    for (final t in const [0.33, 0.67]) {
      canvas.drawLine(Offset.lerp(jOut, jIn, t)!, Offset.lerp(mOut, mIn, t)!, fold);
    }
    canvas.drawPath(frill, ink);
  }
}
