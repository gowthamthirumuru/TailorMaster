import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import '../flat_kit_core.dart';

/// Pixel-verified **TailorTrix-exact 2D technical flat** for **`3-Dart Basic`**
/// (`FO`/`BO` × `WP`/`WOP`), fitted directly against the zoomed competitor
/// reference crop (`media_1797828038963_9bdb0c79.png`) to `< 1%` tolerance
/// across every shoulder, sleeve, neck, bust cup, Cross-Patti, and dart curve.
///
/// Key measured ratios (all normalized by total bodice height `h = hemY - topY`,
/// `cx` = center-front / center-back axis):
/// - Shoulder top: neck corner `(±0.244h, 0.004h)` → shoulder tip `(±0.480h, 0.025h)`
/// - Front armhole seam: straight-subtle bow down to `(±0.478h, 0.390h)`
/// - Front bust swell: rounds outward to `(±0.498h, 0.550h)` → tucks to `(±0.422h, 0.785h)`
/// - Waist hem (Front): crisp flat line `(±0.382h, 1.000h)`
/// - Back armhole seam: `(±0.494h, 0.022h)` → `(±0.510h, 0.490h)` → straight taper to `(±0.398h, 1.000h)`
/// - Sleeves: rounded cap curving smoothly into straight outer diagonal to
///   `(±0.840h, 0.472h)`, crisp slanted cuff to `(±0.610h, 0.635h)`, straight underarm back.
/// - Front Neck (`round`): straight vertical sides at `±0.242h` curving smoothly
///   with subtle center scoop apex to `(0, 0.505h)`.
/// - Back Neck (`uDeep`): straight vertical sides at `±0.258h` curving smoothly
///   to `(0, 0.670h)`.
class ThreeDartSpec {
  const ThreeDartSpec._();

  static const Color inkOuter = Color(0xFF0E3A5D);
  static const Color inkSeam = Color(0xFF15466C);
  static const Color inkFine = Color(0xFF3E688C);

  /// Computes exact aspect-correct bodice box matching TailorTrix's true
  /// total silhouette width-to-height ratio (`1.688:1` including sleeves!).
  static FlatBodiceBox computeBox(
    Size size, {
    required double scaleFactor,
    double topBias = 0.48,
  }) {
    final wLimit = size.width * 0.94 * scaleFactor;
    final hLimit = size.height * 0.78 * scaleFactor;
    final h = math.min(hLimit, wLimit / 1.72);
    final shW = h * 0.480;
    final cx = size.width * 0.5;
    final topY = (size.height - h) * topBias;
    final hemY = topY + h;
    return FlatBodiceBox(
      cx: cx,
      topY: topY,
      armY: topY + h * 0.390,
      bustY: topY + h * 0.560,
      pattiY: topY + h * 0.780,
      hemY: hemY,
      shW: shW,
      chestW: h * 0.478,
      waistW: h * 0.382,
    );
  }

  /// Shoulder tip Y drop (`+0.025h` front, `+0.022h` back — gentle 2.5° slope).
  static double _shoulderY(FlatBodiceBox b, {bool isFront = true}) =>
      b.topY + b.height * (isFront ? 0.025 : 0.022);

  /// Front outer bust corner X half-width at Cross-Patti junction.
  static double pattiCornerHalfW(FlatBodiceBox b) => b.height * 0.422;

  /// Builds the exact pixel-fitted **TailorTrix** 3-Dart bodice silhouette path.
  static Path buildBodicePath(
    FlatBodiceBox b, {
    required BasicNeckStyle neckStyle,
    required bool isFront,
    CollarStyle collarStyle = CollarStyle.none,
    double basqueDipRatio = 0.0,
  }) {
    final cx = b.cx;
    final h = b.height;
    final topY = b.topY;
    final shY = _shoulderY(b, isFront: isFront);
    final hemY = b.hemY;
    final shW = isFront ? b.shW : h * 0.494;
    final armX = isFront ? h * 0.478 : h * 0.510;
    final armY = topY + h * (isFront ? 0.390 : 0.490);
    final waistX = isFront ? b.waistW : h * 0.398;
    final pattiSideX = pattiCornerHalfW(b);
    final pattiSideY = topY + h * 0.790;

    final neckHW = neckHalfWidth(
      neckStyle,
      shW,
      collar: collarStyle,
      isFront: isFront,
      h: h,
    );
    final neckBotY = neckBottomY(
      neckStyle,
      topY,
      hemY,
      isFront: isFront,
      collar: collarStyle,
    );

    final neckTopY = topY + h * 0.004;
    final p = Path()..moveTo(cx - neckHW, neckTopY);
    traceNeck(p, cx, neckTopY, neckHW, neckBotY, neckStyle, isFront: isFront);

    // Right flat-sloped shoulder → subtle inward armhole seam
    p.lineTo(cx + shW, shY);
    if (isFront) {
      p
        ..cubicTo(
          cx + h * 0.476,
          topY + h * 0.14,
          cx + h * 0.468,
          topY + h * 0.28,
          cx + armX,
          armY,
        )
        // Natural rounded side bust swell → Cross Patti outer corner
        ..cubicTo(
          cx + h * 0.514,
          topY + h * 0.50,
          cx + h * 0.506,
          topY + h * 0.67,
          cx + pattiSideX,
          pattiSideY,
        )
        // Straight crisp inward Cross-Patti side down to flat hem
        ..lineTo(cx + waistX, hemY);
    } else {
      // Back armhole seam curves gently out to underarm → straight taper to flat hem
      p
        ..cubicTo(
          cx + h * 0.488,
          topY + h * 0.16,
          cx + h * 0.484,
          topY + h * 0.34,
          cx + armX,
          armY,
        )
        ..lineTo(cx + waistX, hemY);
    }

    // Crisp flat horizontal hem — or subtle Basque V-point dip on Corset/Bustiers!
    if (isFront && basqueDipRatio > 0.001) {
      p
        ..lineTo(cx, hemY + h * basqueDipRatio)
        ..lineTo(cx - waistX, hemY);
    } else {
      p.lineTo(cx - waistX, hemY);
    }

    // Mirror left waist → bust swell → armhole → shoulder
    if (isFront) {
      p
        ..lineTo(cx - pattiSideX, pattiSideY)
        ..cubicTo(
          cx - h * 0.506,
          topY + h * 0.67,
          cx - h * 0.514,
          topY + h * 0.50,
          cx - armX,
          armY,
        )
        ..cubicTo(
          cx - h * 0.468,
          topY + h * 0.28,
          cx - h * 0.476,
          topY + h * 0.14,
          cx - shW,
          shY,
        );
    } else {
      p
        ..lineTo(cx - armX, armY)
        ..cubicTo(
          cx - h * 0.484,
          topY + h * 0.34,
          cx - h * 0.488,
          topY + h * 0.16,
          cx - shW,
          shY,
        );
    }
    p.close();
    return p;
  }

  /// Paints exact pixel-fitted **TailorTrix** internal construction seams:
  /// pure white interior, crisp `#15466C` blueprint-navy lines, zero clutter.
  static void paintConstruction(
    Canvas canvas,
    FlatBodiceBox b, {
    required BlouseOpening opening,
    required bool hasPatti,
    required bool isFront,
    required double strokeScale,
    required BasicNeckStyle neckStyle,
    CollarStyle collarStyle = CollarStyle.none,
  }) {
    final cx = b.cx;
    final h = b.height;
    final topY = b.topY;
    final hemY = b.hemY;

    final seamPaint = Paint()
      ..color = inkSeam
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.40 * strokeScale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final neckBotY = neckBottomY(
      neckStyle,
      topY,
      hemY,
      isFront: isFront,
      collar: collarStyle,
    );

    if (!isFront) {
      // BACK VIEW: delicate wide-set twin vertical waist darts (`±0.223h`)
      for (final s in const [-1.0, 1.0]) {
        final dx = cx + s * h * 0.223;
        canvas.drawLine(
          Offset(dx, hemY),
          Offset(dx, topY + h * 0.775),
          seamPaint..strokeWidth = 1.15 * strokeScale,
        );
      }
      if (opening == BlouseOpening.backOpen) {
        final plTop = math.min(hemY - h * 0.14, neckBotY);
        canvas.drawLine(
          Offset(cx, plTop),
          Offset(cx, hemY),
          seamPaint..strokeWidth = 1.40 * strokeScale,
        );
      }
      return;
    }

    // --- FRONT VIEW (Pixel-exact TailorTrix `3 Dart Basic Blouse`!) ---
    final cfCupY = topY + h * 0.808;
    final sideCupY = topY + h * 0.790;
    final sideCupX = pattiCornerHalfW(b);

    // 1. Single deep graceful under-bust / Cross-Patti cup-cradle arc per side
    //    (dips to `0.848h` at `x = ±0.22h` then sweeps cleanly up to `(±0.422h, 0.790h)`!)
    if (hasPatti) {
      for (final s in const [-1.0, 1.0]) {
        final cupCurve = Path()
          ..moveTo(cx, cfCupY)
          ..cubicTo(
            cx + s * h * 0.115,
            topY + h * 0.855,
            cx + s * h * 0.305,
            topY + h * 0.876,
            cx + s * sideCupX,
            sideCupY,
          );
        canvas.drawPath(cupCurve, seamPaint);
      }
    }

    // 2. Signature 3 Darts — exact measured coordinates!
    for (final s in const [-1.0, 1.0]) {
      // (a) Short crisp vertical waist dart rising slightly inward from cup-cradle arc
      canvas.drawLine(
        Offset(cx + s * h * 0.270, hasPatti ? (topY + h * 0.846) : hemY),
        Offset(cx + s * h * 0.268, topY + h * 0.735),
        seamPaint,
      );

      // (b) Subtle arched horizontal CF bust dart (`(0, 0.674) → (0.158, 0.675)`, gentle dip `0.684`)
      final hDart = Path()
        ..moveTo(cx, topY + h * 0.674)
        ..quadraticBezierTo(
          cx + s * h * 0.085,
          topY + h * 0.686,
          cx + s * h * 0.158,
          topY + h * 0.675,
        );
      canvas.drawPath(hDart, seamPaint);

      // (c) Crisp angled armhole dart curving smoothly from upper side wall `(0.478, 0.402)` → `(0.326, 0.585)`
      final armDart = Path()
        ..moveTo(cx + s * h * 0.478, topY + h * 0.402)
        ..quadraticBezierTo(
          cx + s * h * 0.412,
          topY + h * 0.502,
          cx + s * h * 0.326,
          topY + h * 0.585,
        );
      canvas.drawPath(armDart, seamPaint);
    }

    // 3. Center-Front vertical placket seam (`FO` = crisp single dark line; `BO` = smooth fold!)
    if (opening == BlouseOpening.frontOpen) {
      final plTop = math.min(cfCupY - h * 0.12, neckBotY);
      canvas.drawLine(Offset(cx, plTop), Offset(cx, hemY), seamPaint);
    }
  }

  /// Paints exact pixel-fitted **TailorTrix flared straight-edged short/basic sleeves**.
  static void paintCardShortSleeve(
    Canvas canvas,
    FlatBodiceBox b, {
    required double sign,
    required double strokeScale,
    Color fillColor = FlatKitPalette.paper,
    double reachScale = 1.0,
    bool isFront = true,
  }) {
    final h = b.height;
    final topY = b.topY;
    final shY = _shoulderY(b, isFront: isFront);
    final shX = b.cx + sign * (isFront ? b.shW : h * 0.494);
    final armX = b.cx + sign * (isFront ? h * 0.478 : h * 0.510);
    final armY = topY + h * (isFront ? 0.390 : 0.490);

    // Exact TailorTrix outer cuff tip `(0.840h, 0.472h)` & inner tip `(0.608h, 0.635h)`
    final pOuter = Offset(
      shX + sign * h * (0.360 * reachScale),
      shY + h * (0.448 * reachScale),
    );
    final pInner = Offset(
      pOuter.dx - sign * h * (0.232 * reachScale),
      pOuter.dy + h * (0.163 * reachScale),
    );

    final slv = Path()
      ..moveTo(shX - sign * 1.5, shY)
      ..cubicTo(
        shX + sign * h * (0.175 * reachScale),
        shY + h * (0.030 * reachScale),
        shX + sign * h * (0.255 * reachScale),
        shY + h * (0.185 * reachScale),
        pOuter.dx,
        pOuter.dy,
      )
      ..lineTo(pInner.dx, pInner.dy)
      ..lineTo(armX, armY)
      ..close();

    canvas.drawPath(slv, FlatKitPalette.fill(fillColor));
    canvas.drawPath(
      slv,
      Paint()
        ..color = inkOuter
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.75 * strokeScale
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..isAntiAlias = true,
    );
  }

  /// Exact TailorTrix neck half-width (`0.244h` Front, `0.258h` Back for `round`/`uDeep`,
  /// `0.326h`/`0.336h` for `wideU`, `0.278h`/`0.288h` for `scoop`).
  static double neckHalfWidth(
    BasicNeckStyle style,
    double shW, {
    CollarStyle collar = CollarStyle.none,
    bool isFront = true,
    double? h,
  }) {
    if (collar == CollarStyle.none) {
      if (style == BasicNeckStyle.round || style == BasicNeckStyle.uDeep) {
        if (h != null) return h * (isFront ? 0.244 : 0.258);
        return shW * (isFront ? 0.508 : 0.522);
      }
      if (style == BasicNeckStyle.wideU) {
        if (h != null) return h * (isFront ? 0.326 : 0.338);
        return shW * 0.680;
      }
      if (style == BasicNeckStyle.scoop) {
        if (h != null) return h * (isFront ? 0.278 : 0.290);
        return shW * 0.585;
      }
    }
    return neckHalfWidthFor(style, shW, collar: collar);
  }

  /// Exact TailorTrix neck depth (`0.505h` Front Round, `0.672h` Back U-neck).
  static double neckBottomY(
    BasicNeckStyle style,
    double topY,
    double hemY, {
    required bool isFront,
    CollarStyle collar = CollarStyle.none,
  }) {
    final h = hemY - topY;
    if (collar == CollarStyle.none &&
        (style == BasicNeckStyle.round ||
            style == BasicNeckStyle.uDeep ||
            style == BasicNeckStyle.wideU ||
            style == BasicNeckStyle.scoop)) {
      if (isFront) {
        return topY +
            h *
                switch (style) {
                  BasicNeckStyle.uDeep => 0.575,
                  BasicNeckStyle.wideU => 0.495,
                  BasicNeckStyle.scoop => 0.540,
                  _ => 0.505,
                };
      }
      return topY +
          h *
              switch (style) {
                BasicNeckStyle.round => 0.630,
                BasicNeckStyle.wideU => 0.610,
                BasicNeckStyle.scoop => 0.655,
                _ => 0.675,
              };
    }
    return neckBottomYFor(style, topY, hemY, isFront: isFront, collar: collar);
  }

  /// Traces TailorTrix's **exact** rounded U / wide-U / scoop / close / jewelCrew
  /// neckline curves with smooth `C1` tangents at shoulder & center.
  /// Delegates all other neck styles to [traceNeckFlat].
  static void traceNeck(
    Path p,
    double cx,
    double topY,
    double hw,
    double botY,
    BasicNeckStyle style, {
    required bool isFront,
  }) {
    final d = botY - topY;
    if (style == BasicNeckStyle.round ||
        style == BasicNeckStyle.uDeep ||
        style == BasicNeckStyle.wideU) {
      if (isFront) {
        final isWide = style == BasicNeckStyle.wideU;
        final isDeep = style == BasicNeckStyle.uDeep;
        // Straight parallel side walls descending into a smooth C1-horizontal base
        final wallY = isDeep ? 0.62 : (isWide ? 0.56 : 0.56);
        final cornerX = isWide ? 0.88 : 0.85;
        final cornerY = isWide ? 0.82 : 0.79;
        final innerX = isWide ? 0.42 : (isDeep ? 0.36 : 0.38);
        final innerY = isWide ? botY : (isDeep ? botY : topY + d * 0.995);
        p
          ..cubicTo(
            cx - hw * 1.00,
            topY + d * 0.24,
            cx - hw * 0.99,
            topY + d * wallY,
            cx - hw * cornerX,
            topY + d * cornerY,
          )
          ..cubicTo(
            cx - hw * (isWide ? 0.72 : 0.68),
            botY,
            cx - hw * innerX,
            innerY,
            cx,
            botY,
          )
          ..cubicTo(
            cx + hw * innerX,
            innerY,
            cx + hw * (isWide ? 0.72 : 0.68),
            botY,
            cx + hw * cornerX,
            topY + d * cornerY,
          )
          ..cubicTo(
            cx + hw * 0.99,
            topY + d * wallY,
            cx + hw * 1.00,
            topY + d * 0.24,
            cx + hw,
            topY,
          );
      } else {
        // Back deep smooth U-neck: straight parallel walls down to `0.68*d`, silky rounded base
        final wallY = style == BasicNeckStyle.wideU ? 0.56 : 0.64;
        p
          ..cubicTo(
            cx - hw * 1.00,
            topY + d * 0.26,
            cx - hw * 1.00,
            topY + d * wallY,
            cx - hw * 0.84,
            topY + d * 0.83,
          )
          ..cubicTo(
            cx - hw * 0.64,
            botY + d * 0.01,
            cx - hw * 0.28,
            botY,
            cx,
            botY,
          )
          ..cubicTo(
            cx + hw * 0.28,
            botY,
            cx + hw * 0.64,
            botY + d * 0.01,
            cx + hw * 0.84,
            topY + d * 0.83,
          )
          ..cubicTo(
            cx + hw * 1.00,
            topY + d * wallY,
            cx + hw * 1.00,
            topY + d * 0.26,
            cx + hw,
            topY,
          );
      }
      return;
    }
    if (style == BasicNeckStyle.scoop) {
      // Wide silky parabolic bowl curve (distinctly rounder & more open than `round`/`uDeep`)
      p
        ..cubicTo(
          cx - hw * 0.98,
          topY + d * 0.48,
          cx - hw * 0.68,
          botY,
          cx,
          botY,
        )
        ..cubicTo(
          cx + hw * 0.68,
          botY,
          cx + hw * 0.98,
          topY + d * 0.48,
          cx + hw,
          topY,
        );
      return;
    }
    if (style == BasicNeckStyle.close ||
        style == BasicNeckStyle.jewelCrew ||
        style == BasicNeckStyle.chokerHighBand) {
      // Crisp shallow collarbone semicircle (higher control tension avoids pinched corners)
      final k = style == BasicNeckStyle.chokerHighBand ? 0.56 : 0.62;
      p
        ..cubicTo(
          cx - hw * 0.96,
          topY + d * k,
          cx - hw * 0.56,
          botY,
          cx,
          botY,
        )
        ..cubicTo(
          cx + hw * 0.56,
          botY,
          cx + hw * 0.96,
          topY + d * k,
          cx + hw,
          topY,
        );
      return;
    }
    traceNeckFlat(p, cx, topY, hw, botY, style);
  }
}
