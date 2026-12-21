import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import '../flat_kit_core.dart';
import 'three_dart_spec.dart';

/// Hand-crafted **Batch S2 TailorTrix-exact 2D sleeve specs**:
///
/// - [BasicSleeveStyle.full]: Slender full-length wrist-reaching sleeve with
///   exact `C1`-tangent cap-to-forearm curve & delicate wrist cuff top-stitch.
/// - [BasicSleeveStyle.boxPleatCap]: Crisp tailored cap sleeve with raised
///   center box-pleat fold lines & subtle fold-depth tint.
/// - [BasicSleeveStyle.sleeveless]: Clean minimalist armhole-binding curves
///   communicating zero sleeve instantly (no awkward blobs).
class S2FullCapSleevelessSpec {
  const S2FullCapSleevelessSpec._();

  static const Color pleatTint = Color(0xFFDCE8F3);
  static const Color goldTrim = Color(0xFF9E741E);

  static bool handles(BasicSleeveStyle style) =>
      style == BasicSleeveStyle.full ||
      style == BasicSleeveStyle.boxPleatCap ||
      style == BasicSleeveStyle.sleeveless;

  /// Symmetrical paired TailorTrix-style sleeve card on pure `#FFFFFF`.
  static void paintPairCard(Canvas canvas, Size size, BasicSleeveStyle style) {
    FlatKitPalette.paintCardBackground(canvas, size);
    final w = size.width;
    final h = size.height;
    final unit = math.min(w, h);
    final strokeScale = (unit / 100.0).clamp(0.75, 2.0);
    final cx = w * 0.5;
    final cy = h * 0.50;

    final fillPaint = FlatKitPalette.fill(FlatKitPalette.paper);
    final ink = Paint()
      ..color = ThreeDartSpec.inkOuter
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.45 * strokeScale
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    final fine = Paint()
      ..color = ThreeDartSpec.inkFine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85 * strokeScale
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    for (final s in const [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(cx + s * w * (style == BasicSleeveStyle.full ? 0.23 : 0.20), cy);
      if (s < 0) canvas.scale(-1.0, 1.0);

      if (style == BasicSleeveStyle.full) {
        canvas.rotate(-0.16);
        final len = unit * 0.78;
        final topW = unit * 0.088;
        final botW = unit * 0.044;
        final y0 = -len * 0.50;
        final y1 = len * 0.50;
        final capDrop = math.min(len * 0.28, topW * 1.85);
        final slv = Path()
          ..moveTo(-topW * 0.48, y0 + capDrop * 0.05)
          ..cubicTo(
            topW * 0.34,
            y0 - capDrop * 0.14,
            topW * 0.90,
            y0 + capDrop * 0.32,
            topW * 0.96,
            y0 + capDrop,
          )
          ..lineTo(botW * 0.92, y1)
          ..lineTo(-botW * 0.74, y1)
          ..cubicTo(
            -botW * 0.78,
            y0 + len * 0.56,
            -topW * 0.62,
            y0 + capDrop * 0.62,
            -topW * 0.48,
            y0 + capDrop * 0.05,
          )
          ..close();
        canvas.drawPath(slv, fillPaint);
        canvas.drawPath(slv, ink);
        // Subtle wrist hem top-stitch
        final sy = y1 - math.max(3.2, len * 0.058);
        canvas.drawLine(Offset(-botW * 0.68, sy), Offset(botW * 0.85, sy), fine);
      } else if (style == BasicSleeveStyle.boxPleatCap) {
        canvas.rotate(-0.34);
        final len = unit * 0.30;
        final topW = unit * 0.105;
        final botW = unit * 0.085;
        final y0 = -len * 0.50;
        final y1 = len * 0.50;
        final cap = Path()
          ..moveTo(-topW * 0.55, y0 + len * 0.04)
          ..cubicTo(
            topW * 0.22,
            y0 - len * 0.28, // crisp raised box-pleat crown loft
            topW * 1.15,
            y0 + len * 0.18,
            botW * 0.96,
            y1 * 0.88,
          )
          ..quadraticBezierTo(0, y1 * 1.06, -botW * 0.65, y1 * 0.92)
          ..quadraticBezierTo(-topW * 0.50, 0, -topW * 0.55, y0 + len * 0.04)
          ..close();
        canvas.drawPath(cap, fillPaint);
        // Subtle center box-pleat depth panel
        final pleat = Path()
          ..moveTo(-topW * 0.02, y0 - len * 0.04)
          ..lineTo(topW * 0.36, y0 + len * 0.02)
          ..lineTo(botW * 0.34, y1 * 0.92)
          ..lineTo(-botW * 0.02, y1 * 0.94)
          ..close();
        canvas.drawPath(pleat, Paint()..color = pleatTint.withValues(alpha: 0.78));
        canvas.drawPath(pleat, fine..color = ThreeDartSpec.inkSeam);
        canvas.drawPath(cap, ink);
      } else {
        // Sleeveless: crisp clean paired armhole binding arcs (no sleeve!)
        final r = unit * 0.24;
        final main = Path()
          ..moveTo(-r * 0.22, -r)
          ..cubicTo(r * 0.38, -r * 0.55, r * 0.42, r * 0.52, -r * 0.18, r);
        final inner = Path()
          ..moveTo(r * 0.05, -r)
          ..cubicTo(r * 0.62, -r * 0.55, r * 0.66, r * 0.52, r * 0.08, r);
        canvas.drawPath(main, ink);
        canvas.drawPath(
          inner,
          Paint()
            ..color = ThreeDartSpec.inkFine
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.95 * strokeScale
            ..strokeCap = StrokeCap.round
            ..isAntiAlias = true,
        );
        // Delicate shoulder & underarm bias notch ticks
        canvas.drawLine(Offset(-r * 0.22, -r), Offset(r * 0.05, -r), ink);
        canvas.drawLine(Offset(-r * 0.18, r), Offset(r * 0.08, r), ink);
        // Subtle tiny gold armhole finish dot at mid-curve
        canvas.drawCircle(
          Offset(r * 0.46, 0),
          1.7 * strokeScale,
          Paint()..color = goldTrim,
        );
      }
      canvas.restore();
    }
  }

  /// Paints attached **Batch S2** sleeves directly on [ThreeDartSpec]'s exact
  /// pixel-verified shoulder tip & armhole seam.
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

    final ink = Paint()
      ..color = ThreeDartSpec.inkOuter
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.75 * strokeScale
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    final fine = Paint()
      ..color = ThreeDartSpec.inkFine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.95 * strokeScale
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    if (style == BasicSleeveStyle.sleeveless) {
      // Zero sleeve — delicate finished armhole bias binding hairline
      final bind = Path()
        ..moveTo(shX - sign * 0.6, shY + 1.0)
        ..cubicTo(
          shX - sign * h * 0.012,
          shY + h * (isFront ? 0.14 : 0.18),
          armX - sign * h * 0.010,
          shY + h * (isFront ? 0.28 : 0.36),
          armX - sign * 0.6,
          armY - 1.0,
        );
      canvas.drawPath(bind, fine..color = goldTrim.withValues(alpha: 0.72));
      return;
    }

    if (style == BasicSleeveStyle.boxPleatCap) {
      // Sculpted cap with subtle raised shoulder crown & twin box-pleat folds
      final capEndX = shX + sign * h * 0.275;
      final capEndY = shY + h * 0.250;
      final tuckY = armY - h * 0.045;
      final p = Path()
        ..moveTo(shX - sign * 1.5, shY)
        ..cubicTo(
          shX + sign * h * 0.125,
          shY - h * 0.045, // raised box-pleat loft at crown
          shX + sign * h * 0.220,
          shY + h * 0.080,
          capEndX,
          capEndY,
        )
        ..quadraticBezierTo(
          shX + sign * h * 0.125,
          tuckY + h * 0.025,
          armX,
          tuckY,
        )
        ..close();
      canvas.drawPath(p, FlatKitPalette.fill(fillColor));

      // Center box-pleat depth panel & crisp twin fold lines
      final pleat = Path()
        ..moveTo(shX + sign * h * 0.048, shY + h * 0.002)
        ..lineTo(shX + sign * h * 0.132, shY + h * 0.022)
        ..lineTo(shX + sign * h * 0.215, capEndY + h * 0.022)
        ..lineTo(shX + sign * h * 0.145, capEndY + h * 0.052)
        ..close();
      canvas.drawPath(pleat, Paint()..color = pleatTint.withValues(alpha: 0.56));
      canvas.drawPath(pleat, fine..color = ThreeDartSpec.inkSeam);
      canvas.drawPath(p, ink);
      return;
    }

    // --- FULL SLEEVE: silky C1-tangent cap flowing down past waist to wrist ---
    final pOuter = Offset(shX + sign * h * 0.640, shY + h * 1.225);
    final pInner = Offset(pOuter.dx - sign * h * 0.125, pOuter.dy + h * 0.070);
    final pJoin = Offset(shX + sign * h * 0.290, shY + h * 0.265);
    final dSeg = pOuter - pJoin;
    final dLen = math.max(1.0, dSeg.distance);
    final c2 = pJoin - (dSeg / dLen) * (h * 0.095);

    final slv = Path()
      ..moveTo(shX - sign * 1.5, shY)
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

    canvas.drawPath(slv, FlatKitPalette.fill(fillColor));
    canvas.drawPath(slv, ink);

    // Subtle TailorTrix hairline wrist hem top-stitch
    final sOuter = Offset.lerp(pJoin, pOuter, 0.945)!;
    final sInner = Offset.lerp(Offset(armX, armY), pInner, 0.945)!;
    canvas.drawLine(sOuter, sInner, fine);
  }
}
