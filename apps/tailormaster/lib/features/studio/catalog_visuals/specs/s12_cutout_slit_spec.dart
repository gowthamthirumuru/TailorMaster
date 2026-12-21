import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import '../flat_kit_core.dart';
import 'three_dart_spec.dart';

/// Hand-crafted **Batch S12 TailorTrix-exact 2D specs** for the **Cutout &
/// Slit Sleeve Family**:
///
/// - [BasicSleeveStyle.coldShoulder]: Sleek elbow sleeve with a clean rounded
///   upper-shoulder **cold-shoulder cutout** showing crisp white negative space
///   rimmed by blueprint-navy & antique-gold piping!
/// - [BasicSleeveStyle.keyholeSleeve]: Elbow-length sleeve with a centered
///   vertical **teardrop keyhole window** above a neat cuff band & gold button.
/// - [BasicSleeveStyle.slitOpenForearm]: Slender long sleeve opening into a
///   graceful **forearm split vent** accented with an antique-gold anchor bead.
class S12CutoutSlitSpec {
  const S12CutoutSlitSpec._();

  static const Color cuffTint = Color(0xFFDCE8F3);
  static const Color goldTrim = Color(0xFF9E741E);

  static bool handles(BasicSleeveStyle style) =>
      style == BasicSleeveStyle.coldShoulder ||
      style == BasicSleeveStyle.keyholeSleeve ||
      style == BasicSleeveStyle.slitOpenForearm;

  /// Pure-white TailorTrix paired sleeve card flat for S12.
  static void paintPairCard(Canvas canvas, Size size, BasicSleeveStyle style) {
    FlatKitPalette.paintCardBackground(canvas, size);
    final w = size.width;
    final h = size.height;
    final unit = math.min(w, h);
    final strokeScale = (unit / 100.0).clamp(0.75, 2.0);
    final cx = w * 0.5;
    final cy = h * 0.50;

    final fill = FlatKitPalette.fill(FlatKitPalette.paper);
    final cutoutFill = Paint()..color = const Color(0xFFF3F6FA);
    final ink = Paint()
      ..color = ThreeDartSpec.inkOuter
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.42 * strokeScale
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    final goldRing = Paint()
      ..color = goldTrim
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.95 * strokeScale
      ..isAntiAlias = true;

    for (final s in const [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(cx + s * w * 0.22, cy);
      if (s < 0) canvas.scale(-1.0, 1.0);
      canvas.rotate(-0.18);

      final isLong = style == BasicSleeveStyle.slitOpenForearm;
      final len = unit * (isLong ? 0.68 : 0.56);
      final topW = unit * 0.098;
      final botW = unit * (isLong ? 0.056 : 0.068);
      final y0 = -len * 0.50;
      final y1 = len * 0.50;
      final capDrop = math.min(len * 0.34, topW * 1.85);

      final slv = Path()
        ..moveTo(-topW * 0.48, y0 + capDrop * 0.06)
        ..cubicTo(
          topW * 0.32,
          y0 - capDrop * 0.14,
          topW * 0.92,
          y0 + capDrop * 0.32,
          topW * 0.98,
          y0 + capDrop,
        )
        ..lineTo(botW * 0.92, y1)
        ..lineTo(-botW * 0.72, y1)
        ..cubicTo(
          -botW * 0.78,
          y0 + len * 0.55,
          -topW * 0.64,
          y0 + capDrop * 0.65,
          -topW * 0.48,
          y0 + capDrop * 0.06,
        )
        ..close();
      canvas.drawPath(slv, fill);

      if (style == BasicSleeveStyle.coldShoulder) {
        // Crisp rounded oval shoulder cutout revealing negative space
        final cutRect = Rect.fromCenter(
          center: Offset(topW * 0.26, y0 + capDrop * 0.68),
          width: topW * 1.06,
          height: capDrop * 0.88,
        );
        canvas.drawOval(cutRect, cutoutFill);
        canvas.drawOval(cutRect, goldRing);
        canvas.drawOval(cutRect, ink);
      } else if (style == BasicSleeveStyle.keyholeSleeve) {
        // Delicate teardrop keyhole cutout centered above cuff band
        final kTop = y0 + len * 0.36;
        final kBot = y1 - len * 0.20;
        final kW = botW * 0.62;
        final keyhole = Path()
          ..moveTo(botW * 0.12, kTop)
          ..cubicTo(kW * 1.05, (kTop + kBot) * 0.52, kW * 0.85, kBot, botW * 0.12, kBot)
          ..cubicTo(-kW * 0.62, kBot, -kW * 0.82, (kTop + kBot) * 0.52, botW * 0.12, kTop)
          ..close();
        canvas.drawPath(keyhole, cutoutFill);
        canvas.drawPath(keyhole, ink);
        // Cuff band at hem
        final bandH = math.max(4.5, len * 0.085);
        final band = Rect.fromLTRB(-botW * 0.74, y1 - bandH, botW * 0.94, y1);
        canvas.drawRect(band, Paint()..color = cuffTint.withValues(alpha: 0.72));
        canvas.drawRect(band, ink);
        canvas.drawCircle(Offset(botW * 0.12, y1 - bandH * 0.5), 1.45 * strokeScale, Paint()..color = goldTrim);
      } else {
        // Slit / Open Forearm: graceful split vent triangle rising from wrist hem
        final apexY = y0 + len * 0.50;
        final slit = Path()
          ..moveTo(botW * 0.12, apexY)
          ..quadraticBezierTo(botW * 0.42, y1 - len * 0.14, botW * 0.56, y1 + 1)
          ..lineTo(-botW * 0.32, y1 + 1)
          ..quadraticBezierTo(-botW * 0.18, y1 - len * 0.14, botW * 0.12, apexY)
          ..close();
        canvas.drawPath(slit, cutoutFill);
        canvas.drawPath(slit, ink);
        canvas.drawCircle(Offset(botW * 0.12, apexY), 1.75 * strokeScale, Paint()..color = goldTrim);
      }

      canvas.drawPath(slv, ink);
      canvas.restore();
    }
  }

  /// Paints attached **Batch S12** Cutout & Slit sleeves onto [ThreeDartSpec].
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

    final isLong = style == BasicSleeveStyle.slitOpenForearm;
    final outX = isLong ? 0.575 : 0.485;
    final outY = isLong ? 1.015 : 0.785;
    final cuffDx = isLong ? 0.150 : 0.182;
    final cuffDy = isLong ? 0.086 : 0.108;

    final pOuter = Offset(shX + sign * h * outX, shY + h * outY);
    final pInner = Offset(pOuter.dx - sign * h * cuffDx, pOuter.dy + h * cuffDy);
    final pJoin = Offset(shX + sign * h * 0.290, shY + h * 0.265);
    final dSeg = pOuter - pJoin;
    final c2 = pJoin - (dSeg / math.max(1.0, dSeg.distance)) * (h * 0.095);

    final ink = Paint()
      ..color = ThreeDartSpec.inkOuter
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.72 * strokeScale
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    final whiteHole = Paint()..color = Colors.white;
    final goldDot = Paint()..color = goldTrim;

    final slv = Path()
      ..moveTo(shX - sign * 1.4, shY)
      ..cubicTo(shX + sign * h * 0.165, shY + h * 0.022, c2.dx, c2.dy, pJoin.dx, pJoin.dy)
      ..lineTo(pOuter.dx, pOuter.dy)
      ..lineTo(pInner.dx, pInner.dy)
      ..lineTo(armX, armY)
      ..close();
    canvas.drawPath(slv, FlatKitPalette.fill(fillColor));

    if (style == BasicSleeveStyle.coldShoulder) {
      // Crisp oval cold-shoulder cutout punched cleanly near shoulder cap
      final center = Offset(shX + sign * h * 0.155, shY + h * 0.215);
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(sign * 0.56);
      final oval = Rect.fromCenter(center: Offset.zero, width: h * 0.165, height: h * 0.245);
      canvas.drawOval(oval, whiteHole);
      canvas.drawOval(
        oval,
        Paint()
          ..color = goldTrim.withValues(alpha: 0.72)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0 * strokeScale
          ..isAntiAlias = true,
      );
      canvas.drawOval(oval, ink);
      canvas.restore();
    } else if (style == BasicSleeveStyle.keyholeSleeve) {
      // Centered vertical teardrop keyhole cutout on outer arm above cuff band
      final midTop = Offset.lerp(pJoin, Offset(armX, armY), 0.42)!;
      final midBot = Offset.lerp(pOuter, pInner, 0.42)!;
      final kApex = Offset.lerp(midTop, midBot, 0.24)!;
      final kBase = Offset.lerp(midTop, midBot, 0.74)!;
      final dAxis = pInner - pOuter;
      final wU = (dAxis / math.max(1.0, dAxis.distance)) * (h * 0.052);
      final keyhole = Path()
        ..moveTo(kApex.dx, kApex.dy)
        ..cubicTo(
          (kApex.dx + kBase.dx) * 0.5 + wU.dx,
          (kApex.dy + kBase.dy) * 0.5 + wU.dy,
          kBase.dx + wU.dx * 0.85,
          kBase.dy + wU.dy * 0.85,
          kBase.dx,
          kBase.dy,
        )
        ..cubicTo(
          kBase.dx - wU.dx * 0.85,
          kBase.dy - wU.dy * 0.85,
          (kApex.dx + kBase.dx) * 0.5 - wU.dx,
          (kApex.dy + kBase.dy) * 0.5 - wU.dy,
          kApex.dx,
          kApex.dy,
        )
        ..close();
      canvas.drawPath(keyhole, whiteHole);
      canvas.drawPath(keyhole, ink);

      // Clean cuff band + tiny gold button dot
      final c0 = Offset.lerp(pJoin, pOuter, 0.86)!;
      final c1 = Offset.lerp(Offset(armX, armY), pInner, 0.86)!;
      final band = Path()
        ..moveTo(c0.dx, c0.dy)
        ..lineTo(pOuter.dx, pOuter.dy)
        ..lineTo(pInner.dx, pInner.dy)
        ..lineTo(c1.dx, c1.dy)
        ..close();
      canvas.drawPath(band, Paint()..color = cuffTint.withValues(alpha: 0.45));
      canvas.drawPath(band, ink);
      canvas.drawCircle(
        Offset.lerp((c0 + c1) * 0.5, (pOuter + pInner) * 0.5, 0.5)!,
        math.max(1.8, h * 0.018),
        goldDot,
      );
    } else {
      // Slit / Open Forearm: triangular open vent rising cleanly from cuff hem
      final hemMid = Offset.lerp(pOuter, pInner, 0.45)!;
      final upperMid = Offset.lerp(pJoin, Offset(armX, armY), 0.45)!;
      final apex = Offset.lerp(upperMid, hemMid, 0.46)!;
      final vL = Offset.lerp(pOuter, pInner, 0.24)!;
      final vR = Offset.lerp(pOuter, pInner, 0.66)!;
      final slit = Path()
        ..moveTo(apex.dx, apex.dy)
        ..lineTo(vL.dx, vL.dy)
        ..lineTo(vR.dx, vR.dy)
        ..close();
      canvas.drawPath(slit, whiteHole);
      canvas.drawPath(slit, ink);
      canvas.drawCircle(apex, math.max(2.0, h * 0.020), goldDot);
    }

    canvas.drawPath(slv, ink);
  }
}
