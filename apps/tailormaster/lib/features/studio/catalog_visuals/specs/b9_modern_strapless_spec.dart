import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import '../flat_kit_core.dart';
import 'three_dart_spec.dart';

/// Hand-crafted **Batch B9 TailorTrix-exact 2D technical flats** (completes
/// ALL `27 / 27` Blouse Bodies!):
///
/// - [BlouseFamily.offShoulderBardot]: Dropped horizontal **Bardot bodice** with
///   grip-elastic top trim + matching off-shoulder **bicep ruffle/band sleeves**.
/// - [BlouseFamily.oneShoulderAsymmetric]: Single left shoulder strap & crisp
///   single sleeve sweeping diagonally across the chest to bare right underarm.
/// - [BlouseFamily.tubeStrapless]: Minimalist **strapless bandeau** with soft
///   top contour, silicone grip trim & vertical boning channels (zero sleeves).
class B9ModernStraplessSpec {
  const B9ModernStraplessSpec._();

  static const Color gripTint = Color(0xFFDCE8F3);
  static const Color goldTrim = Color(0xFF9E741E);

  static bool handles(BlouseFamily family) =>
      family == BlouseFamily.offShoulderBardot ||
      family == BlouseFamily.oneShoulderAsymmetric ||
      family == BlouseFamily.tubeStrapless;

  /// Builds the exact modern neckline-overriding silhouette path for B9.
  static Path buildBodicePath(
    FlatBodiceBox b, {
    required BlouseFamily family,
    required bool isFront,
  }) {
    final cx = b.cx;
    final h = b.height;
    final topY = b.topY;
    final hemY = b.hemY;
    final bustW = h * 0.485;
    final waistW = h * 0.382;

    if (family == BlouseFamily.offShoulderBardot) {
      final dropTop = topY + h * 0.27;
      return Path()
        ..moveTo(cx - bustW * 1.04, dropTop)
        ..quadraticBezierTo(cx, dropTop + h * 0.035, cx + bustW * 1.04, dropTop)
        ..cubicTo(
          cx + bustW * 1.04,
          topY + h * 0.56,
          cx + waistW * 1.12,
          topY + h * 0.78,
          cx + waistW,
          hemY,
        )
        ..lineTo(cx - waistW, hemY)
        ..cubicTo(
          cx - waistW * 1.12,
          topY + h * 0.78,
          cx - bustW * 1.04,
          topY + h * 0.56,
          cx - bustW * 1.04,
          dropTop,
        )
        ..close();
    }

    if (family == BlouseFamily.tubeStrapless) {
      final tubeTop = topY + h * 0.33;
      return Path()
        ..moveTo(cx - bustW * 0.96, tubeTop)
        ..quadraticBezierTo(
          cx,
          tubeTop + (isFront ? h * 0.065 : h * 0.02),
          cx + bustW * 0.96,
          tubeTop,
        )
        ..cubicTo(
          cx + bustW * 0.96,
          topY + h * 0.62,
          cx + waistW * 1.10,
          topY + h * 0.80,
          cx + waistW,
          hemY,
        )
        ..lineTo(cx - waistW, hemY)
        ..cubicTo(
          cx - waistW * 1.10,
          topY + h * 0.80,
          cx - bustW * 0.96,
          topY + h * 0.62,
          cx - bustW * 0.96,
          tubeTop,
        )
        ..close();
    }

    // --- ONE-SHOULDER ASYMMETRIC (mirrored cleanly on Back!) ---
    final dir = isFront ? 1.0 : -1.0;
    final shY = topY + h * 0.025;
    final armY = topY + h * 0.42;
    return Path()
      // High strap side
      ..moveTo(cx - dir * h * 0.480, shY)
      ..lineTo(cx - dir * h * 0.244, topY + h * 0.004)
      // Dramatic asymmetric diagonal neckline sweep across chest
      ..cubicTo(
        cx - dir * h * 0.08,
        topY + h * 0.22,
        cx + dir * h * 0.16,
        topY + h * 0.37,
        cx + dir * h * 0.478,
        armY,
      )
      ..cubicTo(
        cx + dir * h * 0.506,
        topY + h * 0.58,
        cx + dir * waistW * 1.10,
        topY + h * 0.80,
        cx + dir * waistW,
        hemY,
      )
      ..lineTo(cx - dir * waistW, hemY)
      ..cubicTo(
        cx - dir * waistW * 1.10,
        topY + h * 0.80,
        cx - dir * h * 0.506,
        topY + h * 0.58,
        cx - dir * h * 0.478,
        topY + h * 0.39,
      )
      ..cubicTo(
        cx - dir * h * 0.468,
        topY + h * 0.24,
        cx - dir * h * 0.476,
        topY + h * 0.12,
        cx - dir * h * 0.480,
        shY,
      )
      ..close();
  }

  /// Paints dropped **Bardot off-shoulder bicep sleeve bands** unclipped.
  static void paintBardotBicepBands(
    Canvas canvas,
    FlatBodiceBox b, {
    required double strokeScale,
    Color fillColor = FlatKitPalette.paper,
  }) {
    final cx = b.cx;
    final h = b.height;
    final topY = b.topY + h * 0.27;
    final bustW = h * 0.485;
    for (final s in const [-1.0, 1.0]) {
      final band = Path()
        ..moveTo(cx + s * bustW * 1.01, topY + h * 0.01)
        ..cubicTo(
          cx + s * (bustW + h * 0.18),
          topY + h * 0.04,
          cx + s * (bustW + h * 0.28),
          topY + h * 0.16,
          cx + s * (bustW + h * 0.32),
          topY + h * 0.28,
        )
        ..lineTo(cx + s * (bustW + h * 0.14), topY + h * 0.36)
        ..lineTo(cx + s * bustW * 0.99, topY + h * 0.19)
        ..close();
      canvas.drawPath(band, FlatKitPalette.fill(fillColor));
      canvas.drawPath(
        band,
        Paint()
          ..color = ThreeDartSpec.inkOuter
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.70 * strokeScale
          ..strokeJoin = StrokeJoin.round
          ..isAntiAlias = true,
      );
    }
  }

  /// Paints crisp B9 internal construction details inside the clipped path.
  static void paintConstruction(
    Canvas canvas,
    FlatBodiceBox b, {
    required BlouseFamily family,
    required bool isFront,
    required double strokeScale,
  }) {
    final cx = b.cx;
    final h = b.height;
    final topY = b.topY;
    final hemY = b.hemY;
    final seamPaint = Paint()
      ..color = ThreeDartSpec.inkSeam
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.35 * strokeScale
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    final goldPaint = Paint()
      ..color = goldTrim
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05 * strokeScale
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    if (family == BlouseFamily.offShoulderBardot) {
      // Crisp elastic silicone-grip upper band
      final dropTop = topY + h * 0.27;
      canvas.drawRect(
        Rect.fromLTRB(cx - h * 0.56, dropTop - 2, cx + h * 0.56, dropTop + h * 0.085),
        Paint()..color = gripTint.withValues(alpha: 0.56),
      );
      canvas.drawLine(
        Offset(cx - h * 0.56, dropTop + h * 0.085),
        Offset(cx + h * 0.56, dropTop + h * 0.085),
        goldPaint,
      );
      for (final s in const [-1.0, 1.0]) {
        canvas.drawLine(
          Offset(cx + s * h * 0.22, hemY),
          Offset(cx + s * h * 0.21, topY + h * (isFront ? 0.60 : 0.72)),
          seamPaint,
        );
      }
      return;
    }

    if (family == BlouseFamily.tubeStrapless) {
      final tubeTop = topY + h * 0.33;
      // Top silicone grip band
      canvas.drawRect(
        Rect.fromLTRB(cx - h * 0.54, tubeTop - 2, cx + h * 0.54, tubeTop + h * 0.095),
        Paint()..color = gripTint.withValues(alpha: 0.52),
      );
      canvas.drawLine(
        Offset(cx - h * 0.54, tubeTop + h * 0.095),
        Offset(cx + h * 0.54, tubeTop + h * 0.095),
        goldPaint,
      );
      // 3 crisp vertical boning channels
      for (final f in const [-0.26, 0.0, 0.26]) {
        canvas.drawLine(
          Offset(cx + h * f, tubeTop + h * 0.11),
          Offset(cx + h * f * 0.90, hemY),
          seamPaint,
        );
      }
      if (!isFront) {
        // Tiny center-back zip dot cue
        canvas.drawCircle(Offset(cx, tubeTop + h * 0.22), 1.8 * strokeScale, Paint()..color = goldTrim);
      }
      return;
    }

    // --- ONE-SHOULDER ASYMMETRIC ---
    for (final s in const [-1.0, 1.0]) {
      canvas.drawLine(
        Offset(cx + s * h * 0.22, hemY),
        Offset(cx + s * h * 0.21, topY + h * (isFront ? 0.64 : 0.74)),
        seamPaint,
      );
    }
    // Delicate antique-gold piping highlighting the diagonal neckline edge
    // on both Front and mirrored Back views.
    final dir = isFront ? 1.0 : -1.0;
    final diag = Path()
      ..moveTo(cx - dir * h * 0.244, topY + h * 0.032)
      ..cubicTo(
        cx - dir * h * 0.08,
        topY + h * 0.248,
        cx + dir * h * 0.16,
        topY + h * 0.398,
        cx + dir * h * 0.478,
        topY + h * 0.448,
      );
    canvas.drawPath(diag, goldPaint);
  }
}
