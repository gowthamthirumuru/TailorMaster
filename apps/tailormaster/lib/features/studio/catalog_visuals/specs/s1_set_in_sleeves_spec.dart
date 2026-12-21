import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import '../flat_kit_core.dart';
import 'three_dart_spec.dart';

/// Shared **TailorTrix-exact sleeve framing & Batch S1 set-in sleeve specs**
/// (`cap`, `short`, `basic`, `elbow`, `threeQuarter`).
///
/// Mirrors TailorTrix's uploaded sleeve picker cards (`media_1797831763605_a399be63.jpg`
/// & `media_1797831767522_15225399.jpg`):
/// - **Picker cards:** crisp symmetrical paired Left + Right silhouettes on pure
///   `#FFFFFF` in `#0E3A5D`/`#15466C` blueprint-navy ink (zero peach arms, zero
///   clunky polygons).
/// - **Live Blouse:** anchored identically onto [ThreeDartSpec]'s pixel-verified
///   shoulder tip & armhole seam, with automatic vertical breathing room for
///   elbow / 3/4th / full / Victorian / Pliegues sleeves so cuffs never clip!
class S1SetInSleevesSpec {
  const S1SetInSleevesSpec._();

  static bool handles(BasicSleeveStyle style) =>
      style == BasicSleeveStyle.cap ||
      style == BasicSleeveStyle.short ||
      style == BasicSleeveStyle.basic ||
      style == BasicSleeveStyle.elbow ||
      style == BasicSleeveStyle.threeQuarter;

  /// Adjusts `ThreeDartSpec` bodice scale so long sleeves extending below the
  /// waist hem fit cleanly inside `LIVE BLOUSE` with crisp margins (matching
  /// TailorTrix's `Victorius` / `Pliegues` framing). Returns `1.0` for short
  /// sleeves so Batch `B0–B9` remain pixel-identical!
  static double frameScaleMultiplier(BasicSleeveStyle style) => switch (style) {
        BasicSleeveStyle.elbow ||
        BasicSleeveStyle.elbowPuff ||
        BasicSleeveStyle.doublePuff ||
        BasicSleeveStyle.bell ||
        BasicSleeveStyle.balloonBulb ||
        BasicSleeveStyle.lantern ||
        BasicSleeveStyle.tulip ||
        BasicSleeveStyle.coldShoulder ||
        BasicSleeveStyle.keyholeSleeve ||
        BasicSleeveStyle.maggamFramedElbow ||
        BasicSleeveStyle.singleRuffleFrill ||
        BasicSleeveStyle.doubleMultiTierRuffle ||
        BasicSleeveStyle.bowTieCuff ||
        BasicSleeveStyle.smockedElastic ||
        BasicSleeveStyle.umbrellaCircular ||
        BasicSleeveStyle.capeMiniCloak =>
          0.90,
        BasicSleeveStyle.threeQuarter ||
        BasicSleeveStyle.full ||
        BasicSleeveStyle.victorian ||
        BasicSleeveStyle.legOfMutton ||
        BasicSleeveStyle.juliet ||
        BasicSleeveStyle.plieguesAccordion ||
        BasicSleeveStyle.bishop ||
        BasicSleeveStyle.shirtCuffed ||
        BasicSleeveStyle.gauntletForearm ||
        BasicSleeveStyle.elbowBell ||
        BasicSleeveStyle.doubleTieredBell ||
        BasicSleeveStyle.slitOpenForearm ||
        BasicSleeveStyle.oneShoulderDrape ||
        BasicSleeveStyle.dolmanBatwing ||
        BasicSleeveStyle.kimonoRaglan =>
          0.82,
        _ => 1.0,
      };

  /// Gentle vertical shift (`topBias`) keeping long hanging cuffs off the bottom
  /// edge while preserving `0.48` on all classic short/basic sleeves.
  static double topBiasFor(BasicSleeveStyle style) {
    final m = frameScaleMultiplier(style);
    if (m <= 0.84) return 0.24;
    if (m <= 0.92) return 0.34;
    return 0.48;
  }

  /// Renders a crisp **TailorTrix-style symmetrical paired sleeve card** on
  /// pure `#FFFFFF` — progressive natural lengths & angles from `cap` to `3/4th`.
  static void paintPairCard(Canvas canvas, Size size, BasicSleeveStyle style) {
    FlatKitPalette.paintCardBackground(canvas, size);
    final w = size.width;
    final h = size.height;
    final unit = math.min(w, h);
    final strokeScale = (unit / 100.0).clamp(0.75, 2.0);
    final cx = w * 0.5;
    final cy = h * 0.50;

    // Measured progressive TailorTrix card geometry (`lenH`, `topW`, `botW`, `tilt`, `spreadX`)
    final (lenFrac, topWFrac, botWFrac, tiltRad, spreadFrac, showHemStitch) =
        switch (style) {
      BasicSleeveStyle.cap => (0.24, 0.085, 0.068, 0.40, 0.20, false),
      BasicSleeveStyle.short => (0.31, 0.095, 0.080, 0.34, 0.21, false),
      BasicSleeveStyle.basic => (0.40, 0.098, 0.078, 0.29, 0.215, false),
      BasicSleeveStyle.elbow => (0.56, 0.098, 0.068, 0.23, 0.22, true),
      _ => (0.68, 0.095, 0.056, 0.19, 0.225, true), // threeQuarter
    };

    final len = unit * lenFrac;
    final topW = unit * topWFrac;
    final botW = unit * botWFrac;
    final spread = w * spreadFrac;

    final fillPaint = FlatKitPalette.fill(FlatKitPalette.paper);
    final ink = Paint()
      ..color = ThreeDartSpec.inkOuter
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.45 * strokeScale
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    final hemStitch = Paint()
      ..color = ThreeDartSpec.inkFine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85 * strokeScale
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    for (final s in const [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(cx + s * spread, cy);
      if (s < 0) canvas.scale(-1.0, 1.0);
      // Negative tilt leans shoulder cap inward & cuff naturally outward (`/  \`),
      // matching TailorTrix's exact picker cards (`media_1797831763605_a399be63.jpg`).
      canvas.rotate(-tiltRad);

      final y0 = -len * 0.50;
      final y1 = len * 0.50;

      if (style == BasicSleeveStyle.cap) {
        // Delicate curved cap wedge matching TailorTrix's Cap Sleeve card
        final cap = Path()
          ..moveTo(-topW * 0.55, y0)
          ..cubicTo(
            topW * 0.45,
            y0 - len * 0.06,
            topW * 1.15,
            y0 + len * 0.38,
            botW * 0.85,
            y1 * 0.82,
          )
          ..quadraticBezierTo(0, y1 * 1.08, -topW * 0.65, y1 * 0.90)
          ..quadraticBezierTo(-topW * 0.50, 0, -topW * 0.55, y0)
          ..close();
        canvas.drawPath(cap, fillPaint);
        canvas.drawPath(cap, ink);
      } else {
        // Slender rounded-cap sleeve tapering gracefully to a crisp flat hem
        final capDrop = math.min(len * 0.36, topW * 1.85);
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
          // Slightly arched inner underarm edge mirroring real arm hang
          ..cubicTo(
            -botW * 0.78,
            y0 + len * 0.55,
            -topW * 0.64,
            y0 + capDrop * 0.65,
            -topW * 0.48,
            y0 + capDrop * 0.06,
          )
          ..close();
        canvas.drawPath(slv, fillPaint);
        canvas.drawPath(slv, ink);

        if (showHemStitch) {
          final sy = y1 - math.max(3.0, len * 0.065);
          canvas.drawLine(
            Offset(-botW * 0.66, sy),
            Offset(botW * 0.85, sy),
            hemStitch,
          );
        }
      }

      canvas.restore();
    }
  }

  /// Paints an attached **Batch S1** sleeve directly on [ThreeDartSpec]'s exact
  /// pixel-verified shoulder tip `(shX, shY)` & armhole seam `(armX, armY)`.
  static void paintAttached(
    Canvas canvas,
    FlatBodiceBox b, {
    required double sign,
    required BasicSleeveStyle style,
    required double strokeScale,
    Color fillColor = FlatKitPalette.paper,
    bool isFront = true,
  }) {
    // Keep exact pixel-verified TailorTrix short & basic sleeves locked!
    if (style == BasicSleeveStyle.short || style == BasicSleeveStyle.basic) {
      ThreeDartSpec.paintCardShortSleeve(
        canvas,
        b,
        sign: sign,
        strokeScale: strokeScale,
        fillColor: fillColor,
        reachScale: style == BasicSleeveStyle.basic ? 1.0 : 0.88,
        isFront: isFront,
      );
      return;
    }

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

    if (style == BasicSleeveStyle.cap) {
      // Snug curved cap sweeping gracefully over shoulder and tucking above armpit
      final capEndX = shX + sign * h * 0.215;
      final capEndY = shY + h * 0.195;
      final tuckY = armY - h * 0.085;
      final p = Path()
        ..moveTo(shX - sign * 1.5, shY)
        ..cubicTo(
          shX + sign * h * 0.125,
          shY + h * 0.022,
          shX + sign * h * 0.185,
          shY + h * 0.095,
          capEndX,
          capEndY,
        )
        ..quadraticBezierTo(
          shX + sign * h * 0.105,
          tuckY + h * 0.015,
          armX,
          tuckY,
        )
        ..close();
      canvas.drawPath(p, FlatKitPalette.fill(fillColor));
      canvas.drawPath(p, ink);
      return;
    }

    // Elbow & 3/4th: silky TailorTrix rounded cap -> straight tapered diagonal -> crisp slanted cuff
    final isElbow = style == BasicSleeveStyle.elbow;
    final outX = isElbow ? 0.485 : 0.575;
    final outY = isElbow ? 0.785 : 1.015;
    final cuffDx = isElbow ? 0.182 : 0.150;
    final cuffDy = isElbow ? 0.108 : 0.086;

    final pOuter = Offset(shX + sign * h * outX, shY + h * outY);
    final pInner = Offset(pOuter.dx - sign * h * cuffDx, pOuter.dy + h * cuffDy);
    // Exact C1-tangent join: cubic control point `c2` sits strictly on the
    // straight forearm seam vector so cap-to-sleeve transition has zero kink.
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

    // Subtle TailorTrix hairline hem top-stitch inside cuff
    final t = isElbow ? 0.915 : 0.935;
    final sOuter = Offset.lerp(pJoin, pOuter, t)!;
    final sInner = Offset.lerp(Offset(armX, armY), pInner, t)!;
    canvas.drawLine(sOuter, sInner, fine);
  }
}
