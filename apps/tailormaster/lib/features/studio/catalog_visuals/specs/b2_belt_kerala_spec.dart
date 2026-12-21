import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import '../flat_kit_core.dart';
import 'three_dart_spec.dart';

/// Hand-crafted **Batch B2 TailorTrix-exact 2D technical flats** built on the
/// pixel-verified [ThreeDartSpec] geometry:
///
/// - [BlouseFamily.madrasiBelt]: Iconic South Indian **wide contoured Madrasi
///   belt** (`4.5"` CF height vs `4.0"` standard) with delicate double-stitch
///   top rail, warm-gold belt highlight, and raised 3-dart shaping.
/// - [BlouseFamily.keralaPlain]: Traditional **Kerala Kasavu** plain blouse
///   (`hasPatti: false`) on soft ivory cotton with authentic **woven gold
///   kasavu hem & sleeve cuff zari border** (no Cross-Patti cut line!).
class B2BeltKeralaSpec {
  const B2BeltKeralaSpec._();

  static const Color kasavuIvory = Color(0xFFFAF5E8);
  static const Color kasavuGold = Color(0xFFE7C76E);
  static const Color kasavuInk = Color(0xFF9E741E);

  static bool handles(BlouseFamily family) =>
      family == BlouseFamily.madrasiBelt || family == BlouseFamily.keralaPlain;

  /// Paints family-specific internal construction inside the clipped
  /// [ThreeDartSpec] bodice silhouette.
  static void paintConstruction(
    Canvas canvas,
    FlatBodiceBox b, {
    required BlouseFamily family,
    required BlouseOpening opening,
    required bool hasPatti,
    required bool isFront,
    required double strokeScale,
    required BasicNeckStyle neckStyle,
    CollarStyle collarStyle = CollarStyle.none,
  }) {
    if (family == BlouseFamily.madrasiBelt) {
      _paintMadrasiBelt(
        canvas,
        b,
        opening: opening,
        isFront: isFront,
        strokeScale: strokeScale,
        neckStyle: neckStyle,
        collarStyle: collarStyle,
      );
    } else {
      _paintKeralaPlain(
        canvas,
        b,
        opening: opening,
        isFront: isFront,
        strokeScale: strokeScale,
        neckStyle: neckStyle,
        collarStyle: collarStyle,
      );
    }
  }

  static void _paintMadrasiBelt(
    Canvas canvas,
    FlatBodiceBox b, {
    required BlouseOpening opening,
    required bool isFront,
    required double strokeScale,
    required BasicNeckStyle neckStyle,
    CollarStyle collarStyle = CollarStyle.none,
  }) {
    final cx = b.cx;
    final h = b.height;
    final topY = b.topY;
    final hemY = b.hemY;
    final neckBotY = ThreeDartSpec.neckBottomY(
      neckStyle,
      topY,
      hemY,
      isFront: isFront,
      collar: collarStyle,
    );

    final seamPaint = Paint()
      ..color = ThreeDartSpec.inkSeam
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.40 * strokeScale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    if (!isFront) {
      // Back view: crisp twin waist darts + optional BO seam (matching B0 exact)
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

    // --- FRONT VIEW: Wide sculpted Madrasi Belt (taller ~28% vs standard ~20%) ---
    final cfBeltY = topY + h * 0.720;
    final sideBeltY = topY + h * 0.708;
    final sideBeltX = h * 0.460;

    // 1. Subtle warm-gold belt fill inside exact curved upper contour
    final beltPath = Path()
      ..moveTo(cx - sideBeltX, sideBeltY)
      ..cubicTo(
        cx - h * 0.30,
        topY + h * 0.788,
        cx - h * 0.115,
        topY + h * 0.768,
        cx,
        cfBeltY,
      )
      ..cubicTo(
        cx + h * 0.115,
        topY + h * 0.768,
        cx + h * 0.30,
        topY + h * 0.788,
        cx + sideBeltX,
        sideBeltY,
      )
      ..lineTo(cx + h * 0.42, hemY + 2)
      ..lineTo(cx - h * 0.42, hemY + 2)
      ..close();
    canvas.drawPath(
      beltPath,
      Paint()..color = kasavuGold.withValues(alpha: 0.28),
    );

    // 2. Crisp curved upper seam + delicate parallel top-stitch rail (hallmark of Madrasi Belt!)
    final railPaint = Paint()
      ..color = kasavuInk.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85 * strokeScale
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    for (final s in const [-1.0, 1.0]) {
      final topCurve = Path()
        ..moveTo(cx, cfBeltY)
        ..cubicTo(
          cx + s * h * 0.115,
          topY + h * 0.768,
          cx + s * h * 0.30,
          topY + h * 0.788,
          cx + s * sideBeltX,
          sideBeltY,
        );
      canvas.drawPath(topCurve, seamPaint);

      final dy = 3.2 * strokeScale;
      final railCurve = Path()
        ..moveTo(cx, cfBeltY + dy)
        ..cubicTo(
          cx + s * h * 0.115,
          topY + h * 0.768 + dy,
          cx + s * h * 0.30,
          topY + h * 0.788 + dy,
          cx + s * sideBeltX,
          sideBeltY + dy,
        );
      canvas.drawPath(railCurve, railPaint);
    }

    // 3. Raised 3-Dart shaping cleanly seated above the taller Madrasi belt
    for (final s in const [-1.0, 1.0]) {
      // Vertical waist dart (short crisp tuck above belt)
      canvas.drawLine(
        Offset(cx + s * h * 0.270, topY + h * 0.760),
        Offset(cx + s * h * 0.268, topY + h * 0.665),
        seamPaint,
      );
      // Horizontal CF dart (shifted smoothly upward to 0.618h above wider belt)
      final hDart = Path()
        ..moveTo(cx, topY + h * 0.618)
        ..quadraticBezierTo(
          cx + s * h * 0.085,
          topY + h * 0.629,
          cx + s * h * 0.158,
          topY + h * 0.619,
        );
      canvas.drawPath(hDart, seamPaint);
      // Angled armhole dart
      final armDart = Path()
        ..moveTo(cx + s * h * 0.478, topY + h * 0.402)
        ..quadraticBezierTo(
          cx + s * h * 0.412,
          topY + h * 0.495,
          cx + s * h * 0.326,
          topY + h * 0.568,
        );
      canvas.drawPath(armDart, seamPaint);
    }

    // 4. Center-Front vertical seam (FO = clean single dark line)
    if (opening == BlouseOpening.frontOpen) {
      final plTop = math.min(cfBeltY - h * 0.10, neckBotY);
      canvas.drawLine(Offset(cx, plTop), Offset(cx, hemY), seamPaint);
    }
  }

  static void _paintKeralaPlain(
    Canvas canvas,
    FlatBodiceBox b, {
    required BlouseOpening opening,
    required bool isFront,
    required double strokeScale,
    required BasicNeckStyle neckStyle,
    CollarStyle collarStyle = CollarStyle.none,
  }) {
    final cx = b.cx;
    final h = b.height;
    final topY = b.topY;
    final hemY = b.hemY;
    final neckBotY = ThreeDartSpec.neckBottomY(
      neckStyle,
      topY,
      hemY,
      isFront: isFront,
      collar: collarStyle,
    );

    final seamPaint = Paint()
      ..color = ThreeDartSpec.inkSeam
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.40 * strokeScale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    // Signature woven **Kasavu Zari Border** band across bottom hem (Front & Back!)
    final bandTop = hemY - h * 0.115;
    final bandRect = Rect.fromLTRB(cx - h * 0.52, bandTop, cx + h * 0.52, hemY + 2);
    canvas.drawRect(bandRect, Paint()..color = kasavuGold.withValues(alpha: 0.72));
    // Crisp dark-gold woven selvedge double border lines
    final zariPaint = Paint()
      ..color = kasavuInk
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15 * strokeScale
      ..isAntiAlias = true;
    canvas.drawLine(Offset(cx - h * 0.52, bandTop), Offset(cx + h * 0.52, bandTop), zariPaint);
    canvas.drawLine(
      Offset(cx - h * 0.52, bandTop + h * 0.022),
      Offset(cx + h * 0.52, bandTop + h * 0.022),
      zariPaint..strokeWidth = 0.70 * strokeScale,
    );
    canvas.drawLine(
      Offset(cx - h * 0.52, hemY - h * 0.020),
      Offset(cx + h * 0.52, hemY - h * 0.020),
      zariPaint,
    );

    if (!isFront) {
      // Back view: delicate twin waist darts stopping cleanly at kasavu zari border top
      for (final s in const [-1.0, 1.0]) {
        final dx = cx + s * h * 0.223;
        canvas.drawLine(
          Offset(dx, bandTop),
          Offset(dx, topY + h * 0.735),
          seamPaint..strokeWidth = 1.15 * strokeScale,
        );
      }
      if (opening == BlouseOpening.backOpen) {
        final plTop = math.min(bandTop - h * 0.10, neckBotY);
        canvas.drawLine(
          Offset(cx, plTop),
          Offset(cx, hemY),
          seamPaint..strokeWidth = 1.40 * strokeScale,
        );
      }
      return;
    }

    // --- FRONT VIEW: Clean no-patti plain torso + classic 3 darts down to kasavu hem ---
    for (final s in const [-1.0, 1.0]) {
      // Continuous waist dart dropping straight to top edge of zari border (NO cross-patti arc!)
      canvas.drawLine(
        Offset(cx + s * h * 0.268, bandTop),
        Offset(cx + s * h * 0.262, topY + h * 0.715),
        seamPaint,
      );
      // Horizontal CF dart
      final hDart = Path()
        ..moveTo(cx, topY + h * 0.655)
        ..quadraticBezierTo(
          cx + s * h * 0.085,
          topY + h * 0.666,
          cx + s * h * 0.158,
          topY + h * 0.656,
        );
      canvas.drawPath(hDart, seamPaint);
      // Angled armhole dart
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

    // Center-Front vertical placket seam (`FO`)
    if (opening == BlouseOpening.frontOpen) {
      final plTop = math.min(bandTop - h * 0.14, neckBotY);
      canvas.drawLine(Offset(cx, plTop), Offset(cx, hemY), seamPaint);
    }
  }

  /// Paints crisp matching **golden kasavu cuff band** onto Kerala Plain's
  /// short/basic sleeve flat so cuffs match the hem border identically.
  static void paintKasavuSleeveCuffBand(
    Canvas canvas,
    FlatBodiceBox b, {
    required double sign,
    required double strokeScale,
    double reachScale = 1.0,
    bool isFront = true,
  }) {
    final h = b.height;
    final topY = b.topY;
    final shY = topY + h * (isFront ? 0.025 : 0.022);
    final shX = b.cx + sign * (isFront ? b.shW : h * 0.494);
    final pOuter = Offset(
      shX + sign * h * (0.360 * reachScale),
      shY + h * (0.448 * reachScale),
    );
    final pInner = Offset(
      pOuter.dx - sign * h * (0.232 * reachScale),
      pOuter.dy + h * (0.163 * reachScale),
    );
    final edge = pInner - pOuter;
    final len = math.max(1.0, edge.distance);
    // Outward normal pointing back UP the sleeve interior
    var n = Offset(edge.dy / len, -edge.dx / len);
    if (n.dy > 0) n = -n;
    final bandW = h * 0.085;
    final cuff = Path()
      ..moveTo(pOuter.dx, pOuter.dy)
      ..lineTo(pInner.dx, pInner.dy)
      ..lineTo(pInner.dx + n.dx * bandW, pInner.dy + n.dy * bandW)
      ..lineTo(pOuter.dx + n.dx * bandW, pOuter.dy + n.dy * bandW)
      ..close();
    canvas.drawPath(cuff, Paint()..color = kasavuGold.withValues(alpha: 0.72));
    final zariPaint = Paint()
      ..color = kasavuInk
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05 * strokeScale
      ..isAntiAlias = true;
    canvas.drawLine(
      pOuter + n * bandW,
      pInner + n * bandW,
      zariPaint,
    );
    canvas.drawLine(pOuter, pInner, Paint()
      ..color = ThreeDartSpec.inkOuter
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.65 * strokeScale
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true);
  }
}
