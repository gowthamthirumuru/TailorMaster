import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import '../flat_kit_core.dart';
import 'three_dart_spec.dart';

/// Hand-crafted **Batch S11 TailorTrix-exact 2D specs** for the **Petal,
/// Tulip & Shoulder Mini-Cape Sleeve Family**:
///
/// - [BasicSleeveStyle.petal]: Classic short overlapping **double-petal**
///   sleeve crossing smoothly into a clean curved inverted-V notch!
/// - [BasicSleeveStyle.tulip]: Longer sculpted **Tulip** wrap sleeve curving
///   gracefully below the bicep with dramatic swept overlapping lobes.
/// - [BasicSleeveStyle.capeMiniCloak]: Draped circular **Cape / Mini-Cloak**
///   sweeping smoothly over both shoulders with soft radial cape folds.
class S11PetalTulipCapeSpec {
  const S11PetalTulipCapeSpec._();

  static const Color underTint = Color(0xFFDCE8F3);
  static const Color goldTrim = Color(0xFF9E741E);

  static bool handles(BasicSleeveStyle style) =>
      style == BasicSleeveStyle.petal ||
      style == BasicSleeveStyle.tulip ||
      style == BasicSleeveStyle.capeMiniCloak;

  /// Pure-white TailorTrix paired sleeve card flat for S11.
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

    if (style == BasicSleeveStyle.capeMiniCloak) {
      // Sculpted draped mini-cape arc wrapping cleanly around shoulders
      final cape = Path()
        ..moveTo(cx - unit * 0.14, cy - unit * 0.24)
        ..quadraticBezierTo(cx, cy - unit * 0.18, cx + unit * 0.14, cy - unit * 0.24)
        ..cubicTo(
          cx + unit * 0.34,
          cy - unit * 0.18,
          cx + unit * 0.44,
          cy + unit * 0.08,
          cx + unit * 0.36,
          cy + unit * 0.26,
        )
        ..quadraticBezierTo(cx + unit * 0.20, cy + unit * 0.30, cx + unit * 0.12, cy + unit * 0.20)
        ..quadraticBezierTo(cx, cy + unit * 0.28, cx - unit * 0.12, cy + unit * 0.20)
        ..quadraticBezierTo(cx - unit * 0.20, cy + unit * 0.30, cx - unit * 0.36, cy + unit * 0.26)
        ..cubicTo(
          cx - unit * 0.44,
          cy + unit * 0.08,
          cx - unit * 0.34,
          cy - unit * 0.18,
          cx - unit * 0.14,
          cy - unit * 0.24,
        )
        ..close();
      canvas.drawPath(cape, Paint()..color = underTint.withValues(alpha: 0.45));
      for (final (f, endY) in const [(-0.65, 0.23), (-0.32, 0.19), (0.32, 0.19), (0.65, 0.23)]) {
        canvas.drawPath(
          Path()
            ..moveTo(cx + f * unit * 0.18, cy - unit * 0.20)
            ..quadraticBezierTo(
              cx + f * unit * 0.34,
              cy + unit * 0.04,
              cx + f * unit * 0.36,
              cy + unit * endY,
            ),
          fold,
        );
      }
      canvas.drawPath(cape, ink);
      // Center neck clasp jewel cue
      canvas.drawCircle(
        Offset(cx, cy - unit * 0.195),
        2.4 * strokeScale,
        Paint()..color = goldTrim,
      );
      return;
    }

    // --- PETAL & TULIP: crisp overlapping double curved petal silhouettes ---
    final isTulip = style == BasicSleeveStyle.tulip;
    final len = unit * (isTulip ? 0.56 : 0.36);
    final wTop = unit * (isTulip ? 0.11 : 0.12);
    final y0 = -len * 0.52;
    final y1 = len * 0.48;

    for (final s in const [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(cx + s * w * 0.215, cy);
      if (s < 0) canvas.scale(-1.0, 1.0);
      canvas.rotate(-0.22);

      // Under petal (subtle ice-blue shadow tint for crisp overlap readability)
      final backPetal = Path()
        ..moveTo(-wTop * 0.42, y0 + len * 0.06)
        ..cubicTo(wTop * 0.65, y0 - len * 0.08, wTop * 1.45, y0 + len * 0.38, wTop * 0.95, y1)
        ..cubicTo(wTop * 0.35, y1 + len * 0.06, -wTop * 0.45, y0 + len * 0.72, -wTop * 0.48, y0 + len * 0.35)
        ..close();
      canvas.drawPath(backPetal, Paint()..color = underTint.withValues(alpha: 0.72));
      canvas.drawPath(backPetal, ink);

      // Front overlapping curved petal sweeping cleanly across center seam
      final frontPetal = Path()
        ..moveTo(-wTop * 0.50, y0 + len * 0.12)
        ..cubicTo(wTop * 0.18, y0 - len * 0.12, wTop * 0.85, y0 + len * 0.25, wTop * 0.78, y0 + len * 0.58)
        ..cubicTo(wTop * 0.45, y1 * 0.96, -wTop * 0.30, y1 * 1.12, -wTop * 0.72, y1 * 0.92)
        ..cubicTo(-wTop * 0.92, y0 + len * 0.56, -wTop * 0.75, y0 + len * 0.28, -wTop * 0.50, y0 + len * 0.12)
        ..close();
      canvas.drawPath(frontPetal, fill);
      if (isTulip) {
        canvas.drawPath(
          Path()
            ..moveTo(-wTop * 0.15, y0 + len * 0.08)
            ..quadraticBezierTo(wTop * 0.10, (y0 + y1) * 0.5, -wTop * 0.18, y1 * 0.94),
          fold,
        );
      }
      canvas.drawPath(frontPetal, ink);

      canvas.restore();
    }
  }

  /// Paints attached **Batch S11** sleeves onto [ThreeDartSpec].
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

    if (style == BasicSleeveStyle.capeMiniCloak) {
      // Draped circular shoulder wing falling softly past the upper arm
      final hOut = Offset(shX + sign * h * 0.54, shY + h * 0.68);
      final hIn = Offset(armX + sign * h * 0.05, armY + h * 0.36);
      final wing = Path()
        ..moveTo(shX - sign * h * 0.14, shY - h * 0.004)
        ..cubicTo(
          shX + sign * h * 0.16,
          shY + h * 0.01,
          shX + sign * h * 0.44,
          shY + h * 0.24,
          hOut.dx,
          hOut.dy,
        )
        ..quadraticBezierTo(
          (hOut.dx + hIn.dx) * 0.5,
          math.max(hOut.dy, hIn.dy) + h * 0.06,
          hIn.dx,
          hIn.dy,
        )
        ..lineTo(armX, armY)
        ..close();
      canvas.drawPath(wing, Paint()..color = Color.alphaBlend(underTint.withValues(alpha: 0.32), fillColor));
      for (final t in const [0.30, 0.62]) {
        final e = Offset.lerp(hOut, hIn, t)!;
        canvas.drawPath(
          Path()
            ..moveTo(shX + sign * h * (0.04 + (1 - t) * 0.08), shY + h * 0.04)
            ..quadraticBezierTo((shX + e.dx) * 0.5, (shY + e.dy) * 0.5, e.dx, e.dy - 2),
          fold,
        );
      }
      canvas.drawPath(wing, ink);
      return;
    }

    // --- PETAL & TULIP ---
    final isTulip = style == BasicSleeveStyle.tulip;
    final reach = isTulip ? 0.62 : 0.44;
    final outX = isTulip ? 0.44 : 0.34;
    final tipOut = Offset(shX + sign * h * outX, shY + h * reach);
    final tipIn = Offset(armX + sign * h * (isTulip ? 0.14 : 0.10), armY + h * (isTulip ? 0.28 : 0.12));

    // Under overlapping curved petal
    final back = Path()
      ..moveTo(shX - sign * 1.2, shY)
      ..cubicTo(
        shX + sign * h * 0.20,
        shY + h * 0.02,
        shX + sign * h * (outX + 0.08),
        shY + h * (reach * 0.56),
        tipOut.dx,
        tipOut.dy,
      )
      ..quadraticBezierTo(
        (tipOut.dx + tipIn.dx) * 0.5 - sign * h * 0.04,
        tipOut.dy + h * 0.05,
        armX,
        armY,
      )
      ..close();
    canvas.drawPath(back, Paint()..color = Color.alphaBlend(underTint.withValues(alpha: 0.48), fillColor));
    canvas.drawPath(back, ink);

    // Front overlapping sweeping petal crossing cleanly toward center
    final front = Path()
      ..moveTo(shX - sign * 1.2, shY)
      ..cubicTo(
        shX + sign * h * 0.14,
        shY + h * 0.04,
        shX + sign * h * (outX * 0.85),
        shY + h * (reach * 0.44),
        tipIn.dx,
        tipIn.dy + h * 0.05,
      )
      ..quadraticBezierTo(
        shX + sign * h * 0.04,
        armY + h * (isTulip ? 0.22 : 0.08),
        armX,
        armY,
      )
      ..close();
    canvas.drawPath(front, fill);
    canvas.drawPath(front, ink);
  }
}
