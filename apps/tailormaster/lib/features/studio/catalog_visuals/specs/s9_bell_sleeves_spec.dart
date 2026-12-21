import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import '../flat_kit_core.dart';
import 'three_dart_spec.dart';

/// Hand-crafted **Batch S9 TailorTrix-exact 2D specs** for the **Bell Flare
/// Sleeve Family**:
///
/// - [BasicSleeveStyle.bell]: Smooth fitted upper arm flaring gracefully into
///   an open undulating trumpet bell hem.
/// - [BasicSleeveStyle.elbowBell]: Fitted straight down to the elbow before
///   blossoming into a dramatic wide structured bell flare!
/// - [BasicSleeveStyle.doubleTieredBell]: Twin overlapping cascaded circular
///   bell tiers with crisp inner shadow tint for instant depth readability.
/// - [BasicSleeveStyle.umbrellaCircular]: Lush 360° **Umbrella / Circular**
///   flounce sweeping radially from the shoulder in rippling wave pleats!
class S9BellSleevesSpec {
  const S9BellSleevesSpec._();

  static const Color tierTint = Color(0xFFDCE8F3);

  static bool handles(BasicSleeveStyle style) =>
      style == BasicSleeveStyle.bell ||
      style == BasicSleeveStyle.elbowBell ||
      style == BasicSleeveStyle.doubleTieredBell ||
      style == BasicSleeveStyle.umbrellaCircular;

  /// Pure-white TailorTrix paired sleeve card flat for all 4 Bell styles.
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
      canvas.rotate(-0.18);

      if (style == BasicSleeveStyle.umbrellaCircular) {
        // Lush undulating circular umbrella flare with radial wave ribs
        final slv = Path()
          ..moveTo(-unit * 0.044, -unit * 0.26)
          ..cubicTo(
            unit * 0.055,
            -unit * 0.28,
            unit * 0.165,
            -unit * 0.06,
            unit * 0.235,
            unit * 0.18,
          )
          ..quadraticBezierTo(unit * 0.165, unit * 0.265, unit * 0.090, unit * 0.215)
          ..quadraticBezierTo(unit * 0.015, unit * 0.285, -unit * 0.055, unit * 0.225)
          ..quadraticBezierTo(-unit * 0.130, unit * 0.275, -unit * 0.195, unit * 0.200)
          ..cubicTo(
            -unit * 0.145,
            unit * 0.02,
            -unit * 0.088,
            -unit * 0.16,
            -unit * 0.044,
            -unit * 0.26,
          )
          ..close();
        canvas.drawPath(slv, fill);
        for (final (endX, endY) in const [(-0.055, 0.215), (0.040, 0.235), (0.120, 0.220)]) {
          canvas.drawPath(
            Path()
              ..moveTo(unit * (endX * 0.22), -unit * 0.20)
              ..quadraticBezierTo(unit * (endX * 0.72), unit * 0.02, unit * endX, unit * endY),
            fold,
          );
        }
        canvas.drawPath(slv, ink);
      } else if (style == BasicSleeveStyle.doubleTieredBell) {
        // Fitted upper sleeve
        final upper = Path()
          ..moveTo(-unit * 0.042, -unit * 0.34)
          ..cubicTo(unit * 0.032, -unit * 0.36, unit * 0.082, -unit * 0.22, unit * 0.072, -unit * 0.04)
          ..lineTo(-unit * 0.046, -unit * 0.04)
          ..close();
        canvas.drawPath(upper, fill);
        canvas.drawPath(upper, ink);

        // Lower bell tier (tinted subtly behind upper tier for instant 2-layer clarity)
        final lower = Path()
          ..moveTo(-unit * 0.085, unit * 0.08)
          ..lineTo(unit * 0.115, unit * 0.08)
          ..lineTo(unit * 0.205, unit * 0.32)
          ..quadraticBezierTo(unit * 0.095, unit * 0.365, unit * 0.012, unit * 0.315)
          ..quadraticBezierTo(-unit * 0.075, unit * 0.365, -unit * 0.165, unit * 0.310)
          ..close();
        canvas.drawPath(lower, Paint()..color = tierTint.withValues(alpha: 0.58));
        canvas.drawLine(Offset(unit * 0.012, unit * 0.10), Offset(unit * 0.012, unit * 0.31), fold);
        canvas.drawPath(lower, ink);

        // Upper cascading bell tier overlapping cleanly over lower tier
        final mid = Path()
          ..moveTo(-unit * 0.046, -unit * 0.04)
          ..lineTo(unit * 0.072, -unit * 0.04)
          ..lineTo(unit * 0.185, unit * 0.175)
          ..quadraticBezierTo(unit * 0.085, unit * 0.220, unit * 0.012, unit * 0.172)
          ..quadraticBezierTo(-unit * 0.065, unit * 0.215, -unit * 0.145, unit * 0.168)
          ..close();
        canvas.drawPath(mid, fill);
        canvas.drawLine(Offset(unit * 0.012, -unit * 0.03), Offset(unit * 0.012, unit * 0.165), fold);
        canvas.drawPath(mid, ink);
      } else {
        final isElbow = style == BasicSleeveStyle.elbowBell;
        final flareStartY = isElbow ? unit * 0.02 : -unit * 0.08;
        final botY = isElbow ? unit * 0.34 : unit * 0.26;
        final flareW = isElbow ? unit * 0.195 : unit * 0.170;

        final slv = Path()
          ..moveTo(-unit * 0.044, -unit * 0.34)
          ..cubicTo(unit * 0.032, -unit * 0.36, unit * 0.086, -unit * 0.22, unit * 0.076, flareStartY)
          ..lineTo(flareW, botY)
          ..quadraticBezierTo(unit * 0.080, botY + unit * 0.055, unit * 0.010, botY + unit * 0.008)
          ..quadraticBezierTo(-unit * 0.060, botY + unit * 0.055, -flareW * 0.80, botY - unit * 0.006)
          ..lineTo(-unit * 0.048, flareStartY)
          ..close();
        canvas.drawPath(slv, fill);
        // Subtle bell-flare join seam & fold ray
        if (isElbow) {
          canvas.drawLine(Offset(-unit * 0.046, flareStartY), Offset(unit * 0.074, flareStartY), fold);
        }
        canvas.drawLine(Offset(unit * 0.012, flareStartY + 2), Offset(unit * 0.010, botY - 1), fold);
        canvas.drawLine(Offset(unit * 0.055, flareStartY + 2), Offset(flareW * 0.62, botY), fold);
        canvas.drawPath(slv, ink);
      }

      canvas.restore();
    }
  }

  /// Paints attached **Batch S9** Bell Flare sleeves onto [ThreeDartSpec].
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

    void drawWaveHem(Path p, Offset hOut, Offset hIn, double waveDepth) {
      final m = (hOut + hIn) * 0.5;
      final q1 = Offset.lerp(hOut, m, 0.5)!;
      final q2 = Offset.lerp(m, hIn, 0.5)!;
      final n = Offset(sign * (hIn.dy - hOut.dy), -sign * (hIn.dx - hOut.dx));
      final nu = n / math.max(1.0, n.distance);
      p
        ..quadraticBezierTo(q1.dx + nu.dx * waveDepth, q1.dy + nu.dy * waveDepth, m.dx - nu.dx * waveDepth * 0.25, m.dy - nu.dy * waveDepth * 0.25)
        ..quadraticBezierTo(q2.dx + nu.dx * waveDepth, q2.dy + nu.dy * waveDepth, hIn.dx, hIn.dy);
    }

    if (style == BasicSleeveStyle.umbrellaCircular) {
      // Dramatic radial rippling umbrella flounce (kept neatly inside frame!)
      final hOut = Offset(shX + sign * h * 0.565, shY + h * 0.720);
      final hIn = Offset(armX - sign * h * 0.015, armY + h * 0.425);
      final p = Path()
        ..moveTo(shX - sign * 1.2, shY)
        ..cubicTo(shX + sign * h * 0.28, shY + h * 0.03, shX + sign * h * 0.50, shY + h * 0.34, hOut.dx, hOut.dy);
      drawWaveHem(p, hOut, hIn, h * 0.068);
      p
        ..quadraticBezierTo(armX - sign * h * 0.04, armY + h * 0.16, armX, armY)
        ..close();
      canvas.drawPath(p, fill);
      for (final t in const [0.24, 0.50, 0.76]) {
        final e = Offset.lerp(hOut, hIn, t)!;
        canvas.drawPath(
          Path()
            ..moveTo(shX + sign * h * (0.04 + (1 - t) * 0.10), shY + h * (0.08 + t * 0.14))
            ..quadraticBezierTo((shX + e.dx) * 0.5, (shY + e.dy) * 0.5, e.dx, e.dy),
          fold,
        );
      }
      canvas.drawPath(p, ink);
      return;
    }

    if (style == BasicSleeveStyle.doubleTieredBell) {
      final jOut = Offset(shX + sign * h * 0.315, shY + h * 0.455);
      final jIn = Offset(armX + sign * h * 0.135, armY + h * 0.125);
      final upper = Path()
        ..moveTo(shX - sign * 1.2, shY)
        ..cubicTo(shX + sign * h * 0.18, shY + h * 0.02, shX + sign * h * 0.25, shY + h * 0.18, jOut.dx, jOut.dy)
        ..lineTo(jIn.dx, jIn.dy)
        ..lineTo(armX, armY)
        ..close();
      canvas.drawPath(upper, fill);
      canvas.drawPath(upper, ink);

      // Lower longer bell tier (slightly deeper flared silhouette behind upper)
      final lOut = Offset(shX + sign * h * 0.675, shY + h * 1.010);
      final lIn = Offset(shX + sign * h * 0.235, shY + h * 1.155);
      final lower = Path()
        ..moveTo(jOut.dx - sign * h * 0.02, jOut.dy + h * 0.16)
        ..lineTo(lOut.dx, lOut.dy);
      drawWaveHem(lower, lOut, lIn, h * 0.055);
      lower
        ..lineTo(jIn.dx + sign * h * 0.02, jIn.dy + h * 0.16)
        ..close();
      canvas.drawPath(lower, Paint()..color = Color.alphaBlend(tierTint.withValues(alpha: 0.45), fillColor));
      canvas.drawPath(lower, ink);

      // Upper cascading bell tier overlapping cleanly above lower tier
      final mOut = Offset(shX + sign * h * 0.605, shY + h * 0.775);
      final mIn = Offset(shX + sign * h * 0.215, shY + h * 0.905);
      final mid = Path()
        ..moveTo(jOut.dx, jOut.dy)
        ..lineTo(mOut.dx, mOut.dy);
      drawWaveHem(mid, mOut, mIn, h * 0.050);
      mid
        ..lineTo(jIn.dx, jIn.dy)
        ..close();
      canvas.drawPath(mid, fill);
      canvas.drawLine(Offset.lerp(jOut, jIn, 0.45)!, Offset.lerp(mOut, mIn, 0.45)!, fold);
      canvas.drawPath(mid, ink);
      return;
    }

    // --- BELL & ELBOW BELL ---
    final isElbow = style == BasicSleeveStyle.elbowBell;
    final jOut = Offset(shX + sign * h * (isElbow ? 0.365 : 0.295), shY + h * (isElbow ? 0.545 : 0.365));
    final jIn = Offset(armX + sign * h * (isElbow ? 0.165 : 0.105), armY + h * (isElbow ? 0.220 : 0.090));
    final hOut = Offset(shX + sign * h * (isElbow ? 0.715 : 0.605), shY + h * (isElbow ? 1.045 : 0.815));
    final hIn = Offset(shX + sign * h * (isElbow ? 0.295 : 0.205), shY + h * (isElbow ? 1.210 : 0.985));

    final p = Path()
      ..moveTo(shX - sign * 1.2, shY)
      ..cubicTo(shX + sign * h * 0.18, shY + h * 0.02, shX + sign * h * 0.25, shY + h * 0.18, jOut.dx, jOut.dy)
      ..lineTo(hOut.dx, hOut.dy);
    drawWaveHem(p, hOut, hIn, h * 0.058);
    p
      ..lineTo(jIn.dx, jIn.dy)
      ..lineTo(armX, armY)
      ..close();
    canvas.drawPath(p, fill);

    if (isElbow) {
      canvas.drawLine(jOut, jIn, fold);
    }
    canvas.drawLine(Offset.lerp(jOut, jIn, 0.45)!, Offset.lerp(hOut, hIn, 0.45)!, fold);
    canvas.drawLine(Offset.lerp(jOut, jIn, 0.22)!, Offset.lerp(hOut, hIn, 0.18)!, fold);
    canvas.drawPath(p, ink);
  }
}
