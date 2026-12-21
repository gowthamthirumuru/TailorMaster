import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import '../flat_kit_core.dart';
import 'three_dart_spec.dart';

/// Hand-crafted **Batch B8 TailorTrix-exact 2D technical flats**:
///
/// - [BlouseFamily.peplum]: Classic TailorTrix waist bodice + **flared pleated
///   circular peplum skirt** with crisp gold waist join & delicate fold shadows.
/// - [BlouseFamily.longlineJacket]: Extended **jacket-length** silhouette with
///   crisp double front facing, antique-gold buttons, vertical tailoring seams
///   & lower hem side vents.
/// - [BlouseFamily.halterCholi]: **Sleeveless tapered Halter Choli** sweeping
///   steeply inward up to a structured high halter neck band (low strap back).
class B8PeplumJacketHalterSpec {
  const B8PeplumJacketHalterSpec._();

  static const Color accentTint = Color(0xFFDCE8F3);
  static const Color goldTrim = Color(0xFF9E741E);

  static bool handles(BlouseFamily family) =>
      family == BlouseFamily.peplum ||
      family == BlouseFamily.longlineJacket ||
      family == BlouseFamily.halterCholi;

  /// Computes silhouette box tailored for Peplum (extra skirt headroom),
  /// Longline Jacket (extra lower torso length), or Halter Choli.
  static FlatBodiceBox computeBox(Size size, BlouseFamily family, {required double scaleFactor}) {
    final base = ThreeDartSpec.computeBox(size, scaleFactor: scaleFactor);
    if (family == BlouseFamily.peplum) {
      final h = base.height * 0.84;
      final topY = (size.height - base.height * 1.18) * 0.48;
      return FlatBodiceBox(
        cx: base.cx,
        topY: topY,
        armY: topY + h * 0.39,
        bustY: topY + h * 0.56,
        pattiY: topY + h * 0.78,
        hemY: topY + h,
        shW: h * 0.48,
        chestW: h * 0.478,
        waistW: h * 0.382,
      );
    }
    if (family == BlouseFamily.longlineJacket) {
      final h = base.height * 1.04;
      final topY = (size.height - h * 1.10) * 0.46;
      return FlatBodiceBox(
        cx: base.cx,
        topY: topY,
        armY: topY + h * 0.35,
        bustY: topY + h * 0.50,
        pattiY: topY + h * 0.72,
        hemY: topY + h * 1.06,
        shW: h * 0.44,
        chestW: h * 0.435,
        waistW: h * 0.355,
      );
    }
    return base;
  }

  /// True Halter Choli sleeveless diagonal silhouette (Front high band, Back low wing).
  static Path buildHalterBodicePath(FlatBodiceBox b, {required bool isFront}) {
    final cx = b.cx;
    final h = b.height;
    final topY = b.topY;
    final hemY = b.hemY;
    final bandHW = h * 0.165;
    final waistW = h * 0.382;
    final bustW = h * 0.485;
    final armY = topY + h * 0.46;

    if (!isFront) {
      // Low open back wing + slender halter neck strap rising to band
      final wingTopY = topY + h * 0.56;
      return Path()
        ..moveTo(cx - waistW * 1.08, wingTopY)
        ..lineTo(cx + waistW * 1.08, wingTopY)
        ..lineTo(cx + waistW, hemY)
        ..lineTo(cx - waistW, hemY)
        ..close();
    }

    return Path()
      ..moveTo(cx - bandHW, topY + h * 0.04)
      ..lineTo(cx + bandHW, topY + h * 0.04)
      // Steep diagonal halter armhole cut-in curving down around bust
      ..cubicTo(
        cx + bandHW + h * 0.04,
        topY + h * 0.24,
        cx + bustW * 0.78,
        topY + h * 0.34,
        cx + bustW,
        armY,
      )
      ..cubicTo(
        cx + bustW * 1.02,
        topY + h * 0.65,
        cx + waistW * 1.08,
        topY + h * 0.84,
        cx + waistW,
        hemY,
      )
      ..lineTo(cx - waistW, hemY)
      ..cubicTo(
        cx - waistW * 1.08,
        topY + h * 0.84,
        cx - bustW * 1.02,
        topY + h * 0.65,
        cx - bustW,
        armY,
      )
      ..cubicTo(
        cx - bustW * 0.78,
        topY + h * 0.34,
        cx - bandHW - h * 0.04,
        topY + h * 0.24,
        cx - bandHW,
        topY + h * 0.04,
      )
      ..close();
  }

  /// Paints crisp B8 internal construction seams inside the clipped bodice path.
  static void paintConstruction(
    Canvas canvas,
    FlatBodiceBox b, {
    required BlouseFamily family,
    required BlouseOpening opening,
    required bool isFront,
    required double strokeScale,
    required BasicNeckStyle neckStyle,
  }) {
    final cx = b.cx;
    final h = b.height;
    final topY = b.topY;
    final hemY = b.hemY;
    final seamPaint = Paint()
      ..color = ThreeDartSpec.inkSeam
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.38 * strokeScale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;
    final goldPaint = Paint()
      ..color = goldTrim
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15 * strokeScale
      ..isAntiAlias = true;

    if (family == BlouseFamily.halterCholi) {
      if (!isFront) {
        // Center-back seam & delicate gold clasp dot on low back wing
        canvas.drawLine(Offset(cx, topY + h * 0.56), Offset(cx, hemY), seamPaint);
        canvas.drawCircle(
          Offset(cx, topY + h * 0.78),
          2.1 * strokeScale,
          Paint()..color = goldTrim,
        );
        return;
      }
      // Crisp high Halter collar band across neck top
      final bandRect = Rect.fromLTRB(cx - h * 0.22, topY + h * 0.02, cx + h * 0.22, topY + h * 0.115);
      canvas.drawRect(bandRect, Paint()..color = accentTint.withValues(alpha: 0.72));
      canvas.drawLine(
        Offset(cx - h * 0.22, topY + h * 0.115),
        Offset(cx + h * 0.22, topY + h * 0.115),
        goldPaint,
      );
      // Center-front darts converging neatly on bust apex
      for (final s in const [-1.0, 1.0]) {
        canvas.drawLine(
          Offset(cx + s * h * 0.22, hemY),
          Offset(cx + s * h * 0.20, topY + h * 0.62),
          seamPaint,
        );
      }
      return;
    }

    if (family == BlouseFamily.longlineJacket) {
      if (!isFront) {
        for (final s in const [-1.0, 1.0]) {
          final dx = cx + s * h * 0.19;
          canvas.drawLine(Offset(dx, hemY - h * 0.34), Offset(dx, hemY), seamPaint);
        }
        return;
      }
      // Crisp front-open double facing jacket placket + 4 antique-gold buttons
      final plTop = ThreeDartSpec.neckBottomY(neckStyle, topY, hemY, isFront: true);
      final fW = h * 0.055;
      canvas.drawRect(
        Rect.fromLTRB(cx - fW, plTop - 4, cx + fW, hemY + 2),
        Paint()..color = accentTint.withValues(alpha: 0.48),
      );
      canvas.drawLine(Offset(cx, plTop - 4), Offset(cx, hemY), seamPaint);
      canvas.drawLine(Offset(cx - fW, plTop - 4), Offset(cx - fW, hemY), seamPaint..strokeWidth = 0.9 * strokeScale);
      canvas.drawLine(Offset(cx + fW, plTop - 4), Offset(cx + fW, hemY), seamPaint..strokeWidth = 0.9 * strokeScale);
      for (var i = 0; i < 4; i++) {
        final by = plTop + (hemY - plTop) * (0.18 + i * 0.21);
        canvas.drawCircle(Offset(cx, by), 2.1 * strokeScale, Paint()..color = goldTrim);
      }
      // Longline vertical tailoring princess seams & crisp hip side vents
      for (final s in const [-1.0, 1.0]) {
        final seam = Path()
          ..moveTo(cx + s * h * 0.43, topY + h * 0.26)
          ..cubicTo(
            cx + s * h * 0.32,
            topY + h * 0.42,
            cx + s * h * 0.24,
            topY + h * 0.62,
            cx + s * h * 0.23,
            hemY,
          );
        canvas.drawPath(seam, seamPaint..strokeWidth = 1.25 * strokeScale);
        // Tiny side vent notch cue at lower hem
        canvas.drawLine(
          Offset(cx + s * h * 0.34, hemY),
          Offset(cx + s * h * 0.34, hemY - h * 0.14),
          goldPaint,
        );
      }
      return;
    }

    // --- PEPLUM BODICE (paired with circular flared skirt painted unclipped!) ---
    if (!isFront) {
      for (final s in const [-1.0, 1.0]) {
        final dx = cx + s * h * 0.223;
        canvas.drawLine(
          Offset(dx, hemY),
          Offset(dx, topY + h * 0.76),
          seamPaint..strokeWidth = 1.15 * strokeScale,
        );
      }
      return;
    }
    for (final s in const [-1.0, 1.0]) {
      final seam = Path()
        ..moveTo(cx + s * h * 0.47, topY + h * 0.28)
        ..cubicTo(
          cx + s * h * 0.36,
          topY + h * 0.42,
          cx + s * h * 0.29,
          topY + h * 0.56,
          cx + s * h * 0.275,
          hemY,
        );
      canvas.drawPath(seam, seamPaint);
    }
    // Crisp antique-gold waist join trim right above peplum flare
    canvas.drawLine(
      Offset(cx - h * 0.40, hemY - h * 0.02),
      Offset(cx + h * 0.40, hemY - h * 0.02),
      goldPaint..strokeWidth = 1.6 * strokeScale,
    );
  }

  /// Paints the crisp **flared wavy pleated circular peplum skirt** right below
  /// the fitted waist hem (unclipped!).
  static void paintPeplumSkirt(
    Canvas canvas,
    FlatBodiceBox b, {
    required double strokeScale,
    Color fillColor = FlatKitPalette.paper,
  }) {
    final cx = b.cx;
    final h = b.height;
    final waistY = b.hemY;
    final skirtH = h * 0.40;
    final topHW = b.waistW;
    final botHW = b.waistW * 1.62;
    final botY = waistY + skirtH;

    final skirt = Path()
      ..moveTo(cx - topHW, waistY)
      ..lineTo(cx + topHW, waistY)
      ..cubicTo(
        cx + botHW * 0.80,
        waistY + skirtH * 0.42,
        cx + botHW * 0.96,
        waistY + skirtH * 0.78,
        cx + botHW,
        botY - skirtH * 0.08,
      )
      // Gentle scalloped wave hem simulating real circular peplum drape!
      ..quadraticBezierTo(cx + botHW * 0.72, botY + skirtH * 0.14, cx + botHW * 0.42, botY - skirtH * 0.04)
      ..quadraticBezierTo(cx + botHW * 0.14, botY + skirtH * 0.16, cx, botY - skirtH * 0.03)
      ..quadraticBezierTo(cx - botHW * 0.14, botY + skirtH * 0.16, cx - botHW * 0.42, botY - skirtH * 0.04)
      ..quadraticBezierTo(cx - botHW * 0.72, botY + skirtH * 0.14, cx - botHW, botY - skirtH * 0.08)
      ..cubicTo(
        cx - botHW * 0.96,
        waistY + skirtH * 0.78,
        cx - botHW * 0.80,
        waistY + skirtH * 0.42,
        cx - topHW,
        waistY,
      )
      ..close();

    canvas.drawPath(skirt, FlatKitPalette.fill(fillColor));
    // Crisp interior flute fold lines radiating down from waist seam
    final flutePaint = Paint()
      ..color = ThreeDartSpec.inkFine.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.95 * strokeScale
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    for (final f in const [-0.62, -0.28, 0.0, 0.28, 0.62]) {
      canvas.drawLine(
        Offset(cx + topHW * f, waistY + 2),
        Offset(cx + botHW * f * 0.96, botY - skirtH * 0.03),
        flutePaint,
      );
    }
    canvas.drawPath(
      skirt,
      Paint()
        ..color = ThreeDartSpec.inkOuter
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.75 * strokeScale
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..isAntiAlias = true,
    );
  }

  /// Paints the delicate **halter neck tie-strap & bow** spanning cleanly up from
  /// the back wing to the collar neck band (unclipped!).
  static void paintHalterBackStraps(
    Canvas canvas,
    FlatBodiceBox b, {
    required double strokeScale,
  }) {
    final cx = b.cx;
    final h = b.height;
    final topY = b.topY;
    final strapPaint = Paint()
      ..color = ThreeDartSpec.inkOuter
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0 * strokeScale
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    for (final s in const [-1.0, 1.0]) {
      canvas.drawLine(
        Offset(cx + s * h * 0.26, topY + h * 0.56),
        Offset(cx + s * h * 0.14, topY + h * 0.11),
        strapPaint,
      );
    }
    final band = RRect.fromRectAndRadius(
      Rect.fromLTRB(cx - h * 0.18, topY + h * 0.04, cx + h * 0.18, topY + h * 0.115),
      const Radius.circular(3),
    );
    canvas.drawRRect(band, Paint()..color = accentTint);
    canvas.drawRRect(
      band,
      Paint()
        ..color = ThreeDartSpec.inkOuter
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.55 * strokeScale,
    );
  }
}
