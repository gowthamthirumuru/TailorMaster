import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import 'flat_kit_core.dart';

/// Shared TailorTrix-style vector flat drawers for:
/// - **42 symmetrical paired sleeve flats** ([paintSleevePairFlat])
/// - **42 attached bodice sleeves** ([paintAttachedSleeveFlat])
/// - **34 back-drop cutouts / closures** ([paintBackDropFlat])
/// - **26 patches / yokes / borders** ([paintPatchFlat])
/// - **Circular pleated peplum skirt** ([paintPeplumSkirtFlat])
///
/// Exhaustive switches guarantee ZERO silent `default:` fallbacks and 100%
/// single-source parity between picker cards and the `LIVE BLOUSE` composite.

// ---------------------------------------------------------------------------
// 1. PEPLUM SKIRT (shared by Body card & Live Blouse)
// ---------------------------------------------------------------------------

void paintPeplumSkirtFlat(
  Canvas canvas,
  FlatBodiceBox b,
  double skirtBotY, {
  Color? fillColor,
}) {
  final cx = b.cx;
  final topY = b.hemY;
  final wTop = b.waistW;
  final wBot = b.waistW * 1.48;
  final skirt = Path()
    ..moveTo(cx - wTop, topY)
    ..lineTo(cx + wTop, topY)
    ..quadraticBezierTo(cx + wBot * 0.92, (topY + skirtBotY) * 0.55, cx + wBot, skirtBotY - 3)
    ..quadraticBezierTo(cx + wBot * 0.52, skirtBotY + 3, cx + wBot * 0.25, skirtBotY - 1)
    ..quadraticBezierTo(cx, skirtBotY + 4, cx - wBot * 0.25, skirtBotY - 1)
    ..quadraticBezierTo(cx - wBot * 0.52, skirtBotY + 3, cx - wBot, skirtBotY - 3)
    ..quadraticBezierTo(cx - wBot * 0.92, (topY + skirtBotY) * 0.55, cx - wTop, topY)
    ..close();
  canvas.drawPath(skirt, FlatKitPalette.fill(fillColor ?? FlatKitPalette.paper));
  final fold = FlatKitPalette.seamLine(width: 0.9);
  for (final f in const [-0.62, -0.32, 0.0, 0.32, 0.62]) {
    canvas.drawLine(
      Offset(cx + wTop * f, topY + 1),
      Offset(cx + wBot * f * 0.94, skirtBotY - 1),
      fold,
    );
  }
  canvas.drawPath(skirt, FlatKitPalette.outline(width: 1.55));
}

// ---------------------------------------------------------------------------
// 2. SYMMETRICAL PAIRED SLEEVE CARDS (ALL 42 STYLES, ZERO PEACH SKIN!)
// ---------------------------------------------------------------------------

void paintSleevePairFlat(Canvas canvas, Size size, BasicSleeveStyle style) {
  FlatKitPalette.paintCardBackground(canvas, size);
  final cx = size.width * 0.5;
  final cy = size.height * 0.50;
  final spread = size.width * 0.23;
  final scale = math.min(size.width / 116.0, size.height / 102.0);

  if (style == BasicSleeveStyle.oneShoulderDrape) {
    // Intentionally asymmetric single drape sleeve silhouette
    canvas.save();
    canvas.translate(cx - 8 * scale, cy);
    canvas.scale(scale);
    _drawOneSleeveUnit(canvas, style, fillColor: FlatKitPalette.featureBlue);
    canvas.restore();
    return;
  }

  for (final s in const [-1.0, 1.0]) {
    canvas.save();
    canvas.translate(cx + s * spread, cy);
    if (s < 0) {
      canvas.scale(-scale, scale);
    } else {
      canvas.scale(scale, scale);
    }
    canvas.rotate(0.20);
    _drawOneSleeveUnit(canvas, style, fillColor: FlatKitPalette.paper);
    canvas.restore();
  }
}

/// Draws a single canonical right-tilting sleeve centered around `(0, 0)`
/// (`y ∈ [-34, +34]`, shoulder cap near `(0, -30)`). Reused mirrored for
/// symmetrical TailorTrix card pairs!
void _drawOneSleeveUnit(
  Canvas canvas,
  BasicSleeveStyle style, {
  required Color fillColor,
}) {
  final fill = FlatKitPalette.fill(fillColor);
  final tintFill = FlatKitPalette.fill(FlatKitPalette.featureBlue);
  final roseFill = FlatKitPalette.fill(FlatKitPalette.featureRose);
  final ink = FlatKitPalette.outline(width: 1.35);
  final seam = FlatKitPalette.seamLine(width: 0.85);
  final accent = FlatKitPalette.outline(width: 1.15, color: FlatKitPalette.goldStroke);

  void drawShape(Path p, {Paint? f}) {
    canvas.drawPath(p, f ?? fill);
    canvas.drawPath(p, ink);
  }

  void drawVerticalPleats(double cx, double topY, double botY, double halfW, int count) {
    for (var i = 0; i < count; i++) {
      final t = count == 1 ? 0.0 : -1.0 + 2.0 * i / (count - 1);
      final x = cx + t * halfW;
      canvas.drawPath(
        Path()
          ..moveTo(cx + t * halfW * 0.45, topY + 2)
          ..quadraticBezierTo(x * 1.15, (topY + botY) * 0.5, cx + t * halfW * 0.55, botY - 2),
        seam,
      );
    }
  }

  void drawCuff(double cx, double cy, double w, double h, {bool tinted = true}) {
    final r = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy), width: w, height: h),
      const Radius.circular(1.8),
    );
    canvas.drawRRect(r, tinted ? tintFill : fill);
    canvas.drawRRect(r, ink);
  }

  Path tapered(double topY, double botY, double wTop, double wBot) => Path()
    ..moveTo(-wTop * 0.35, topY)
    ..quadraticBezierTo(wTop * 0.45, topY - 3, wTop, topY + 10)
    ..lineTo(wBot, botY)
    ..lineTo(-wBot * 0.65, botY)
    ..close();

  switch (style) {
    case BasicSleeveStyle.sleeveless:
      // Crisp dashed armhole curve indicator only (shows zero sleeve!)
      final arm = Path()
        ..moveTo(-4, -22)
        ..quadraticBezierTo(6, 0, -4, 22);
      canvas.drawPath(arm, ink);
      canvas.drawPath(
        Path()
          ..moveTo(2, -22)
          ..quadraticBezierTo(12, 0, 2, 22),
        FlatKitPalette.seamLine(width: 0.9, color: FlatKitPalette.netStroke),
      );
      canvas.drawCircle(const Offset(3, 0), 3.0, FlatKitPalette.fill(FlatKitPalette.featureRose));
      canvas.drawCircle(const Offset(3, 0), 3.0, seam);

    case BasicSleeveStyle.spaghettiStrap:
      canvas.drawPath(
        Path()
          ..moveTo(-2, -28)
          ..lineTo(4, -28)
          ..lineTo(6, 18)
          ..lineTo(0, 18)
          ..close(),
        tintFill,
      );
      canvas.drawPath(
        Path()
          ..moveTo(-2, -28)
          ..lineTo(4, -28)
          ..lineTo(6, 18)
          ..lineTo(0, 18)
          ..close(),
        ink,
      );
      canvas.drawLine(const Offset(-5, 18), const Offset(11, 18), seam);

    case BasicSleeveStyle.cap:
      drawShape(Path()
        ..moveTo(-5, -16)
        ..quadraticBezierTo(10, -14, 12, 4)
        ..lineTo(-3, 12)
        ..close());

    case BasicSleeveStyle.boxPleatCap:
      drawShape(Path()
        ..moveTo(-6, -18)
        ..quadraticBezierTo(11, -16, 14, 6)
        ..lineTo(-4, 14)
        ..close());
      canvas.drawPath(
        Path()
          ..moveTo(-1, -16)
          ..lineTo(2, 10)
          ..lineTo(7, 8)
          ..lineTo(4, -15)
          ..close(),
        tintFill,
      );
      canvas.drawLine(const Offset(1, -16), const Offset(4, 10), ink);

    case BasicSleeveStyle.short:
      drawShape(tapered(-18, 8, 10, 8.5));

    case BasicSleeveStyle.basic:
      drawShape(tapered(-20, 14, 10, 7.5));

    case BasicSleeveStyle.elbow:
      drawShape(tapered(-24, 22, 9.5, 6.5));
      canvas.drawLine(const Offset(-4, 19), const Offset(6, 19), seam);

    case BasicSleeveStyle.threeQuarter:
      drawShape(tapered(-28, 28, 8.5, 5.2));
      canvas.drawLine(const Offset(-3, 25), const Offset(5, 25), seam);

    case BasicSleeveStyle.full:
      drawShape(tapered(-32, 33, 8.0, 4.2));
      drawCuff(0.5, 31, 8.8, 5, tinted: false);

    case BasicSleeveStyle.puff:
      final puff = Path()
        ..moveTo(-4, -22)
        ..cubicTo(14, -26, 20, -2, 11, 10)
        ..lineTo(-4, 10)
        ..cubicTo(-10, -2, -10, -18, -4, -22)
        ..close();
      drawShape(puff);
      drawVerticalPleats(3, -21, 9, 9, 4);
      drawCuff(3.5, 13, 14, 5.5);

    case BasicSleeveStyle.elbowPuff:
      final puff = Path()
        ..moveTo(-5, -25)
        ..cubicTo(15, -28, 21, 2, 12, 18)
        ..lineTo(-5, 18)
        ..cubicTo(-11, 0, -11, -20, -5, -25)
        ..close();
      drawShape(puff);
      drawVerticalPleats(3.5, -24, 17, 9.5, 4);
      drawCuff(3.5, 21, 15, 6);

    case BasicSleeveStyle.megaPuff:
      final puff = Path()
        ..moveTo(-5, -26)
        ..cubicTo(18, -32, 26, -2, 14, 13)
        ..lineTo(-6, 13)
        ..cubicTo(-15, -4, -14, -22, -5, -26)
        ..close();
      drawShape(puff);
      drawVerticalPleats(4, -26, 12, 12, 5);
      drawCuff(4, 16, 15, 6);

    case BasicSleeveStyle.doublePuff:
      for (final cy in const [-14.0, 9.0]) {
        final b = Path()
          ..addOval(Rect.fromCenter(center: Offset(2, cy), width: 20, height: 19));
        drawShape(b);
        drawVerticalPleats(2, cy - 8, cy + 8, 7.5, 4);
      }
      drawCuff(2, -2.5, 12, 4.5);
      drawCuff(2, 20.5, 12, 5.5);

    case BasicSleeveStyle.victorian:
      final cap = Path()
        ..moveTo(-4, -29)
        ..cubicTo(16, -33, 21, -8, 10, 2)
        ..lineTo(-4, 2)
        ..cubicTo(-10, -10, -10, -25, -4, -29)
        ..close();
      drawShape(cap);
      drawVerticalPleats(3, -28, 1, 9, 4);
      drawShape(tapered(2, 31, 7.5, 4.5));
      for (var i = 0; i < 3; i++) {
        FlatKitPalette.drawButtonDot(canvas, Offset(2.5, 20 + i * 4.0), 1.3);
      }

    case BasicSleeveStyle.legOfMutton:
      final gigot = Path()
        ..moveTo(-5, -29)
        ..cubicTo(18, -34, 24, -6, 11, 5)
        ..lineTo(6, 32)
        ..lineTo(-3, 32)
        ..lineTo(-5, 5)
        ..cubicTo(-12, -10, -11, -24, -5, -29)
        ..close();
      drawShape(gigot);
      drawVerticalPleats(4, -29, 3, 10, 4);

    case BasicSleeveStyle.juliet:
      final b = Path()
        ..addOval(Rect.fromCenter(center: const Offset(2, -17), width: 19, height: 18));
      drawShape(b);
      drawVerticalPleats(2, -25, -9, 7, 3);
      drawShape(tapered(-8, 32, 7.0, 4.2));

    case BasicSleeveStyle.balloonBulb:
      drawShape(tapered(-29, 2, 8.5, 6.5));
      final bulb = Path()
        ..addOval(Rect.fromCenter(center: const Offset(1, 13), width: 22, height: 22));
      drawShape(bulb);
      drawVerticalPleats(1, 4, 22, 8, 5);
      drawCuff(1, 26, 11, 5);

    case BasicSleeveStyle.lantern:
      final top = Path()
        ..moveTo(-6, -29)
        ..lineTo(6, -29)
        ..lineTo(15, 2)
        ..lineTo(-10, 2)
        ..close();
      final bot = Path()
        ..moveTo(-10, 2)
        ..lineTo(15, 2)
        ..lineTo(7, 25)
        ..lineTo(-5, 25)
        ..close();
      drawShape(top);
      drawShape(bot);
      canvas.drawLine(const Offset(-10, 2), const Offset(15, 2), accent);

    case BasicSleeveStyle.bishop:
      final bishop = Path()
        ..moveTo(-5, -30)
        ..lineTo(6, -30)
        ..cubicTo(9, -6, 17, 12, 9, 25)
        ..lineTo(-6, 25)
        ..cubicTo(-13, 12, -8, -6, -5, -30)
        ..close();
      drawShape(bishop);
      drawVerticalPleats(1.5, 4, 24, 9.5, 4);
      drawCuff(1.5, 29, 12, 7.5);

    case BasicSleeveStyle.plieguesAccordion:
      // Iconic TailorTrix Pliegues sleeve from reference 0:11/1:02!
      drawShape(tapered(-32, -3, 8.0, 6.0));
      final accordion = Path()
        ..moveTo(-5, -4)
        ..cubicTo(-15, 5, -14, 19, -5, 23)
        ..lineTo(7, 23)
        ..cubicTo(17, 19, 18, 5, 7, -4)
        ..close();
      drawShape(accordion);
      drawVerticalPleats(1.2, -3, 22, 11.5, 6);
      drawCuff(1, 28, 9.5, 9, tinted: true);

    case BasicSleeveStyle.shirtCuffed:
      drawShape(tapered(-30, 23, 8.5, 5.5));
      drawCuff(1.5, 28, 12, 9);
      FlatKitPalette.drawButtonDot(canvas, const Offset(4.5, 28), 1.4);

    case BasicSleeveStyle.gauntletForearm:
      drawShape(tapered(-31, 6, 8.0, 5.8));
      drawCuff(0.5, 19.5, 9.5, 25);
      for (var i = 0; i < 4; i++) {
        FlatKitPalette.drawButtonDot(canvas, Offset(2.5, 10 + i * 6.0), 1.3);
      }

    case BasicSleeveStyle.bowTieCuff:
      drawShape(tapered(-25, 19, 9.0, 6.8));
      drawCuff(1.5, 21, 14, 5.5);
      canvas.drawOval(Rect.fromCenter(center: const Offset(11, 21), width: 6.5, height: 4.5), roseFill);
      canvas.drawOval(Rect.fromCenter(center: const Offset(11, 21), width: 6.5, height: 4.5), ink);
      canvas.drawLine(const Offset(10, 23), const Offset(13, 30), ink);
      canvas.drawLine(const Offset(10, 23), const Offset(8, 30), ink);

    case BasicSleeveStyle.smockedElastic:
      drawShape(tapered(-26, 13, 9.0, 8.5));
      drawCuff(2, 20, 15, 12);
      for (var i = -2; i <= 2; i++) {
        canvas.drawLine(Offset(2 + i * 2.5, 14), Offset(2 + i * 2.5, 26), seam);
      }

    case BasicSleeveStyle.bell || BasicSleeveStyle.elbowBell:
      final botY = style == BasicSleeveStyle.elbowBell ? 27.0 : 20.0;
      final bell = Path()
        ..moveTo(-5, -24)
        ..lineTo(6, -24)
        ..lineTo(8, 0)
        ..lineTo(17, botY)
        ..quadraticBezierTo(3, botY + 6, -11, botY)
        ..lineTo(-4, 0)
        ..close();
      drawShape(bell);
      drawVerticalPleats(2.5, 0, botY + 1, 9, 4);

    case BasicSleeveStyle.doubleTieredBell:
      drawShape(tapered(-26, 0, 8.5, 6.2));
      for (final (ty, w) in const [(0.0, 12.0), (11.0, 16.0)]) {
        final tier = Path()
          ..moveTo(-6, ty)
          ..lineTo(8, ty)
          ..lineTo(w, ty + 14)
          ..quadraticBezierTo(1, ty + 19, -w + 2, ty + 14)
          ..close();
        drawShape(tier);
      }

    case BasicSleeveStyle.umbrellaCircular:
      final umb = Path()
        ..moveTo(-5, -24)
        ..lineTo(6, -24)
        ..lineTo(20, 14)
        ..quadraticBezierTo(2, 24, -14, 14)
        ..close();
      drawShape(umb);
      drawVerticalPleats(2.5, -14, 17, 13, 6);

    case BasicSleeveStyle.angel:
      final ang = Path()
        ..moveTo(-5, -24)
        ..lineTo(7, -20)
        ..lineTo(19, 10)
        ..quadraticBezierTo(4, 16, -6, 6)
        ..close();
      drawShape(ang);
      drawVerticalPleats(4, -16, 10, 9, 4);

    case BasicSleeveStyle.flutterButterfly:
      final fl = Path()
        ..moveTo(-5, -18)
        ..quadraticBezierTo(14, -20, 19, 0)
        ..quadraticBezierTo(10, 6, 4, 2)
        ..quadraticBezierTo(-2, 7, -6, -1)
        ..close();
      drawShape(fl);
      drawVerticalPleats(5, -14, 2, 8, 4);

    case BasicSleeveStyle.singleRuffleFrill || BasicSleeveStyle.doubleMultiTierRuffle:
      drawShape(tapered(-24, 4, 9.0, 7.0));
      final tiers = style == BasicSleeveStyle.doubleMultiTierRuffle ? 2 : 1;
      for (var t = 0; t < tiers; t++) {
        final ty = 3.0 + t * 11.0;
        final rf = Path()
          ..moveTo(-6, ty)
          ..lineTo(9, ty)
          ..lineTo(15, ty + 11)
          ..quadraticBezierTo(8, ty + 16, 2, ty + 11)
          ..quadraticBezierTo(-4, ty + 16, -11, ty + 11)
          ..close();
        drawShape(rf, f: t.isOdd ? tintFill : fill);
      }

    case BasicSleeveStyle.petal:
      final back = Path()
        ..moveTo(-5, -20)
        ..quadraticBezierTo(16, -16, 11, 10)
        ..quadraticBezierTo(0, 8, -5, -2)
        ..close();
      final front = Path()
        ..moveTo(1, -20)
        ..quadraticBezierTo(16, -6, 3, 12)
        ..quadraticBezierTo(-8, 6, -5, -20)
        ..close();
      drawShape(back, f: tintFill);
      drawShape(front);

    case BasicSleeveStyle.tulip:
      final back = Path()
        ..moveTo(-5, -24)
        ..quadraticBezierTo(17, -14, 13, 18)
        ..quadraticBezierTo(0, 14, -5, 2)
        ..close();
      final front = Path()
        ..moveTo(1, -24)
        ..quadraticBezierTo(17, -4, 3, 22)
        ..quadraticBezierTo(-9, 12, -5, -24)
        ..close();
      drawShape(back, f: tintFill);
      drawShape(front);

    case BasicSleeveStyle.coldShoulder:
      // Strap cap above crisp hollow cutout oval!
      canvas.drawPath(
        Path()
          ..moveTo(-5, -24)
          ..lineTo(6, -24)
          ..lineTo(8, -16)
          ..lineTo(-5, -16)
          ..close(),
        tintFill,
      );
      canvas.drawPath(
        Path()
          ..moveTo(-5, -24)
          ..lineTo(6, -24)
          ..lineTo(8, -16)
          ..lineTo(-5, -16)
          ..close(),
        ink,
      );
      drawShape(tapered(-5, 24, 9.5, 6.2));
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(2, -10.5), width: 13, height: 8.5),
        FlatKitPalette.fill(FlatKitPalette.faintShadow),
      );
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(2, -10.5), width: 13, height: 8.5),
        seam,
      );

    case BasicSleeveStyle.keyholeSleeve:
      drawShape(tapered(-25, 24, 9.5, 6.5));
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(2, 6), width: 8, height: 12),
        FlatKitPalette.fill(FlatKitPalette.faintShadow),
      );
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(2, 6), width: 8, height: 12),
        ink,
      );

    case BasicSleeveStyle.slitOpenForearm:
      drawShape(tapered(-29, 29, 8.5, 5.2));
      final slit = Path()
        ..moveTo(1.5, -2)
        ..lineTo(5.2, 29)
        ..lineTo(-1.2, 29)
        ..close();
      canvas.drawPath(slit, FlatKitPalette.fill(FlatKitPalette.faintShadow));
      canvas.drawPath(slit, ink);

    case BasicSleeveStyle.maggamFramedElbow:
      drawShape(tapered(-25, 23, 9.5, 6.5));
      final frame = RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(1.5, 2), width: 11, height: 18),
        const Radius.circular(4),
      );
      canvas.drawRRect(frame, roseFill);
      canvas.drawRRect(frame, accent);
      drawCuff(1.5, 21, 14, 5.5);

    case BasicSleeveStyle.capeMiniCloak:
      final cape = Path()
        ..moveTo(-10, -24)
        ..quadraticBezierTo(10, -22, 18, 12)
        ..quadraticBezierTo(4, 18, -10, 12)
        ..close();
      drawShape(cape);
      drawVerticalPleats(2, -20, 13, 10, 4);

    case BasicSleeveStyle.dolmanBatwing:
      final bat = Path()
        ..moveTo(-11, -24)
        ..lineTo(15, 18)
        ..lineTo(4, 22)
        ..quadraticBezierTo(-4, 0, -11, 20)
        ..close();
      drawShape(bat);

    case BasicSleeveStyle.kimonoRaglan:
      drawShape(tapered(-28, 26, 10, 6.0), f: tintFill);
      canvas.drawLine(const Offset(-7, -26), const Offset(5, -6), ink);
      drawCuff(1.5, 24, 12, 5, tinted: false);

    case BasicSleeveStyle.oneShoulderDrape:
      final drape = Path()
        ..moveTo(-10, -28)
        ..lineTo(12, -22)
        ..lineTo(26, 30)
        ..lineTo(-2, 28)
        ..close();
      drawShape(drape, f: tintFill);
      drawVerticalPleats(8, -22, 28, 10, 5);
  }
}

// ---------------------------------------------------------------------------
// 3. ATTACHED BODICE SLEEVE (LIVE BLOUSE — matches all 42 cards identically!)
// ---------------------------------------------------------------------------

void paintAttachedSleeveFlat(
  Canvas canvas, {
  required double cx,
  required double topY,
  required double shY,
  required double armY,
  required double shW,
  required double chestW,
  required double unit,
  required double sign,
  required BasicSleeveStyle style,
  required Color fillColor,
}) {
  if (style == BasicSleeveStyle.sleeveless) return;
  if (style == BasicSleeveStyle.spaghettiStrap) {
    canvas.drawLine(
      Offset(cx + sign * shW * 0.72, topY - unit * 0.08),
      Offset(cx + sign * chestW * 0.84, topY + unit * 0.14),
      FlatKitPalette.outline(width: 2.0),
    );
    return;
  }

  final fill = FlatKitPalette.fill(fillColor);
  final tintFill = FlatKitPalette.fill(FlatKitPalette.featureBlue);
  final roseFill = FlatKitPalette.fill(FlatKitPalette.featureRose);
  final ink = FlatKitPalette.outline(width: 1.45);
  final seam = FlatKitPalette.seamLine(width: 0.9);
  final gold = FlatKitPalette.outline(width: 1.2, color: FlatKitPalette.goldStroke);

  final sx = cx + sign * shW;
  final sy = shY;
  final ax = cx + sign * chestW;
  final ay = armY;

  void draw(Path p, {Paint? f}) {
    canvas.drawPath(p, f ?? fill);
    canvas.drawPath(p, ink);
  }

  void drawArmPleats(Offset a, Offset b, Offset c, Offset d, int count) {
    for (var i = 0; i < count; i++) {
      final t = count == 1 ? 0.5 : i / (count - 1);
      final p0 = Offset.lerp(a, b, t)!;
      final p1 = Offset.lerp(c, d, t)!;
      canvas.drawLine(p0, p1, seam);
    }
  }

  // Canonical TailorTrix sleeve axis: ~33° outward slope with a TRUE
  // perpendicular straight hem (zero diamond spikes or wing ears).
  (Path, Offset, Offset) basicSpanData(double lenFrac) {
    const ux = 0.54;
    const uy = 0.84;
    final len = unit * (0.18 + lenFrac * 0.36);
    final wEnd = unit * (0.148 - lenFrac * 0.052);
    final pOuter = Offset(sx + sign * ux * len, sy + uy * len);
    final pInner = Offset(pOuter.dx - sign * uy * wEnd, pOuter.dy + ux * wEnd);
    final p = Path()
      ..moveTo(sx - sign * 0.5, sy)
      ..quadraticBezierTo(
        sx + sign * unit * 0.06,
        sy + unit * 0.015,
        pOuter.dx,
        pOuter.dy,
      )
      ..lineTo(pInner.dx, pInner.dy)
      ..lineTo(ax, ay)
      ..close();
    return (p, pOuter, pInner);
  }

  Path basicSpan(double lenFrac, double _) => basicSpanData(lenFrac).$1;

  switch (style) {
    case BasicSleeveStyle.cap || BasicSleeveStyle.boxPleatCap:
      final p = Path()
        ..moveTo(sx - sign * 2, sy)
        ..quadraticBezierTo(sx + sign * unit * 0.10, sy + unit * 0.06, sx + sign * unit * 0.09, sy + unit * 0.14)
        ..lineTo(ax, ay - unit * 0.05)
        ..close();
      draw(p);
      if (style == BasicSleeveStyle.boxPleatCap) {
        canvas.drawLine(
          Offset(sx + sign * unit * 0.02, sy + 2),
          Offset(sx + sign * unit * 0.07, sy + unit * 0.12),
          ink,
        );
      }

    case BasicSleeveStyle.short:
      draw(basicSpan(0.24, 0.06));
    case BasicSleeveStyle.basic:
      draw(basicSpan(0.40, 0.05));
    case BasicSleeveStyle.elbow:
      draw(basicSpan(0.58, 0.04));
    case BasicSleeveStyle.threeQuarter:
      draw(basicSpan(0.80, 0.03));
    case BasicSleeveStyle.full || BasicSleeveStyle.shirtCuffed || BasicSleeveStyle.gauntletForearm:
      final (sp, pOuter, pInner) = basicSpanData(1.0);
      draw(sp);
      final cuffTop = style == BasicSleeveStyle.gauntletForearm ? 0.66 : 0.86;
      final c0 = Offset.lerp(Offset(sx, sy), pOuter, cuffTop)!;
      final c1 = Offset.lerp(Offset(ax, ay), pInner, cuffTop)!;
      final cuffClean = Path()
        ..moveTo(c0.dx, c0.dy)
        ..lineTo(pOuter.dx, pOuter.dy)
        ..lineTo(pInner.dx, pInner.dy)
        ..lineTo(c1.dx, c1.dy)
        ..close();
      draw(cuffClean, f: style == BasicSleeveStyle.full ? fill : tintFill);
      if (style == BasicSleeveStyle.gauntletForearm) {
        for (var i = 0; i < 3; i++) {
          final m = Offset.lerp(c0, pOuter, 0.25 + i * 0.25)!;
          FlatKitPalette.drawButtonDot(canvas, Offset(m.dx - sign * 3, m.dy), 1.4);
        }
      }

    case BasicSleeveStyle.puff || BasicSleeveStyle.elbowPuff || BasicSleeveStyle.megaPuff:
      final bulge = style == BasicSleeveStyle.megaPuff ? 0.24 : (style == BasicSleeveStyle.elbowPuff ? 0.19 : 0.16);
      final drop = style == BasicSleeveStyle.elbowPuff ? 0.30 : 0.20;
      final p = Path()
        ..moveTo(sx, sy)
        ..cubicTo(
          sx + sign * unit * bulge,
          sy - unit * 0.04,
          sx + sign * unit * (bulge + 0.04),
          sy + unit * drop,
          sx + sign * unit * 0.11,
          sy + unit * (drop + 0.04),
        )
        ..lineTo(ax, ay)
        ..close();
      draw(p);
      drawArmPleats(
        Offset(sx + sign * unit * 0.04, sy + 2),
        Offset(sx + sign * unit * 0.12, sy + 8),
        Offset(ax + sign * unit * 0.04, ay - 2),
        Offset(sx + sign * unit * 0.11, sy + unit * (drop + 0.02)),
        4,
      );

    case BasicSleeveStyle.doublePuff:
      final b1 = Rect.fromCenter(center: Offset(sx + sign * unit * 0.09, sy + unit * 0.11), width: unit * 0.17, height: unit * 0.17);
      final b2 = Rect.fromCenter(center: Offset(sx + sign * unit * 0.15, sy + unit * 0.27), width: unit * 0.15, height: unit * 0.16);
      draw(Path()..addOval(b1));
      draw(Path()..addOval(b2));
      drawArmPleats(b1.topCenter + Offset(-unit * 0.04, 2), b1.topCenter + Offset(unit * 0.04, 2),
          b1.bottomCenter + Offset(-unit * 0.04, -2), b1.bottomCenter + Offset(unit * 0.04, -2), 3);
      drawArmPleats(b2.topCenter + Offset(-unit * 0.03, 2), b2.topCenter + Offset(unit * 0.03, 2),
          b2.bottomCenter + Offset(-unit * 0.03, -2), b2.bottomCenter + Offset(unit * 0.03, -2), 3);
      canvas.drawLine(
        Offset(sx + sign * unit * 0.06, sy + unit * 0.19),
        Offset(sx + sign * unit * 0.18, sy + unit * 0.19),
        ink,
      );

    case BasicSleeveStyle.victorian || BasicSleeveStyle.legOfMutton || BasicSleeveStyle.juliet:
      draw(basicSpan(0.95, 0.025));
      final puffSize = style == BasicSleeveStyle.legOfMutton ? 0.20 : (style == BasicSleeveStyle.victorian ? 0.18 : 0.14);
      final p = Path()
        ..moveTo(sx, sy)
        ..cubicTo(
          sx + sign * unit * (puffSize + 0.05),
          sy - unit * 0.05,
          sx + sign * unit * (puffSize + 0.06),
          sy + unit * 0.18,
          sx + sign * unit * 0.12,
          sy + unit * 0.22,
        )
        ..lineTo(ax, ay)
        ..close();
      draw(p);
      drawArmPleats(
        Offset(sx + sign * 4, sy + 2),
        Offset(sx + sign * unit * 0.12, sy + 6),
        Offset(ax + sign * 4, ay - 2),
        Offset(sx + sign * unit * 0.12, sy + unit * 0.20),
        3,
      );

    case BasicSleeveStyle.plieguesAccordion:
      // Iconic attached TailorTrix Pliegues sleeve from reference 0:11/1:02!
      final upper = Path()
        ..moveTo(sx, sy)
        ..lineTo(sx + sign * unit * 0.12, sy + unit * 0.20)
        ..lineTo(ax + sign * unit * 0.06, ay + unit * 0.06)
        ..lineTo(ax, ay)
        ..close();
      draw(upper);
      final balloon = Rect.fromCenter(
        center: Offset(sx + sign * unit * 0.17, sy + unit * 0.32),
        width: unit * 0.20,
        height: unit * 0.26,
      );
      draw(Path()..addOval(balloon));
      drawArmPleats(
        balloon.topCenter + Offset(-unit * 0.05, 4),
        balloon.topCenter + Offset(unit * 0.05, 4),
        balloon.bottomCenter + Offset(-unit * 0.05, -4),
        balloon.bottomCenter + Offset(unit * 0.05, -4),
        5,
      );
      final cuff = Path()
        ..moveTo(balloon.center.dx - sign * unit * 0.04, balloon.bottom - 2)
        ..lineTo(balloon.center.dx + sign * unit * 0.05, balloon.bottom - 2)
        ..lineTo(balloon.center.dx + sign * unit * 0.08, balloon.bottom + unit * 0.11)
        ..lineTo(balloon.center.dx + sign * unit * 0.01, balloon.bottom + unit * 0.12)
        ..close();
      draw(cuff);

    case BasicSleeveStyle.balloonBulb || BasicSleeveStyle.lantern:
      draw(basicSpan(0.45, 0.05));
      final b = Path()
        ..addOval(Rect.fromCenter(
          center: Offset(sx + sign * unit * 0.16, sy + unit * 0.30),
          width: unit * 0.19,
          height: unit * 0.22,
        ));
      draw(b);
      if (style == BasicSleeveStyle.lantern) {
        canvas.drawLine(
          Offset(sx + sign * unit * 0.07, sy + unit * 0.30),
          Offset(sx + sign * unit * 0.25, sy + unit * 0.30),
          gold,
        );
      }

    case BasicSleeveStyle.bell ||
        BasicSleeveStyle.elbowBell ||
        BasicSleeveStyle.doubleTieredBell ||
        BasicSleeveStyle.umbrellaCircular ||
        BasicSleeveStyle.angel ||
        BasicSleeveStyle.flutterButterfly:
      final flare = style == BasicSleeveStyle.flutterButterfly ? 0.18 : (style == BasicSleeveStyle.angel ? 0.26 : 0.42);
      final width = style == BasicSleeveStyle.umbrellaCircular ? 0.28 : 0.23;
      final p = Path()
        ..moveTo(sx, sy)
        ..lineTo(sx + sign * unit * width, sy + unit * flare)
        ..quadraticBezierTo(
          sx + sign * unit * 0.12,
          sy + unit * (flare + 0.06),
          ax + sign * unit * 0.02,
          sy + unit * (flare - 0.02),
        )
        ..lineTo(ax, ay)
        ..close();
      draw(p);
      if (style == BasicSleeveStyle.doubleTieredBell) {
        canvas.drawLine(
          Offset(ax + sign * unit * 0.02, sy + unit * (flare * 0.55)),
          Offset(sx + sign * unit * (width * 0.72), sy + unit * (flare * 0.55)),
          ink,
        );
      }

    case BasicSleeveStyle.singleRuffleFrill || BasicSleeveStyle.doubleMultiTierRuffle:
      draw(basicSpan(0.28, 0.06));
      final tiers = style == BasicSleeveStyle.doubleMultiTierRuffle ? 2 : 1;
      for (var t = 0; t < tiers; t++) {
        final ry = sy + unit * (0.20 + t * 0.09);
        final rx = sx + sign * unit * (0.14 + t * 0.04);
        final rf = Path()
          ..moveTo(rx - sign * unit * 0.07, ry)
          ..lineTo(rx + sign * unit * 0.09, ry)
          ..lineTo(rx + sign * unit * 0.12, ry + unit * 0.09)
          ..quadraticBezierTo(rx + sign * unit * 0.02, ry + unit * 0.13, rx - sign * unit * 0.09, ry + unit * 0.09)
          ..close();
        draw(rf, f: t.isOdd ? tintFill : fill);
      }

    case BasicSleeveStyle.petal || BasicSleeveStyle.tulip:
      final len = style == BasicSleeveStyle.tulip ? 0.36 : 0.24;
      final back = Path()
        ..moveTo(sx, sy)
        ..quadraticBezierTo(sx + sign * unit * 0.22, sy + unit * 0.08, sx + sign * unit * 0.14, sy + unit * len)
        ..lineTo(ax, ay)
        ..close();
      final front = Path()
        ..moveTo(sx - sign * 2, sy + 2)
        ..quadraticBezierTo(sx + sign * unit * 0.18, sy + unit * 0.18, ax + sign * unit * 0.03, sy + unit * (len + 0.04))
        ..lineTo(ax, ay)
        ..close();
      draw(back, f: tintFill);
      draw(front);

    case BasicSleeveStyle.coldShoulder:
      final sp = basicSpan(0.54, 0.04);
      draw(sp);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(sx + sign * unit * 0.06, sy + unit * 0.07), width: unit * 0.09, height: unit * 0.06),
        FlatKitPalette.fill(FlatKitPalette.paper),
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(sx + sign * unit * 0.06, sy + unit * 0.07), width: unit * 0.09, height: unit * 0.06),
        ink,
      );

    case BasicSleeveStyle.keyholeSleeve:
      draw(basicSpan(0.58, 0.04));
      canvas.drawOval(
        Rect.fromCenter(center: Offset(sx + sign * unit * 0.11, sy + unit * 0.22), width: unit * 0.05, height: unit * 0.08),
        FlatKitPalette.fill(FlatKitPalette.paper),
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(sx + sign * unit * 0.11, sy + unit * 0.22), width: unit * 0.05, height: unit * 0.08),
        ink,
      );

    case BasicSleeveStyle.slitOpenForearm:
      draw(basicSpan(0.84, 0.03));
      canvas.drawLine(
        Offset(sx + sign * unit * 0.13, sy + unit * 0.20),
        Offset(sx + sign * unit * 0.20, sy + unit * 0.44),
        FlatKitPalette.outline(width: 2.2, color: FlatKitPalette.paper),
      );
      canvas.drawLine(
        Offset(sx + sign * unit * 0.13, sy + unit * 0.20),
        Offset(sx + sign * unit * 0.20, sy + unit * 0.44),
        seam,
      );

    case BasicSleeveStyle.maggamFramedElbow:
      draw(basicSpan(0.58, 0.04));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(sx + sign * unit * 0.11, sy + unit * 0.20), width: unit * 0.08, height: unit * 0.12),
          const Radius.circular(3),
        ),
        roseFill,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(sx + sign * unit * 0.11, sy + unit * 0.20), width: unit * 0.08, height: unit * 0.12),
          const Radius.circular(3),
        ),
        gold,
      );

    case BasicSleeveStyle.bowTieCuff || BasicSleeveStyle.smockedElastic || BasicSleeveStyle.bishop:
      final lenFrac = style == BasicSleeveStyle.bishop ? 0.90 : 0.62;
      final (sp, pOuter, pInner) = basicSpanData(lenFrac);
      draw(sp);
      final cuffTop = style == BasicSleeveStyle.smockedElastic ? 0.78 : 0.86;
      final c0 = Offset.lerp(Offset(sx, sy), pOuter, cuffTop)!;
      final c1 = Offset.lerp(Offset(ax, ay), pInner, cuffTop)!;
      final cuff = Path()
        ..moveTo(c0.dx, c0.dy)
        ..lineTo(pOuter.dx, pOuter.dy)
        ..lineTo(pInner.dx, pInner.dy)
        ..lineTo(c1.dx, c1.dy)
        ..close();
      draw(cuff, f: tintFill);
      if (style == BasicSleeveStyle.bishop || style == BasicSleeveStyle.smockedElastic) {
        drawArmPleats(
          Offset.lerp(Offset(sx, sy), pOuter, 0.50)!,
          Offset.lerp(Offset(ax, ay), pInner, 0.50)!,
          c0,
          c1,
          4,
        );
      }
      if (style == BasicSleeveStyle.bowTieCuff) {
        final bowPt = Offset.lerp(c0, pOuter, 0.5)!;
        canvas.drawOval(Rect.fromCenter(center: bowPt + Offset(sign * 3, 0), width: 7, height: 4.5), roseFill);
        canvas.drawOval(Rect.fromCenter(center: bowPt + Offset(sign * 3, 0), width: 7, height: 4.5), ink);
      }

    case BasicSleeveStyle.capeMiniCloak:
      final p = Path()
        ..moveTo(cx + sign * shW * 0.55, topY + 2)
        ..quadraticBezierTo(sx + sign * unit * 0.22, sy + unit * 0.05, sx + sign * unit * 0.25, sy + unit * 0.30)
        ..quadraticBezierTo(sx + sign * unit * 0.08, sy + unit * 0.36, ax, ay + unit * 0.04)
        ..close();
      draw(p);

    case BasicSleeveStyle.dolmanBatwing:
      final p = Path()
        ..moveTo(sx, sy)
        ..lineTo(sx + sign * unit * 0.24, sy + unit * 0.38)
        ..lineTo(sx + sign * unit * 0.14, sy + unit * 0.42)
        ..quadraticBezierTo(ax + sign * unit * 0.02, ay + unit * 0.05, ax, ay + unit * 0.18)
        ..close();
      draw(p);

    case BasicSleeveStyle.kimonoRaglan:
      draw(basicSpan(0.76, 0.035), f: tintFill);
      canvas.drawLine(Offset(cx + sign * shW * 0.58, topY + 1), Offset(ax, ay), ink);

    case BasicSleeveStyle.oneShoulderDrape:
      final p = Path()
        ..moveTo(sx - sign * 4, sy)
        ..lineTo(sx + sign * unit * 0.24, sy + unit * 0.48)
        ..lineTo(ax + sign * unit * 0.08, sy + unit * 0.48)
        ..lineTo(ax, ay)
        ..close();
      draw(p, f: tintFill);

    case BasicSleeveStyle.sleeveless || BasicSleeveStyle.spaghettiStrap:
      break;
  }
}

// ---------------------------------------------------------------------------
// 4. BACK DROPS (ALL 34 + NONE — hollow white cutouts, crisp navy outlines!)
// ---------------------------------------------------------------------------

void paintBackDropFlat(Canvas canvas, FlatBodiceBox b, BackDropStyle style) {
  if (style == BackDropStyle.none) return;
  final cx = b.cx;
  final topY = b.topY;
  final hemY = b.hemY;
  final h = b.height;
  final cy = topY + h * 0.54;
  final rx = b.waistW * 0.52;
  final ry = h * 0.26;

  final ink = FlatKitPalette.outline(width: 1.45);
  final seam = FlatKitPalette.seamLine(width: 0.95);
  final gold = FlatKitPalette.outline(width: 1.35, color: FlatKitPalette.goldStroke);
  final holeFill = FlatKitPalette.fill(FlatKitPalette.paper);
  final subtleFill = FlatKitPalette.fill(FlatKitPalette.faintShadow.withValues(alpha: 0.55));
  final roseFill = FlatKitPalette.fill(FlatKitPalette.featureRose);
  final blueFill = FlatKitPalette.fill(FlatKitPalette.featureBlue);

  void cutHollow(Path hole, {bool goldEdge = false}) {
    canvas.drawPath(hole, holeFill);
    canvas.drawPath(hole, subtleFill);
    canvas.drawPath(hole, goldEdge ? gold : ink);
  }

  Path teardrop(double x, double y, double rX, double rY) => Path()
    ..moveTo(x, y - rY)
    ..cubicTo(x + rX * 0.52, y - rY * 0.25, x + rX, y + rY * 0.28, x + rX, y + rY * 0.55)
    ..cubicTo(x + rX, y + rY, x - rX, y + rY, x - rX, y + rY * 0.55)
    ..cubicTo(x - rX, y + rY * 0.28, x - rX * 0.52, y - rY * 0.25, x, y - rY)
    ..close();

  Path oval(double x, double y, double rX, double rY) =>
      Path()..addOval(Rect.fromCenter(center: Offset(x, y), width: rX * 2, height: rY * 2));

  Path poly(List<Offset> pts) {
    final p = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      p.lineTo(pts[i].dx, pts[i].dy);
    }
    return p..close();
  }

  void drawTassel(Offset anchor, double sc) {
    canvas.drawLine(anchor, anchor + Offset(-7 * sc, 11 * sc), ink);
    canvas.drawLine(anchor, anchor + Offset(7 * sc, 11 * sc), ink);
    for (final dx in [-7.0, 7.0]) {
      final tip = anchor + Offset(dx * sc, 11 * sc);
      canvas.drawPath(
        poly([tip, tip + Offset(-3.5 * sc, 6 * sc), tip + Offset(3.5 * sc, 6 * sc)]),
        roseFill,
      );
      canvas.drawPath(
        poly([tip, tip + Offset(-3.5 * sc, 6 * sc), tip + Offset(3.5 * sc, 6 * sc)]),
        ink,
      );
    }
    FlatKitPalette.drawButtonDot(canvas, anchor, 1.9 * sc);
  }

  switch (style) {
    case BackDropStyle.none:
      break;
    case BackDropStyle.keyholeDrop:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      cutHollow(teardrop(cx, cy + 1 * unit, rx * 0.72, ry * 0.96));
      FlatKitPalette.drawButtonDot(canvas, Offset(cx, cy - ry * 1.00), 2.0 * unit);
    case BackDropStyle.doubleKeyhole:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      cutHollow(oval(cx, cy - ry * 0.56, rx * 0.54, ry * 0.42));
      cutHollow(oval(cx, cy + ry * 0.56, rx * 0.54, ry * 0.42));
      FlatKitPalette.drawButtonDot(canvas, Offset(cx, cy), 1.9 * unit);
    case BackDropStyle.tripleStackedDrop:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      final drops = <(double, double, double)>[
        (-0.82, 0.42, 0.25),
        (0.0, 0.48, 0.27),
        (0.82, 0.42, 0.25),
      ];
      for (final d in drops) {
        cutHollow(oval(cx, cy + d.$1 * ry, rx * d.$2, ry * d.$3));
      }
      FlatKitPalette.drawButtonDot(canvas, Offset(cx, cy - ry * 0.42), 1.55 * unit);
      FlatKitPalette.drawButtonDot(canvas, Offset(cx, cy + ry * 0.42), 1.55 * unit);
    case BackDropStyle.teardropBack:
      cutHollow(teardrop(cx, cy + h * 0.015, rx * 0.96, ry * 1.12));
    case BackDropStyle.diamondWindow:
      final d = poly([Offset(cx, cy - ry * 1.06), Offset(cx + rx * 1.02, cy), Offset(cx, cy + ry * 1.06), Offset(cx - rx * 1.02, cy)]);
      cutHollow(d);
      final innerD = poly([Offset(cx, cy - ry * 0.88), Offset(cx + rx * 0.84, cy), Offset(cx, cy + ry * 0.88), Offset(cx - rx * 0.84, cy)]);
      canvas.drawPath(innerD, seam);
    case BackDropStyle.heartCutout:
      final heart = Path()
        ..moveTo(cx, cy - ry * 0.34)
        ..cubicTo(cx + rx * 0.72, cy - ry * 1.22, cx + rx * 1.32, cy - ry * 0.16, cx, cy + ry * 1.04)
        ..cubicTo(cx - rx * 1.32, cy - ry * 0.16, cx - rx * 0.72, cy - ry * 1.22, cx, cy - ry * 0.34)
        ..close();
      cutHollow(heart);
    case BackDropStyle.squareJharokhaWindow:
      // True Rajasthani ogee Jharokha palace arch with crisp vertical lower walls
      final arch = Path()
        ..moveTo(cx - rx * 0.88, cy + ry * 0.88)
        ..lineTo(cx + rx * 0.88, cy + ry * 0.88)
        ..lineTo(cx + rx * 0.88, cy - ry * 0.16)
        ..cubicTo(cx + rx * 0.86, cy - ry * 0.68, cx + rx * 0.34, cy - ry * 0.72, cx, cy - ry * 1.04)
        ..cubicTo(cx - rx * 0.34, cy - ry * 0.72, cx - rx * 0.86, cy - ry * 0.68, cx - rx * 0.88, cy - ry * 0.16)
        ..close();
      cutHollow(arch, goldEdge: true);
      final innerArch = Path()
        ..moveTo(cx - rx * 0.72, cy + ry * 0.72)
        ..lineTo(cx + rx * 0.72, cy + ry * 0.72)
        ..lineTo(cx + rx * 0.72, cy - ry * 0.12)
        ..cubicTo(cx + rx * 0.70, cy - ry * 0.56, cx + rx * 0.28, cy - ry * 0.60, cx, cy - ry * 0.86)
        ..cubicTo(cx - rx * 0.28, cy - ry * 0.60, cx - rx * 0.70, cy - ry * 0.56, cx - rx * 0.72, cy - ry * 0.12)
        ..close();
      canvas.drawPath(innerArch, seam);
    case BackDropStyle.roundMoonWindow:
      final r = math.min(rx, ry) * 1.04;
      cutHollow(oval(cx, cy, r, r));
      canvas.drawCircle(Offset(cx, cy), r * 0.86, seam);
    case BackDropStyle.butterflyTwinWings:
      // Graceful outward-swept paired butterfly wing cutouts joined by a center knot
      final unit = (h / 96.0).clamp(0.75, 2.2);
      for (final s in const [-1.0, 1.0]) {
        final wing = Path()
          ..moveTo(cx + s * rx * 0.10, cy - ry * 0.08)
          ..cubicTo(cx + s * rx * 0.78, cy - ry * 1.02, cx + s * rx * 1.24, cy - ry * 0.42, cx + s * rx * 0.96, cy + ry * 0.10)
          ..cubicTo(cx + s * rx * 1.12, cy + ry * 0.56, cx + s * rx * 0.56, cy + ry * 0.96, cx + s * rx * 0.10, cy + ry * 0.24)
          ..close();
        cutHollow(wing);
      }
      FlatKitPalette.drawButtonDot(canvas, Offset(cx, cy + ry * 0.08), 1.85 * unit);
    case BackDropStyle.lotusBackCutout:
      // True 3-petal blooming lotus cutout: tall ogee center + twin flared side petals
      final center = Path()
        ..moveTo(cx, cy - ry * 1.04)
        ..cubicTo(cx + rx * 0.58, cy - ry * 0.24, cx + rx * 0.48, cy + ry * 0.56, cx, cy + ry * 0.90)
        ..cubicTo(cx - rx * 0.48, cy + ry * 0.56, cx - rx * 0.58, cy - ry * 0.24, cx, cy - ry * 1.04)
        ..close();
      cutHollow(center, goldEdge: true);
      for (final s in const [-1.0, 1.0]) {
        final side = Path()
          ..moveTo(cx + s * rx * 0.24, cy + ry * 0.80)
          ..cubicTo(cx + s * rx * 0.76, cy + ry * 0.62, cx + s * rx * 1.16, cy - ry * 0.08, cx + s * rx * 0.98, cy - ry * 0.56)
          ..cubicTo(cx + s * rx * 0.56, cy - ry * 0.34, cx + s * rx * 0.38, cy + ry * 0.24, cx + s * rx * 0.24, cy + ry * 0.80)
          ..close();
        cutHollow(side);
      }
    case BackDropStyle.peacockArch:
      // Regal scalloped peacock-feather fan arch with delicate gold edge & feather rays
      final fan = Path()
        ..moveTo(cx, cy + ry * 0.96)
        ..cubicTo(cx + rx * 0.88, cy + ry * 0.72, cx + rx * 1.12, cy - ry * 0.14, cx + rx * 0.86, cy - ry * 0.56)
        ..quadraticBezierTo(cx + rx * 0.44, cy - ry * 1.14, cx, cy - ry * 1.02)
        ..quadraticBezierTo(cx - rx * 0.44, cy - ry * 1.14, cx - rx * 0.86, cy - ry * 0.56)
        ..cubicTo(cx - rx * 1.12, cy - ry * 0.14, cx - rx * 0.88, cy + ry * 0.72, cx, cy + ry * 0.96)
        ..close();
      cutHollow(fan, goldEdge: true);
      final rayPaint = FlatKitPalette.seamLine(
        width: 0.75,
        color: FlatKitPalette.goldStroke.withValues(alpha: 0.58),
      );
      for (var i = -2; i <= 2; i++) {
        final ang = -math.pi / 2 + i * 0.34;
        canvas.drawLine(
          Offset(cx, cy + ry * 0.78),
          Offset(cx + math.cos(ang) * rx * 0.68, cy + ry * 0.78 + math.sin(ang) * ry * 1.48),
          rayPaint,
        );
      }
    case BackDropStyle.swanCurve:
      // Graceful S-curved teardrop swan opening with inner feather-wing echo arc
      final swan = Path()
        ..moveTo(cx - rx * 0.08, cy - ry * 1.04)
        ..cubicTo(cx + rx * 0.98, cy - ry * 0.64, cx + rx * 1.04, cy + ry * 0.58, cx, cy + ry * 1.02)
        ..cubicTo(cx - rx * 0.92, cy + ry * 0.62, cx - rx * 0.58, cy - ry * 0.34, cx - rx * 0.08, cy - ry * 1.04)
        ..close();
      cutHollow(swan);
      canvas.drawPath(
        Path()
          ..moveTo(cx + rx * 0.16, cy - ry * 0.62)
          ..quadraticBezierTo(cx + rx * 0.66, cy + ry * 0.06, cx + rx * 0.14, cy + ry * 0.72),
        seam,
      );
    case BackDropStyle.starSunburst:
      final r = math.min(rx, ry) * 1.08;
      cutHollow(FlatKitPalette.star(Offset(cx, cy), r, r * 0.48, 8), goldEdge: true);
      canvas.drawCircle(Offset(cx, cy), r * 0.32, seam);
    case BackDropStyle.infinityFigure8:
      // Smooth continuous horizontal infinity / figure-8 loop cutout
      final w8 = rx * 1.06;
      final h8 = ry * 0.64;
      final fig8 = Path()
        ..moveTo(cx, cy - h8 * 0.16)
        ..cubicTo(cx + w8 * 0.46, cy - h8 * 1.24, cx + w8 * 1.12, cy - h8 * 0.76, cx + w8 * 1.06, cy)
        ..cubicTo(cx + w8 * 1.12, cy + h8 * 0.76, cx + w8 * 0.46, cy + h8 * 1.24, cx, cy + h8 * 0.16)
        ..cubicTo(cx - w8 * 0.46, cy + h8 * 1.24, cx - w8 * 1.12, cy + h8 * 0.76, cx - w8 * 1.06, cy)
        ..cubicTo(cx - w8 * 1.12, cy - h8 * 0.76, cx - w8 * 0.46, cy - h8 * 1.24, cx, cy - h8 * 0.16)
        ..close();
      cutHollow(fig8);
      final unit = (h / 96.0).clamp(0.75, 2.2);
      FlatKitPalette.drawButtonDot(canvas, Offset(cx, cy), 1.6 * unit);
    case BackDropStyle.classicDoriLatkan || BackDropStyle.doubleDoriTie:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      final yBase = topY + h * 0.25;
      final rows = style == BackDropStyle.doubleDoriTie ? [yBase, yBase + h * 0.24] : [yBase];
      for (final dy in rows) {
        // Anchored tie eyelets + taut dori cord + hanging bell latkan tassels
        FlatKitPalette.drawButtonDot(canvas, Offset(cx - rx * 0.94, dy), 1.65 * unit);
        FlatKitPalette.drawButtonDot(canvas, Offset(cx + rx * 0.94, dy), 1.65 * unit);
        canvas.drawLine(
          Offset(cx - rx * 0.90, dy),
          Offset(cx + rx * 0.90, dy),
          FlatKitPalette.outline(width: 1.55 * unit, color: FlatKitPalette.goldStroke),
        );
        drawTassel(Offset(cx, dy), 0.78 * unit);
      }
    case BackDropStyle.crissCrossLattice:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      cutHollow(poly([Offset(cx - rx, topY + h * 0.16), Offset(cx + rx, topY + h * 0.16), Offset(cx + rx * 0.88, hemY - 6 * unit), Offset(cx - rx * 0.88, hemY - 6 * unit)]));
      final strapW = 3.2 * unit;
      for (var i = 0; i < 3; i++) {
        final y0 = topY + h * (0.20 + i * 0.20);
        final y1 = y0 + h * 0.20;
        final w0 = rx * (1.0 - i * 0.04);
        final w1 = rx * (1.0 - (i + 1) * 0.04);
        for (final dir in const [-1.0, 1.0]) {
          final a = Offset(cx + dir * w0, y0);
          final bPt = Offset(cx - dir * w1, y1);
          canvas.drawLine(a, bPt, FlatKitPalette.outline(width: strapW + 1.4));
          canvas.drawLine(a, bPt, FlatKitPalette.outline(width: strapW, color: FlatKitPalette.featureBlue));
        }
      }
    case BackDropStyle.strappyHorizontalBars:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      cutHollow(poly([Offset(cx - rx, topY + h * 0.16), Offset(cx + rx, topY + h * 0.16), Offset(cx + rx * 0.88, hemY - 6 * unit), Offset(cx - rx * 0.88, hemY - 6 * unit)]));
      final barH = 4.6 * unit;
      for (var i = 1; i <= 4; i++) {
        final t = i / 5.0;
        final y = topY + h * (0.16 + 0.72 * t);
        final hwBar = rx * (1.0 - 0.10 * t);
        final bar = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, y), width: hwBar * 2.04, height: barH),
          Radius.circular(1.5 * unit),
        );
        canvas.drawRRect(bar, blueFill);
        canvas.drawRRect(bar, ink);
      }
    case BackDropStyle.singleBowNape || BackDropStyle.oversizedStatementBow:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      final isBig = style == BackDropStyle.oversizedStatementBow;
      final by = isBig ? hemY - h * 0.16 : topY + h * 0.22;
      final bw = isBig ? rx * 1.48 : rx * 0.78;
      final bh = isBig ? h * 0.24 : h * 0.13;
      if (!isBig) {
        cutHollow(oval(cx, cy + h * 0.04, rx * 0.76, ry * 0.76));
      } else {
        cutHollow(oval(cx, cy - h * 0.08, rx * 0.80, ry * 0.66));
      }
      for (final s in const [-1.0, 1.0]) {
        final tail = Path()
          ..moveTo(cx + s * 2.0 * unit, by + 2.0 * unit)
          ..lineTo(cx + s * (isBig ? 14.0 : 7.5) * unit, by + (isBig ? 24.0 : 14.0) * unit)
          ..lineTo(cx + s * (isBig ? 9.5 : 4.5) * unit, by + (isBig ? 20.5 : 12.0) * unit)
          ..lineTo(cx + s * (isBig ? 5.5 : 2.5) * unit, by + (isBig ? 25.0 : 14.5) * unit)
          ..lineTo(cx, by + 3.0 * unit)
          ..close();
        canvas.drawPath(tail, roseFill);
        canvas.drawPath(tail, ink);
      }
      for (final s in const [-1.0, 1.0]) {
        final loop = Path()
          ..moveTo(cx, by - bh * 0.16)
          ..cubicTo(
            cx + s * bw * 0.62,
            by - bh * 0.72,
            cx + s * bw * 0.96,
            by - bh * 0.34,
            cx + s * bw * 0.90,
            by,
          )
          ..cubicTo(
            cx + s * bw * 0.96,
            by + bh * 0.34,
            cx + s * bw * 0.62,
            by + bh * 0.72,
            cx,
            by + bh * 0.16,
          )
          ..close();
        canvas.drawPath(loop, roseFill);
        canvas.drawPath(loop, ink);
        canvas.drawLine(
          Offset(cx + s * 3.0 * unit, by),
          Offset(cx + s * bw * 0.56, by),
          seam,
        );
      }
      final knot = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, by), width: (isBig ? 7.2 : 5.2) * unit, height: (isBig ? 8.2 : 5.8) * unit),
        Radius.circular(2.2 * unit),
      );
      canvas.drawRRect(knot, roseFill);
      canvas.drawRRect(knot, ink);
    case BackDropStyle.potliButtonLoop || BackDropStyle.hookEyeOpen:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      final plTop = topY + h * 0.08;
      final plW = 6.0 * unit;
      canvas.drawRect(
        Rect.fromLTRB(cx - plW * 0.5, plTop, cx + plW * 0.5, hemY),
        FlatKitPalette.fill(FlatKitPalette.paper),
      );
      canvas.drawLine(Offset(cx - plW * 0.5, plTop), Offset(cx - plW * 0.5, hemY), seam);
      canvas.drawLine(Offset(cx + plW * 0.5, plTop), Offset(cx + plW * 0.5, hemY), seam);
      canvas.drawLine(Offset(cx, plTop), Offset(cx, hemY), ink);
      final count = style == BackDropStyle.potliButtonLoop ? 7 : 5;
      for (var i = 0; i < count; i++) {
        final py = plTop + (hemY - plTop) * ((i + 0.6) / (count + 0.2));
        if (style == BackDropStyle.potliButtonLoop) {
          canvas.drawArc(
            Rect.fromCenter(center: Offset(cx + 2.2 * unit, py), width: 4.5 * unit, height: 3.4 * unit),
            -math.pi / 2,
            math.pi,
            false,
            seam,
          );
          canvas.drawCircle(Offset(cx, py), 2.15 * unit, blueFill);
          canvas.drawCircle(Offset(cx, py), 2.15 * unit, ink);
        } else {
          canvas.drawLine(Offset(cx - 4.0 * unit, py), Offset(cx + 4.0 * unit, py), ink);
        }
      }
    case BackDropStyle.corsetLaceUp || BackDropStyle.ribbonCorsetSpine:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      final isRibbon = style == BackDropStyle.ribbonCorsetSpine;
      final topCorsetY = topY + h * 0.16;
      final botCorsetY = hemY - 6 * unit;
      final wTop = rx * (isRibbon ? 0.68 : 0.56);
      final wBot = rx * (isRibbon ? 0.52 : 0.42);
      cutHollow(poly([
        Offset(cx - wTop, topCorsetY),
        Offset(cx + wTop, topCorsetY),
        Offset(cx + wBot, botCorsetY),
        Offset(cx - wBot, botCorsetY),
      ]));
      final laceW = (isRibbon ? 2.6 : 1.35) * unit;
      final laceColor = isRibbon ? const Color(0xFF9E4460) : FlatKitPalette.ink;
      final lacePaint = FlatKitPalette.outline(width: laceW, color: laceColor);
      const rows = 4;
      for (var i = 0; i < rows; i++) {
        final t0 = i / rows;
        final t1 = (i + 1) / rows;
        final y0 = topCorsetY + (botCorsetY - topCorsetY) * (t0 * 0.88 + 0.04);
        final y1 = topCorsetY + (botCorsetY - topCorsetY) * (t1 * 0.88 + 0.04);
        final x0 = wTop + (wBot - wTop) * t0;
        final x1 = wTop + (wBot - wTop) * t1;
        canvas.drawLine(Offset(cx - x0 * 0.92, y0), Offset(cx + x1 * 0.92, y1), lacePaint);
        canvas.drawLine(Offset(cx + x0 * 0.92, y0), Offset(cx - x1 * 0.92, y1), lacePaint);
        FlatKitPalette.drawButtonDot(canvas, Offset(cx - x0 * 0.94, y0), 1.4 * unit);
        FlatKitPalette.drawButtonDot(canvas, Offset(cx + x0 * 0.94, y0), 1.4 * unit);
      }
      // Bottom grommet pair + dangling tie / ribbon bow
      final lastY = topCorsetY + (botCorsetY - topCorsetY) * 0.92;
      FlatKitPalette.drawButtonDot(canvas, Offset(cx - wBot * 0.94, lastY), 1.4 * unit);
      FlatKitPalette.drawButtonDot(canvas, Offset(cx + wBot * 0.94, lastY), 1.4 * unit);
      if (isRibbon) {
        for (final s in const [-1.0, 1.0]) {
          canvas.drawOval(
            Rect.fromCenter(center: Offset(cx + s * 4.2 * unit, lastY), width: 7.2 * unit, height: 4.4 * unit),
            roseFill,
          );
          canvas.drawOval(
            Rect.fromCenter(center: Offset(cx + s * 4.2 * unit, lastY), width: 7.2 * unit, height: 4.4 * unit),
            FlatKitPalette.outline(width: 0.95 * unit, color: laceColor),
          );
        }
      }
    case BackDropStyle.invisibleSideZipClosed:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      final zipTopX = cx + b.chestW * 0.90;
      final zipBotX = cx + b.waistW * 0.92;
      final zipTopY = b.armY + h * 0.04;
      final zipBotY = hemY - h * 0.04;
      canvas.drawLine(Offset(zipTopX, zipTopY), Offset(zipBotX, zipBotY), gold);
      for (var i = 0; i < 6; i++) {
        final t = i / 5.0;
        final zx = zipTopX + (zipBotX - zipTopX) * t;
        final zy = zipTopY + (zipBotY - zipTopY) * t;
        canvas.drawLine(Offset(zx - 2.8 * unit, zy), Offset(zx + 2.8 * unit, zy), seam);
      }
      final pull = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(zipTopX, zipTopY + 3.2 * unit), width: 3.4 * unit, height: 6.4 * unit),
        Radius.circular(1.4 * unit),
      );
      canvas.drawRRect(pull, FlatKitPalette.fill(FlatKitPalette.featureGold));
      canvas.drawRRect(pull, gold);
    case BackDropStyle.sheerNetIllusion || BackDropStyle.vFrameMesh:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      final isV = style == BackDropStyle.vFrameMesh;
      final net = isV
          ? poly([
              Offset(cx - rx * 1.12, topY + h * 0.06),
              Offset(cx + rx * 1.12, topY + h * 0.06),
              Offset(cx, hemY - 10 * unit),
            ])
          : (Path()
            ..moveTo(cx - b.shW * 0.96, topY)
            ..lineTo(cx + b.shW * 0.96, topY)
            ..lineTo(cx + b.chestW * 0.96, cy - h * 0.04)
            ..quadraticBezierTo(cx + b.chestW * 0.36, cy - h * 0.14, cx, cy + h * 0.04)
            ..quadraticBezierTo(cx - b.chestW * 0.36, cy - h * 0.14, cx - b.chestW * 0.96, cy - h * 0.04)
            ..close());
      FlatKitPalette.paintMeshHatch(canvas, net, net.getBounds());
      canvas.drawPath(net, ink);
    case BackDropStyle.scallopedBorderOpen:
      // Clean U-shaped scalloped open back framed with antique-gold scalloped lobes
      final rimW = b.shW * 0.56;
      final rimTop = topY + h * 0.14;
      final rimBot = topY + h * 0.72;
      final rim = Path()
        ..moveTo(cx - rimW, rimTop)
        ..lineTo(cx - rimW, rimBot - rimW * 0.65);
      const lobes = 7;
      for (var i = 0; i < lobes; i++) {
        final a0 = math.pi - (math.pi * i / lobes);
        final a1 = math.pi - (math.pi * (i + 1) / lobes);
        final am = (a0 + a1) * 0.5;
        final baseY = rimBot - rimW * 0.65;
        rim.quadraticBezierTo(
          cx + rimW * 1.14 * math.cos(am),
          baseY + rimW * 0.90 * math.sin(am),
          cx + rimW * 0.90 * math.cos(a1),
          baseY + rimW * 0.65 * math.sin(a1),
        );
      }
      rim
        ..lineTo(cx + rimW, rimTop)
        ..close();
      cutHollow(rim, goldEdge: true);
    case BackDropStyle.splitEnvelopeOverlap:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      // Dramatic overlapping diagonal origami panels + sharp lower V split hem
      cutHollow(poly([
        Offset(cx, cy - h * 0.02),
        Offset(cx + rx * 0.92, hemY),
        Offset(cx - rx * 0.92, hemY),
      ]));
      final topL = Offset(cx - b.shW * 0.56, topY + 2 * unit);
      final topR = Offset(cx + b.shW * 0.56, topY + 2 * unit);
      canvas.drawLine(topL, Offset(cx + rx * 0.92, hemY), ink);
      canvas.drawLine(topR, Offset(cx - rx * 0.92, hemY), ink);
      canvas.drawLine(
        Offset(topL.dx + 2.5 * unit, topL.dy),
        Offset(cx + rx * 0.82, hemY),
        seam,
      );
      FlatKitPalette.drawButtonDot(canvas, Offset(cx, cy - h * 0.02), 1.8 * unit);
    case BackDropStyle.keyholePotliSpine:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      cutHollow(teardrop(cx, topY + h * 0.34, rx * 0.66, ry * 0.60));
      final plTop = topY + h * 0.51;
      final plW = 5.4 * unit;
      canvas.drawRect(
        Rect.fromLTRB(cx - plW * 0.5, plTop, cx + plW * 0.5, hemY),
        FlatKitPalette.fill(FlatKitPalette.paper),
      );
      canvas.drawLine(Offset(cx - plW * 0.5, plTop), Offset(cx - plW * 0.5, hemY), seam);
      canvas.drawLine(Offset(cx + plW * 0.5, plTop), Offset(cx + plW * 0.5, hemY), seam);
      canvas.drawLine(Offset(cx, plTop), Offset(cx, hemY), ink);
      for (var i = 0; i < 5; i++) {
        final py = plTop + (hemY - plTop) * ((i + 0.65) / 5.3);
        canvas.drawArc(
          Rect.fromCenter(center: Offset(cx + 2.0 * unit, py), width: 4.0 * unit, height: 3.0 * unit),
          -math.pi / 2,
          math.pi,
          false,
          seam,
        );
        canvas.drawCircle(Offset(cx, py), 1.95 * unit, blueFill);
        canvas.drawCircle(Offset(cx, py), 1.95 * unit, ink);
      }
    case BackDropStyle.archBridgeWindow:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      // Cohesive oval window split by a crisp horizontal buttoned bridge strap
      cutHollow(oval(cx, cy - ry * 0.48, rx * 0.86, ry * 0.42));
      cutHollow(oval(cx, cy + ry * 0.48, rx * 0.86, ry * 0.42));
      final strap = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy), width: rx * 1.92, height: 5.5 * unit),
        Radius.circular(2.0 * unit),
      );
      canvas.drawRRect(strap, blueFill);
      canvas.drawRRect(strap, ink);
      FlatKitPalette.drawButtonDot(canvas, Offset(cx, cy), 1.85 * unit);
    case BackDropStyle.twinPetalDrop:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      cutHollow(teardrop(cx - rx * 0.48, cy - ry * 0.04, rx * 0.36, ry * 0.82));
      cutHollow(teardrop(cx + rx * 0.48, cy - ry * 0.04, rx * 0.36, ry * 0.82));
      drawTassel(Offset(cx, cy + ry * 0.46), 0.72 * unit);
    case BackDropStyle.chevronStrappy:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      cutHollow(poly([Offset(cx - rx, topY + h * 0.16), Offset(cx + rx, topY + h * 0.16), Offset(cx + rx * 0.90, hemY - 6 * unit), Offset(cx - rx * 0.90, hemY - 6 * unit)]));
      final strapW = 3.8 * unit;
      for (var i = 0; i < 3; i++) {
        final y = topY + h * (0.28 + i * 0.20);
        final vPath = Path()
          ..moveTo(cx - rx * 0.98, y)
          ..lineTo(cx, y + h * 0.12)
          ..lineTo(cx + rx * 0.98, y);
        canvas.drawPath(vPath, FlatKitPalette.outline(width: strapW + 1.5));
        canvas.drawPath(vPath, FlatKitPalette.outline(width: strapW, color: FlatKitPalette.featureBlue));
        FlatKitPalette.drawButtonDot(canvas, Offset(cx, y + h * 0.12), 1.45 * unit);
      }
    case BackDropStyle.mandalaHalfCut:
      // Hem-seated 12-petal half-mandala arch with antique-gold scalloped rim & radial rays
      final mR = rx * 1.08;
      final base = hemY;
      final mandala = Path()..moveTo(cx - mR, base);
      const petals = 8;
      for (var i = 0; i < petals; i++) {
        final a0 = math.pi - (math.pi * i / petals);
        final a1 = math.pi - (math.pi * (i + 1) / petals);
        final am = (a0 + a1) * 0.5;
        mandala.quadraticBezierTo(
          cx + mR * 1.18 * math.cos(am),
          base - mR * 1.18 * math.sin(am),
          cx + mR * 0.90 * math.cos(a1),
          base - mR * 0.90 * math.sin(a1),
        );
      }
      mandala.close();
      cutHollow(mandala, goldEdge: true);
      final rayP = FlatKitPalette.seamLine(
        width: 0.72,
        color: FlatKitPalette.goldStroke.withValues(alpha: 0.58),
      );
      for (var i = 1; i < petals; i++) {
        final a = math.pi - (math.pi * i / petals);
        canvas.drawLine(
          Offset(cx, base),
          Offset(cx + mR * 0.86 * math.cos(a), base - mR * 0.86 * math.sin(a)),
          rayP,
        );
      }
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, base), radius: mR * 0.46),
        math.pi,
        math.pi,
        false,
        gold,
      );
  }
}

// ---------------------------------------------------------------------------
// 5. PATCHES, YOKES & BORDERS (ALL 26 + NONE — zero silent fallbacks!)
// ---------------------------------------------------------------------------

void paintPatchFlat(
  Canvas canvas,
  FlatBodiceBox b,
  BasicNeckStyle neckStyle,
  PatchStyle style, {
  CollarStyle collar = CollarStyle.none,
  bool isFront = true,
  double? neckHWOverride,
  double? neckBotYOverride,
  void Function(Path p, double cx, double topY, double hw, double botY, BasicNeckStyle style)? neckTracer,
}) {
  if (style == PatchStyle.none) return;
  final cx = b.cx;
  final topY = b.topY;
  final hemY = b.hemY;
  final h = b.height;
  final w = b.waistW;
  final neckHW = neckHWOverride ?? neckHalfWidthFor(neckStyle, b.shW, collar: collar);
  final neckBotY = neckBotYOverride ?? neckBottomYFor(neckStyle, topY, hemY, isFront: isFront, collar: collar);
  final trace = neckTracer ?? traceNeckFlat;
  final cy = math.min(
    hemY - h * 0.16,
    math.max(topY + h * 0.56, neckBotY + h * 0.16),
  );

  final ink = FlatKitPalette.outline(width: 1.35);
  final gold = FlatKitPalette.outline(width: 1.45, color: FlatKitPalette.goldStroke);
  final blueFill = FlatKitPalette.fill(FlatKitPalette.featureBlue);
  final roseFill = FlatKitPalette.fill(FlatKitPalette.featureRose);
  final goldFill = FlatKitPalette.fill(FlatKitPalette.featureGold.withValues(alpha: 0.72));

  void drawShape(Path p, Paint fill, {Paint? stroke}) {
    canvas.drawPath(p, fill);
    canvas.drawPath(p, stroke ?? ink);
  }

  switch (style) {
    case PatchStyle.none:
      break;

    case PatchStyle.model1VMedallion:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      final vTipOuter = math.min(hemY - 6 * unit, neckBotY + h * 0.28);
      final vTipInner = math.min(hemY - 14 * unit, neckBotY + h * 0.14);
      final v = Path()
        ..moveTo(cx - neckHW * 1.24, topY)
        ..lineTo(cx, vTipOuter)
        ..lineTo(cx + neckHW * 1.24, topY)
        ..lineTo(cx + neckHW * 0.94, topY)
        ..lineTo(cx, vTipInner)
        ..lineTo(cx - neckHW * 0.94, topY)
        ..close();
      drawShape(v, roseFill, stroke: gold);
      FlatKitPalette.drawButtonDot(canvas, Offset(cx, (vTipOuter + vTipInner) * 0.5), 2.5 * unit);

    case PatchStyle.model2CradleArch:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      final arch = Path()
        ..moveTo(cx - neckHW * 1.28, topY)
        ..cubicTo(cx - neckHW * 1.28, neckBotY + h * 0.24, cx + neckHW * 1.28, neckBotY + h * 0.24, cx + neckHW * 1.28, topY)
        ..lineTo(cx + neckHW * 0.98, topY)
        ..cubicTo(cx + neckHW * 0.98, neckBotY + h * 0.08, cx - neckHW * 0.98, neckBotY + h * 0.08, cx - neckHW * 0.98, topY)
        ..close();
      drawShape(arch, roseFill, stroke: gold);
      canvas.drawPath(
        Path()
          ..moveTo(cx - neckHW * 1.13, topY)
          ..cubicTo(cx - neckHW * 1.13, neckBotY + h * 0.16, cx + neckHW * 1.13, neckBotY + h * 0.16, cx + neckHW * 1.13, topY),
        FlatKitPalette.seamLine(width: 0.72 * unit, color: FlatKitPalette.goldStroke.withValues(alpha: 0.65)),
      );

    case PatchStyle.pipedNeckBand || PatchStyle.doublePipingTrim || PatchStyle.contrastUCollarPatch:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      final strokeW = (style == PatchStyle.contrastUCollarPatch
              ? 8.5
              : (style == PatchStyle.doublePipingTrim ? 2.2 : 3.6)) *
          unit;
      final band = Path()..moveTo(cx - neckHW, topY);
      trace(band, cx, topY, neckHW, neckBotY, neckStyle);
      canvas.drawPath(
        band,
        Paint()
          ..color = style == PatchStyle.contrastUCollarPatch
              ? FlatKitPalette.featureRose
              : FlatKitPalette.featureGold
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeW * 2.0
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      if (style == PatchStyle.contrastUCollarPatch) {
        final outer = Path()..moveTo(cx - neckHW * 1.0 - strokeW, topY);
        trace(outer, cx, topY, neckHW * 1.0 + strokeW, neckBotY + strokeW, neckStyle);
        canvas.drawPath(outer, gold);
      } else if (style == PatchStyle.doublePipingTrim) {
        final outer = Path()..moveTo(cx - neckHW * 1.14, topY);
        trace(outer, cx, topY, neckHW * 1.14, neckBotY + 5.0 * unit, neckStyle);
        canvas.drawPath(outer, gold);
      }
      canvas.drawPath(band, ink);

    case PatchStyle.scallopedBorderPatch:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      final bandTop = hemY - h * 0.13;
      final sc = Path()..moveTo(cx - w * 1.15, hemY + 2);
      const count = 6;
      for (var i = 0; i < count; i++) {
        final x0 = -1.10 + i * (2.20 / count);
        final x1 = x0 + (2.20 / count);
        final xm = (x0 + x1) * 0.5;
        if (i == 0) sc.lineTo(cx + w * x0, bandTop);
        sc.quadraticBezierTo(cx + w * xm, bandTop - h * 0.08, cx + w * x1, bandTop);
      }
      sc
        ..lineTo(cx + w * 1.15, hemY + 2)
        ..close();
      drawShape(sc, roseFill, stroke: gold);
      for (var i = 0; i < count; i++) {
        final xm = -1.10 + (i + 0.5) * (2.20 / count);
        FlatKitPalette.drawButtonDot(canvas, Offset(cx + w * xm, bandTop + 1.5 * unit), 1.2 * unit);
      }

    case PatchStyle.templeGopuramPatch:
      // Solid woven zari base strip + 5 symmetric 2-tier stepped temple spires
      final baseTop = hemY - h * 0.06;
      canvas.drawRect(Rect.fromLTRB(cx - w * 1.15, baseTop, cx + w * 1.15, hemY + 2), goldFill);
      canvas.drawLine(Offset(cx - w * 1.15, baseTop), Offset(cx + w * 1.15, baseTop), gold);
      for (var i = -2; i <= 2; i++) {
        final tx = cx + i * (w * 0.38);
        final hwS = w * 0.16;
        final spire = Path()
          ..moveTo(tx - hwS, baseTop)
          ..lineTo(tx - hwS, baseTop - h * 0.05)
          ..lineTo(tx - hwS * 0.62, baseTop - h * 0.05)
          ..lineTo(tx - hwS * 0.62, baseTop - h * 0.10)
          ..lineTo(tx, baseTop - h * 0.17)
          ..lineTo(tx + hwS * 0.62, baseTop - h * 0.10)
          ..lineTo(tx + hwS * 0.62, baseTop - h * 0.05)
          ..lineTo(tx + hwS, baseTop - h * 0.05)
          ..lineTo(tx + hwS, baseTop)
          ..close();
        drawShape(spire, goldFill, stroke: gold);
      }

    case PatchStyle.contrastUpperYoke:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      final yokeBot = topY + h * 0.31;
      canvas.drawRect(Rect.fromLTRB(cx - b.shW * 1.15, topY - 2, cx + b.shW * 1.15, yokeBot), blueFill);
      canvas.drawLine(Offset(cx - b.shW * 1.15, yokeBot), Offset(cx + b.shW * 1.15, yokeBot), gold);
      canvas.drawLine(
        Offset(cx - b.shW * 1.15, yokeBot - 3.0 * unit),
        Offset(cx + b.shW * 1.15, yokeBot - 3.0 * unit),
        FlatKitPalette.seamLine(width: 0.72 * unit, color: FlatKitPalette.goldStroke.withValues(alpha: 0.55)),
      );

    case PatchStyle.contrastMidriffBelt:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      final beltTop = hemY - h * 0.24;
      canvas.drawRect(Rect.fromLTRB(cx - w * 1.25, beltTop, cx + w * 1.25, hemY + 2), roseFill);
      canvas.drawLine(Offset(cx - w * 1.25, beltTop), Offset(cx + w * 1.25, beltTop), gold);
      canvas.drawLine(
        Offset(cx - w * 1.25, beltTop + 3.0 * unit),
        Offset(cx + w * 1.25, beltTop + 3.0 * unit),
        FlatKitPalette.seamLine(width: 0.72 * unit, color: FlatKitPalette.goldStroke.withValues(alpha: 0.55)),
      );

    case PatchStyle.sideWingPanelPatch:
      for (final s in const [-1.0, 1.0]) {
        final wing = Path()
          ..moveTo(cx + s * b.shW * 0.56, topY)
          ..quadraticBezierTo(cx + s * w * 0.42, topY + h * 0.52, cx + s * w * 0.48, hemY + 2)
          ..lineTo(cx + s * b.chestW * 1.18, hemY + 2)
          ..lineTo(cx + s * b.chestW * 1.18, topY)
          ..close();
        drawShape(wing, roseFill, stroke: gold);
      }

    case PatchStyle.chevronVStripPatch:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      for (var i = 0; i < 3; i++) {
        final y = cy - h * 0.08 + i * (h * 0.11);
        final vPath = Path()
          ..moveTo(cx - w * 0.84, y)
          ..lineTo(cx, y + h * 0.14)
          ..lineTo(cx + w * 0.84, y);
        canvas.drawPath(vPath, FlatKitPalette.outline(width: 4.4 * unit, color: FlatKitPalette.goldStroke));
        canvas.drawPath(vPath, FlatKitPalette.outline(width: 2.6 * unit, color: FlatKitPalette.featureRose));
      }

    case PatchStyle.diamondMosaicPatch:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      final r = math.max(5.5 * unit, w * 0.19);
      for (final dx in const [-0.46, 0.0, 0.46]) {
        for (final dy in const [-0.08, 0.14]) {
          final center = Offset(cx + dx * w, cy + dy * h);
          final p = FlatKitPalette.polygon(center, r, 4, rot: 0);
          drawShape(p, roseFill, stroke: gold);
          FlatKitPalette.drawButtonDot(canvas, center, 1.3 * unit);
        }
      }

    case PatchStyle.hexagonHoneycombPatch:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      final r = math.max(5.2 * unit, w * 0.19);
      final centers = [
        Offset(cx - r * 1.62, cy - r * 0.28),
        Offset(cx + r * 1.62, cy - r * 0.28),
        Offset(cx, cy - r * 0.28),
        Offset(cx - r * 0.82, cy + r * 1.02),
        Offset(cx + r * 0.82, cy + r * 1.02),
      ];
      for (final cOff in centers) {
        final hex = FlatKitPalette.polygon(cOff, r, 6, rot: 0);
        drawShape(hex, roseFill, stroke: gold);
        canvas.drawPath(
          FlatKitPalette.polygon(cOff, r * 0.56, 6, rot: 0),
          FlatKitPalette.seamLine(width: 0.65 * unit, color: FlatKitPalette.goldStroke.withValues(alpha: 0.55)),
        );
      }

    case PatchStyle.verticalSpinePanel:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      final rect = Rect.fromLTRB(cx - w * 0.22, neckBotY, cx + w * 0.22, hemY);
      canvas.drawRect(rect, blueFill);
      canvas.drawRect(rect, gold);
      final innerRect = rect.deflate(2.5 * unit);
      canvas.drawRect(
        innerRect,
        FlatKitPalette.seamLine(width: 0.72 * unit, color: FlatKitPalette.goldStroke.withValues(alpha: 0.58)),
      );
      final count = 3;
      for (var i = 0; i < count; i++) {
        final dy = innerRect.top + innerRect.height * ((i + 0.5) / count);
        drawShape(FlatKitPalette.polygon(Offset(cx, dy), 3.6 * unit, 4), goldFill, stroke: gold);
      }

    case PatchStyle.maggamAariFrame:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      final r = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy + h * 0.06), width: w * 1.24, height: h * 0.36),
        Radius.circular(8 * unit),
      );
      canvas.drawRRect(r, roseFill);
      canvas.drawRRect(r, gold);
      final innerR = r.deflate(3.8 * unit);
      canvas.drawRRect(
        innerR,
        FlatKitPalette.seamLine(width: 0.85 * unit, color: FlatKitPalette.goldStroke),
      );
      for (final pt in [
        Offset(innerR.left + 4 * unit, innerR.top + 4 * unit),
        Offset(innerR.right - 4 * unit, innerR.top + 4 * unit),
        Offset(innerR.left + 4 * unit, innerR.bottom - 4 * unit),
        Offset(innerR.right - 4 * unit, innerR.bottom - 4 * unit),
      ]) {
        FlatKitPalette.drawButtonDot(canvas, pt, 1.45 * unit);
      }
      drawShape(
        FlatKitPalette.polygon(r.center, 5.2 * unit, 4),
        goldFill,
        stroke: gold,
      );

    case PatchStyle.mirrorAblaClusterBorder:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      final baseTop = hemY - h * 0.14;
      canvas.drawRect(Rect.fromLTRB(cx - w * 1.15, baseTop, cx + w * 1.15, hemY + 2), roseFill);
      canvas.drawLine(Offset(cx - w * 1.15, baseTop), Offset(cx + w * 1.15, baseTop), gold);
      for (var i = -3; i <= 3; i++) {
        final c = Offset(cx + i * w * 0.28, (baseTop + hemY) * 0.5);
        final r = math.max(3.0 * unit, w * 0.10);
        canvas.drawCircle(c, r, FlatKitPalette.fill(const Color(0xFFDCEEF8)));
        canvas.drawCircle(c, r, gold);
        canvas.drawCircle(c, r * 0.45, FlatKitPalette.fill(FlatKitPalette.paper));
      }

    case PatchStyle.zariWovenKathBorder:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      final rect = Rect.fromLTRB(cx - w * 1.15, hemY - h * 0.16, cx + w * 1.15, hemY + 2);
      canvas.drawRect(rect, goldFill);
      canvas.drawLine(Offset(rect.left, rect.top), Offset(rect.right, rect.top), gold);
      canvas.drawLine(
        Offset(rect.left, rect.top + 3.0 * unit),
        Offset(rect.right, rect.top + 3.0 * unit),
        FlatKitPalette.seamLine(width: 0.78 * unit, color: FlatKitPalette.goldStroke),
      );
      canvas.drawLine(
        Offset(rect.left, rect.bottom - 4.0 * unit),
        Offset(rect.right, rect.bottom - 4.0 * unit),
        FlatKitPalette.seamLine(width: 0.78 * unit, color: FlatKitPalette.goldStroke),
      );
      for (var i = -3; i <= 3; i++) {
        drawShape(
          FlatKitPalette.polygon(Offset(cx + i * w * 0.28, rect.center.dy), 3.4 * unit, 4),
          roseFill,
          stroke: gold,
        );
      }

    case PatchStyle.cutworkLaceInsert:
      final laceRect = Rect.fromLTRB(cx - w * 1.15, cy - h * 0.08, cx + w * 1.15, cy + h * 0.08);
      final lace = Path()..addRect(laceRect);
      FlatKitPalette.paintMeshHatch(canvas, lace, laceRect);
      canvas.drawPath(lace, gold);
      final scallopW = w * 0.32;
      for (var i = -3; i <= 3; i++) {
        final mx = cx + i * scallopW;
        canvas.drawArc(
          Rect.fromCenter(center: Offset(mx, laceRect.top), width: scallopW, height: h * 0.06),
          math.pi,
          math.pi,
          false,
          gold,
        );
        canvas.drawArc(
          Rect.fromCenter(center: Offset(mx, laceRect.bottom), width: scallopW, height: h * 0.06),
          0,
          math.pi,
          false,
          gold,
        );
      }

    case PatchStyle.pleatedFanInsert:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      final fR = w * 0.72;
      final fan = Path()
        ..moveTo(cx, hemY - 2 * unit)
        ..arcTo(Rect.fromCircle(center: Offset(cx, hemY - 2 * unit), radius: fR), math.pi, math.pi, false)
        ..close();
      drawShape(fan, blueFill, stroke: gold);
      for (var i = 1; i < 6; i++) {
        final ang = math.pi + (math.pi * i / 6);
        canvas.drawLine(
          Offset(cx, hemY - 2 * unit),
          Offset(cx + math.cos(ang) * fR, hemY - 2 * unit + math.sin(ang) * fR),
          gold,
        );
      }
      FlatKitPalette.drawButtonDot(canvas, Offset(cx, hemY - 2.5 * unit), 2.2 * unit);

    case PatchStyle.ruffleEdgeTrim:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      final rTop = hemY - h * 0.10;
      final frill = Path()..moveTo(cx - w * 1.15, rTop);
      frill.lineTo(cx + w * 1.15, rTop);
      const waves = 6;
      for (var i = waves - 1; i >= 0; i--) {
        final x0 = -1.15 + (i + 1) * (2.30 / waves);
        final x1 = -1.15 + i * (2.30 / waves);
        final xm = (x0 + x1) * 0.5;
        frill.quadraticBezierTo(cx + w * xm, hemY + 5 * unit, cx + w * x1, hemY - 1 * unit);
      }
      frill.close();
      drawShape(frill, blueFill, stroke: ink);
      for (var i = 1; i < waves; i++) {
        final fx = cx + w * (-1.15 + i * (2.30 / waves));
        canvas.drawLine(Offset(fx, rTop), Offset(fx, hemY - 1.5 * unit), FlatKitPalette.seamLine(width: 0.72 * unit));
      }

    case PatchStyle.teardropCenterMedallion:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      final mY = cy + h * 0.06;
      final rX = w * 0.30;
      final rY = h * 0.18;
      Path drop(double scale) => Path()
        ..moveTo(cx, mY - rY * scale)
        ..cubicTo(cx + rX * 0.52 * scale, mY - rY * 0.25 * scale, cx + rX * scale, mY + rY * 0.28 * scale, cx + rX * scale, mY + rY * 0.56 * scale)
        ..cubicTo(cx + rX * scale, mY + rY * scale, cx - rX * scale, mY + rY * scale, cx - rX * scale, mY + rY * 0.56 * scale)
        ..cubicTo(cx - rX * scale, mY + rY * 0.28 * scale, cx - rX * 0.52 * scale, mY - rY * 0.25 * scale, cx, mY - rY * scale)
        ..close();
      drawShape(drop(1.0), blueFill, stroke: gold);
      drawShape(drop(0.60), goldFill, stroke: gold);
      FlatKitPalette.drawButtonDot(canvas, Offset(cx, mY + rY * 0.36), 1.8 * unit);

    case PatchStyle.lotusAppliqueBack:
      final mY = cy + h * 0.08;
      final rX = w * 0.34;
      final rY = h * 0.17;
      for (final s in const [-1.0, 1.0]) {
        final petal = Path()
          ..moveTo(cx + s * rX * 0.22, mY + rY * 0.80)
          ..cubicTo(cx + s * rX * 0.86, mY + rY * 0.56, cx + s * rX * 1.24, mY - rY * 0.12, cx + s * rX * 1.06, mY - rY * 0.56)
          ..cubicTo(cx + s * rX * 0.58, mY - rY * 0.36, cx + s * rX * 0.36, mY + rY * 0.22, cx + s * rX * 0.22, mY + rY * 0.80)
          ..close();
        drawShape(petal, roseFill, stroke: gold);
      }
      final center = Path()
        ..moveTo(cx, mY - rY * 1.08)
        ..cubicTo(cx + rX * 0.62, mY - rY * 0.24, cx + rX * 0.50, mY + rY * 0.56, cx, mY + rY * 0.90)
        ..cubicTo(cx - rX * 0.50, mY + rY * 0.56, cx - rX * 0.62, mY - rY * 0.24, cx, mY - rY * 1.08)
        ..close();
      drawShape(center, goldFill, stroke: gold);

    case PatchStyle.peacockCrestFrame:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      final mY = cy + h * 0.06;
      final crest = Path()..addOval(Rect.fromCenter(center: Offset(cx, mY), width: w * 0.72, height: h * 0.34));
      drawShape(crest, blueFill, stroke: gold);
      drawShape(FlatKitPalette.star(Offset(cx, mY), w * 0.26, w * 0.12, 8), goldFill, stroke: gold);
      FlatKitPalette.drawButtonDot(canvas, Offset(cx, mY), 2.2 * unit);

    case PatchStyle.tasselLatkanAnchorTab:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      final anchor = Offset(cx, cy - h * 0.04);
      final tab = FlatKitPalette.polygon(anchor, 4.8 * unit, 4);
      drawShape(tab, blueFill, stroke: gold);
      for (final dx in const [-1.0, 1.0]) {
        final tip = anchor + Offset(dx * 8.5 * unit, 13.5 * unit);
        canvas.drawLine(anchor, tip, ink);
        drawShape(
          Path()
            ..moveTo(tip.dx, tip.dy)
            ..lineTo(tip.dx - 4.4 * unit, tip.dy + 7.5 * unit)
            ..lineTo(tip.dx + 4.4 * unit, tip.dy + 7.5 * unit)
            ..close(),
          roseFill,
          stroke: gold,
        );
      }
      FlatKitPalette.drawButtonDot(canvas, anchor, 1.75 * unit);

    case PatchStyle.twinShoulderEpaulettes:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      for (final s in const [-1.0, 1.0]) {
        final y = b.shoulderSlopeY + 5.5 * unit;
        final outerX = cx + s * b.shW * 0.96;
        final innerX = cx + s * b.shW * 0.42;
        final tipX = cx + s * b.shW * 0.32;
        final ep = Path()
          ..moveTo(outerX, y - 3.6 * unit)
          ..lineTo(innerX, y - 3.6 * unit)
          ..lineTo(tipX, y)
          ..lineTo(innerX, y + 3.6 * unit)
          ..lineTo(outerX, y + 3.6 * unit)
          ..close();
        drawShape(ep, roseFill, stroke: gold);
        FlatKitPalette.drawButtonDot(canvas, Offset(innerX + s * 1.5 * unit, y), 1.5 * unit);
      }

    case PatchStyle.dualToneSignatureFrame:
      final unit = (h / 96.0).clamp(0.75, 2.2);
      final outerBand = Path()..moveTo(cx - neckHW * 1.18, topY);
      trace(outerBand, cx, topY, neckHW * 1.18, neckBotY + 8.5 * unit, neckStyle);
      canvas.drawPath(
        outerBand,
        Paint()
          ..color = FlatKitPalette.featureRose
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9.0 * unit
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.drawPath(outerBand, gold);
      final midBand = Path()..moveTo(cx - neckHW * 1.07, topY);
      trace(midBand, cx, topY, neckHW * 1.07, neckBotY + 4.0 * unit, neckStyle);
      canvas.drawPath(
        midBand,
        Paint()
          ..color = FlatKitPalette.featureBlue
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.2 * unit
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.drawPath(midBand, ink);
  }
}
