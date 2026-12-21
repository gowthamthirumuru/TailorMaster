import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import '../flat_kit_core.dart';
import 'three_dart_spec.dart';

/// Hand-crafted **Batch S13 TailorTrix-exact 2D specs** (completes ALL
/// `42 / 42` Blouse Sleeves!):
///
/// - [BasicSleeveStyle.maggamFramedElbow]: Classic bridal elbow sleeve bearing
///   an antique-gold **Maggam / Aari embroidery safe-zone border**, woven cuff
///   band & tiny diamond motif sparkle cues.
/// - [BasicSleeveStyle.dolmanBatwing]: Sweeping architectural **Dolman /
///   Batwing** sleeve featuring a deep curved underarm wing tapering neatly
///   to a slim cuff.
/// - [BasicSleeveStyle.kimonoRaglan]: Relaxed **Kimono / Raglan** sleeve with
///   crisp angled raglan diagonal shoulder seam sweeping from the collar edge
///   into the armhole base!
class S13MaggamDolmanRaglanSpec {
  const S13MaggamDolmanRaglanSpec._();

  static const Color goldTrim = Color(0xFF9E741E);
  static const Color goldFill = Color(0xFFDFC178);
  static const Color accentTint = Color(0xFFDCE8F3);

  static bool handles(BasicSleeveStyle style) =>
      style == BasicSleeveStyle.maggamFramedElbow ||
      style == BasicSleeveStyle.dolmanBatwing ||
      style == BasicSleeveStyle.kimonoRaglan;

  /// Pure-white TailorTrix paired sleeve card flat for S13.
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
    final goldPen = Paint()
      ..color = goldTrim
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15 * strokeScale
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    final seam = Paint()
      ..color = ThreeDartSpec.inkSeam
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0 * strokeScale
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    for (final s in const [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(cx + s * w * 0.22, cy);
      if (s < 0) canvas.scale(-1.0, 1.0);

      if (style == BasicSleeveStyle.maggamFramedElbow) {
        canvas.rotate(-0.18);
        final len = unit * 0.58;
        final topW = unit * 0.100;
        final botW = unit * 0.072;
        final y0 = -len * 0.50;
        final y1 = len * 0.50;
        final capDrop = math.min(len * 0.34, topW * 1.85);
        final slv = Path()
          ..moveTo(-topW * 0.48, y0 + capDrop * 0.06)
          ..cubicTo(topW * 0.32, y0 - capDrop * 0.14, topW * 0.92, y0 + capDrop * 0.32, topW * 0.98, y0 + capDrop)
          ..lineTo(botW * 0.92, y1)
          ..lineTo(-botW * 0.72, y1)
          ..cubicTo(-botW * 0.78, y0 + len * 0.55, -topW * 0.64, y0 + capDrop * 0.65, -topW * 0.48, y0 + capDrop * 0.06)
          ..close();
        canvas.drawPath(slv, fill);

        // Antique-gold Maggam border band + inner embroidery safe-zone frame
        final bandH = math.max(5.5, len * 0.12);
        final band = Rect.fromLTRB(-botW * 0.74, y1 - bandH, botW * 0.94, y1);
        canvas.drawRect(band, Paint()..color = goldFill.withValues(alpha: 0.72));
        canvas.drawRect(band, goldPen);

        final fTop = y0 + capDrop * 0.78;
        final fBot = y1 - bandH - 3.5;
        final frame = Path()
          ..moveTo(-topW * 0.25, fTop)
          ..lineTo(topW * 0.62, fTop)
          ..lineTo(botW * 0.58, fBot)
          ..lineTo(-botW * 0.38, fBot)
          ..close();
        canvas.drawPath(frame, goldPen);
        // Tiny centered gold diamond motif cue inside embroidery frame
        final midY = (fTop + fBot) * 0.5;
        final midX = botW * 0.12;
        final dR = unit * 0.026;
        canvas.drawPath(
          Path()
            ..moveTo(midX, midY - dR)
            ..lineTo(midX + dR * 0.85, midY)
            ..lineTo(midX, midY + dR)
            ..lineTo(midX - dR * 0.85, midY)
            ..close(),
          Paint()..color = goldTrim,
        );
        canvas.drawPath(slv, ink);
      } else if (style == BasicSleeveStyle.dolmanBatwing) {
        // Sweeping deep underarm batwing curve tapering to slim cuff
        canvas.rotate(-0.18);
        final slv = Path()
          ..moveTo(-unit * 0.095, -unit * 0.34)
          ..cubicTo(unit * 0.08, -unit * 0.36, unit * 0.18, -unit * 0.12, unit * 0.145, unit * 0.32)
          ..lineTo(unit * 0.060, unit * 0.32)
          // Deep graceful batwing crescent underarm sweep
          ..cubicTo(-unit * 0.02, unit * 0.14, -unit * 0.175, unit * 0.12, -unit * 0.145, -unit * 0.10)
          ..lineTo(-unit * 0.095, -unit * 0.34)
          ..close();
        canvas.drawPath(slv, Paint()..color = accentTint.withValues(alpha: 0.34));
        canvas.drawPath(slv, ink);
        canvas.drawLine(Offset(unit * 0.062, unit * 0.285), Offset(unit * 0.142, unit * 0.285), seam);
      } else {
        // Kimono / Raglan: crisp diagonal shoulder seam slicing down to armhole
        canvas.rotate(-0.16);
        final slv = Path()
          ..moveTo(-unit * 0.072, -unit * 0.35)
          ..lineTo(unit * 0.015, -unit * 0.31)
          ..cubicTo(unit * 0.088, -unit * 0.22, unit * 0.105, -unit * 0.08, unit * 0.074, unit * 0.33)
          ..lineTo(-unit * 0.020, unit * 0.33)
          ..lineTo(-unit * 0.056, -unit * 0.04)
          ..close();
        canvas.drawPath(slv, fill);
        // Signature raglan diagonal yoke seam tint across upper shoulder
        final yoke = Path()
          ..moveTo(-unit * 0.072, -unit * 0.35)
          ..lineTo(unit * 0.015, -unit * 0.31)
          ..lineTo(-unit * 0.056, -unit * 0.04)
          ..close();
        canvas.drawPath(yoke, Paint()..color = accentTint.withValues(alpha: 0.65));
        canvas.drawLine(Offset(unit * 0.015, -unit * 0.31), Offset(-unit * 0.056, -unit * 0.04), goldPen);
        canvas.drawLine(Offset(-unit * 0.022, unit * 0.295), Offset(unit * 0.072, unit * 0.295), seam);
        canvas.drawPath(slv, ink);
      }

      canvas.restore();
    }
  }

  /// Paints attached **Batch S13** sleeves onto [ThreeDartSpec].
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
    final goldPen = Paint()
      ..color = goldTrim
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15 * strokeScale
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    if (style == BasicSleeveStyle.maggamFramedElbow) {
      final pOuter = Offset(shX + sign * h * 0.485, shY + h * 0.785);
      final pInner = Offset(pOuter.dx - sign * h * 0.182, pOuter.dy + h * 0.108);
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

      // Woven antique-gold Maggam cuff border
      final b0 = Offset.lerp(pJoin, pOuter, 0.85)!;
      final b1 = Offset.lerp(Offset(armX, armY), pInner, 0.85)!;
      final border = Path()
        ..moveTo(b0.dx, b0.dy)
        ..lineTo(pOuter.dx, pOuter.dy)
        ..lineTo(pInner.dx, pInner.dy)
        ..lineTo(b1.dx, b1.dy)
        ..close();
      canvas.drawPath(border, Paint()..color = goldFill.withValues(alpha: 0.78));
      canvas.drawPath(border, goldPen);

      // Embroidery safe-zone frame trapezoid + centered diamond motif
      final fTL = Offset.lerp(pJoin, Offset(armX, armY), 0.22)!;
      final fTR = Offset.lerp(pJoin, Offset(armX, armY), 0.76)!;
      final fBL = Offset.lerp(b0, b1, 0.22)!;
      final fBR = Offset.lerp(b0, b1, 0.76)!;
      final frame = Path()
        ..moveTo(Offset.lerp(fTL, fBL, 0.18)!.dx, Offset.lerp(fTL, fBL, 0.18)!.dy)
        ..lineTo(Offset.lerp(fTR, fBR, 0.18)!.dx, Offset.lerp(fTR, fBR, 0.18)!.dy)
        ..lineTo(Offset.lerp(fTR, fBR, 0.86)!.dx, Offset.lerp(fTR, fBR, 0.86)!.dy)
        ..lineTo(Offset.lerp(fTL, fBL, 0.86)!.dx, Offset.lerp(fTL, fBL, 0.86)!.dy)
        ..close();
      canvas.drawPath(frame, goldPen);
      final ctr = ((fTL + fTR + fBL + fBR) * 0.25);
      final dR = math.max(2.5, h * 0.036);
      canvas.drawPath(
        Path()
          ..moveTo(ctr.dx, ctr.dy - dR)
          ..lineTo(ctr.dx + dR * 0.8, ctr.dy)
          ..lineTo(ctr.dx, ctr.dy + dR)
          ..lineTo(ctr.dx - dR * 0.8, ctr.dy)
          ..close(),
        Paint()..color = goldTrim,
      );
      canvas.drawPath(slv, ink);
      return;
    }

    if (style == BasicSleeveStyle.dolmanBatwing) {
      // Sweeping deep batwing web anchored near lower waist side curving out to sleek cuff
      final pOuter = Offset(shX + sign * h * 0.565, shY + h * 1.005);
      final pInner = Offset(pOuter.dx - sign * h * 0.145, pOuter.dy + h * 0.088);
      final waistAnchor = Offset(b.cx + sign * h * 0.388, b.hemY - h * 0.04);
      final slv = Path()
        ..moveTo(shX - sign * h * 0.04, shY)
        ..cubicTo(
          shX + sign * h * 0.24,
          shY + h * 0.03,
          shX + sign * h * 0.42,
          shY + h * 0.34,
          pOuter.dx,
          pOuter.dy,
        )
        ..lineTo(pInner.dx, pInner.dy)
        // Dramatic sweeping batwing crescent web back down to side waist
        ..cubicTo(
          shX + sign * h * 0.20,
          shY + h * 0.78,
          waistAnchor.dx + sign * h * 0.08,
          waistAnchor.dy - h * 0.06,
          waistAnchor.dx,
          waistAnchor.dy,
        )
        ..lineTo(armX, armY)
        ..close();
      canvas.drawPath(slv, fill);
      canvas.drawLine(
        Offset.lerp(Offset(shX + sign * h * 0.32, shY + h * 0.34), pOuter, 0.92)!,
        Offset.lerp(Offset(shX + sign * h * 0.20, shY + h * 0.62), pInner, 0.92)!,
        Paint()
          ..color = ThreeDartSpec.inkFine
          ..strokeWidth = 0.92 * strokeScale,
      );
      canvas.drawPath(slv, ink);
      return;
    }

    // --- KIMONO / RAGLAN: C1 sleeve + crisp angled raglan shoulder seam ---
    final pOuter = Offset(shX + sign * h * 0.565, shY + h * 1.010);
    final pInner = Offset(pOuter.dx - sign * h * 0.148, pOuter.dy + h * 0.088);
    final pJoin = Offset(shX + sign * h * 0.290, shY + h * 0.265);
    final dSeg = pOuter - pJoin;
    final c2 = pJoin - (dSeg / math.max(1.0, dSeg.distance)) * (h * 0.095);
    final neckCorner = Offset(b.cx + sign * h * 0.244, b.topY + h * 0.008);

    final slv = Path()
      ..moveTo(neckCorner.dx, neckCorner.dy)
      ..lineTo(shX, shY)
      ..cubicTo(shX + sign * h * 0.165, shY + h * 0.022, c2.dx, c2.dy, pJoin.dx, pJoin.dy)
      ..lineTo(pOuter.dx, pOuter.dy)
      ..lineTo(pInner.dx, pInner.dy)
      ..lineTo(armX, armY)
      ..close();
    canvas.drawPath(slv, fill);
    canvas.drawPath(slv, ink);

    // Signature antique-gold diagonal raglan seam running from neck to underarm
    canvas.drawLine(neckCorner, Offset(armX, armY), goldPen);
  }

  /// Unclipped foreground **raglan diagonal seam overlay** painted on top of
  /// the bodice shoulder corners so it stays unmistakably crisp on white & silk!
  static void paintRaglanSeamOverlay(
    Canvas canvas,
    FlatBodiceBox b, {
    required double neckHW,
    required double strokeScale,
    required bool isFront,
  }) {
    final h = b.height;
    final topY = b.topY + h * 0.006;
    final armX = h * (isFront ? 0.478 : 0.510);
    final armY = b.topY + h * (isFront ? 0.390 : 0.490);
    final goldPen = Paint()
      ..color = goldTrim
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.55 * strokeScale
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    final edgeTint = Paint()
      ..color = accentTint.withValues(alpha: 0.24)
      ..style = PaintingStyle.fill;

    for (final s in const [-1.0, 1.0]) {
      final nPt = Offset(b.cx + s * neckHW, topY);
      final shPt = Offset(b.cx + s * h * (isFront ? 0.480 : 0.494), b.topY + h * (isFront ? 0.025 : 0.022));
      final aPt = Offset(b.cx + s * armX, armY);
      canvas.drawPath(
        Path()
          ..moveTo(nPt.dx, nPt.dy)
          ..lineTo(shPt.dx, shPt.dy)
          ..lineTo(aPt.dx, aPt.dy)
          ..close(),
        edgeTint,
      );
      canvas.drawLine(nPt, aPt, goldPen);
    }
  }
}
