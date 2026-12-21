import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import 'flat_kit_core.dart';
import 'flat_kit_details.dart';
import 'specs/s1_set_in_sleeves_spec.dart';
import 'specs/three_dart_spec.dart';

/// Crisp **TailorTrix-style white-background back-view flat** rendering ALL
/// `34` [BackDropStyle] cutouts, bows, doris, lattice straps & closures
/// identically to [CompositeBlousePainter] (zero peach skin, zero yellow ovals!).
class BackDropVisualPainter extends CustomPainter {
  const BackDropVisualPainter({required this.style, this.baseColor});

  final BackDropStyle style;
  final Color? baseColor;

  @override
  void paint(Canvas canvas, Size size) {
    FlatKitPalette.paintCardBackground(canvas, size);
    final box = ThreeDartSpec.computeBox(size, scaleFactor: 0.90, topBias: 0.50);
    final strokeScale = (math.min(size.width, size.height) / 118.0).clamp(0.75, 1.50);
    final neckStyle = style == BackDropStyle.none
        ? BasicNeckStyle.uDeep
        : BasicNeckStyle.close;

    // 1. TailorTrix-exact short sleeves framing the back bodice
    for (final s in const [-1.0, 1.0]) {
      S1SetInSleevesSpec.paintAttached(
        canvas,
        box,
        sign: s,
        style: BasicSleeveStyle.short,
        strokeScale: strokeScale,
        fillColor: FlatKitPalette.paper,
        isFront: false,
      );
    }

    // 2. TailorTrix-exact 3-Dart Back bodice silhouette
    final back = ThreeDartSpec.buildBodicePath(
      box,
      neckStyle: neckStyle,
      isFront: false,
    );
    canvas.drawPath(back, FlatKitPalette.fill(FlatKitPalette.paper));
    canvas.save();
    canvas.clipPath(back);
    if (style == BackDropStyle.none) {
      ThreeDartSpec.paintConstruction(
        canvas,
        box,
        opening: BlouseOpening.backOpen,
        hasPatti: false,
        isFront: false,
        strokeScale: strokeScale,
        neckStyle: neckStyle,
      );
    } else {
      // Delicate wide-set twin back waist darts framing the cutout
      final seam = FlatKitPalette.seamLine(
        width: 1.05 * strokeScale,
        color: ThreeDartSpec.inkFine,
      );
      for (final s in const [-1.0, 1.0]) {
        final dx = box.cx + s * box.height * 0.223;
        canvas.drawLine(
          Offset(dx, box.hemY),
          Offset(dx, box.topY + box.height * 0.775),
          seam,
        );
      }
      paintBackDropFlat(canvas, box, style);
    }
    canvas.restore();
    canvas.drawPath(
      back,
      FlatKitPalette.outline(
        width: 1.75 * strokeScale,
        color: ThreeDartSpec.inkOuter,
      ),
    );

    // Re-draw crisp unclipped exterior overlays (bows/latkans/petals)
    if (style == BackDropStyle.classicDoriLatkan ||
        style == BackDropStyle.doubleDoriTie ||
        style == BackDropStyle.singleBowNape ||
        style == BackDropStyle.oversizedStatementBow ||
        style == BackDropStyle.twinPetalDrop) {
      paintBackDropFlat(canvas, box, style);
    }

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
  bool shouldRepaint(covariant BackDropVisualPainter oldDelegate) =>
      oldDelegate.style != style || oldDelegate.baseColor != baseColor;
}
