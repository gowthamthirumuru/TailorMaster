import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import 'flat_kit_core.dart';
import 'flat_kit_details.dart';
import 'specs/s1_set_in_sleeves_spec.dart';
import 'specs/three_dart_spec.dart';

/// Crisp **TailorTrix-style white-background applique / yoke / border flat**
/// rendering ALL `26` [PatchStyle] options identically to
/// [CompositeBlousePainter] (including Hexagon Honeycomb, Diamond Mosaic,
/// Side-Wing, Chevron, Maggam, etc. — zero peach skin blocks!).
class PatchVisualPainter extends CustomPainter {
  const PatchVisualPainter({required this.style, this.baseColor});

  final PatchStyle style;
  final Color? baseColor;

  @override
  void paint(Canvas canvas, Size size) {
    FlatKitPalette.paintCardBackground(canvas, size);
    final box = ThreeDartSpec.computeBox(size, scaleFactor: 0.90, topBias: 0.50);
    final strokeScale = (math.min(size.width, size.height) / 118.0).clamp(0.75, 1.50);
    final neckStyle = BasicNeckStyle.round;

    // 1. TailorTrix-exact short sleeves framing the front bodice
    for (final s in const [-1.0, 1.0]) {
      S1SetInSleevesSpec.paintAttached(
        canvas,
        box,
        sign: s,
        style: BasicSleeveStyle.short,
        strokeScale: strokeScale,
        fillColor: FlatKitPalette.paper,
        isFront: true,
      );
    }

    // 2. TailorTrix-exact 3-Dart Front bodice silhouette
    final bodice = ThreeDartSpec.buildBodicePath(
      box,
      neckStyle: neckStyle,
      isFront: true,
    );
    canvas.drawPath(bodice, FlatKitPalette.fill(FlatKitPalette.paper));
    canvas.save();
    canvas.clipPath(bodice);
    paintPatchFlat(
      canvas,
      box,
      neckStyle,
      style,
      neckHWOverride: ThreeDartSpec.neckHalfWidth(
        neckStyle,
        box.shW,
        isFront: true,
        h: box.height,
      ),
      neckBotYOverride: ThreeDartSpec.neckBottomY(
        neckStyle,
        box.topY,
        box.hemY,
        isFront: true,
      ),
      neckTracer: (p, cX, tY, hw, bY, st) => ThreeDartSpec.traceNeck(
        p,
        cX,
        tY,
        hw,
        bY,
        st,
        isFront: true,
      ),
    );
    canvas.restore();
    canvas.drawPath(
      bodice,
      FlatKitPalette.outline(
        width: 1.75 * strokeScale,
        color: ThreeDartSpec.inkOuter,
      ),
    );

    if (style.label.startsWith('★')) {
      final dotR = math.min(3.5, size.width * 0.03);
      canvas.drawCircle(
        Offset(size.width * 0.90, size.height * 0.87),
        dotR,
        FlatKitPalette.fill(FlatKitPalette.featureGold),
      );
      canvas.drawCircle(
        Offset(size.width * 0.90, size.height * 0.87),
        dotR,
        FlatKitPalette.outline(width: 0.9, color: FlatKitPalette.goldStroke),
      );
    }
  }

  @override
  bool shouldRepaint(covariant PatchVisualPainter oldDelegate) =>
      oldDelegate.style != style || oldDelegate.baseColor != baseColor;
}
