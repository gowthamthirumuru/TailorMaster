import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import 'flat_kit_core.dart';
import 'specs/three_dart_spec.dart';

/// Crisp **TailorTrix-style white-background collar flat** rendering ALL `18`
/// [CollarStyle] shapes (`+ none`) seated firmly on the bodice neckline seam
/// (zero floating collars, zero peach skin blocks!).
class CollarVisualPainter extends CustomPainter {
  const CollarVisualPainter({required this.style, this.baseColor});

  final CollarStyle style;
  final Color? baseColor;

  @override
  void paint(Canvas canvas, Size size) {
    FlatKitPalette.paintCardBackground(canvas, size);
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final strokeScale = (math.min(w, h) / 110.0).clamp(0.75, 1.55);
    final topY = h * 0.42;
    final botY = h * 0.88;
    final shW = w * 0.39;
    final shDrop = math.max(4.0, h * 0.045);
    final neckHW = neckHalfWidthFor(
      BasicNeckStyle.close,
      shW,
      collar: style,
    );

    // 1. Clean upper blouse shoulders resting right at collar base seam
    final bodice = Path()
      ..moveTo(cx - shW, topY + shDrop)
      ..lineTo(cx - neckHW, topY)
      ..quadraticBezierTo(cx, topY + (style == CollarStyle.none ? h * 0.16 : h * 0.04), cx + neckHW, topY)
      ..lineTo(cx + shW, topY + shDrop)
      ..cubicTo(cx + shW * 0.96, topY + (botY - topY) * 0.42, cx + shW * 0.92, botY * 0.84, cx + shW * 0.90, botY)
      ..lineTo(cx - shW * 0.90, botY)
      ..cubicTo(cx - shW * 0.92, botY * 0.84, cx - shW * 0.96, topY + (botY - topY) * 0.42, cx - shW, topY + shDrop)
      ..close();
    canvas.drawPath(bodice, FlatKitPalette.fill(FlatKitPalette.paper));
    canvas.drawPath(
      bodice,
      FlatKitPalette.outline(
        width: 1.65 * strokeScale,
        color: ThreeDartSpec.inkOuter,
      ),
    );

    // Subtle center front seam cue
    canvas.drawLine(
      Offset(cx, topY + (style == CollarStyle.none ? h * 0.10 : h * 0.04)),
      Offset(cx, botY),
      FlatKitPalette.seamLine(
        width: 0.95 * strokeScale,
        color: ThreeDartSpec.inkFine,
      ),
    );

    if (style == CollarStyle.none) {
      FlatKitPalette.drawHollowHintArc(canvas, cx, topY, neckHW, math.max(3.5, h * 0.04));
      return;
    }

    // 2. Exact shared collar geometry seated identically to Live Blouse!
    paintCollarFlat(
      canvas,
      cx: cx,
      topY: topY,
      shW: shW,
      neckHW: neckHW,
      style: style,
    );
  }

  @override
  bool shouldRepaint(covariant CollarVisualPainter oldDelegate) =>
      oldDelegate.style != style || oldDelegate.baseColor != baseColor;
}
