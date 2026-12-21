import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import '../flat_kit_core.dart';
import 'three_dart_spec.dart';

/// Hand-crafted **Batch B6 TailorTrix-exact 2D technical flats** built on the
/// pixel-verified [ThreeDartSpec] geometry:
///
/// - [BlouseFamily.triPanelBustier]: 3 structured vertical bustier channels +
///   delicate under-bust cradle bar & crisp flat waist hem.
/// - [BlouseFamily.corsetBustier]: Sculpted **Basque V-hem** (`+0.095h`), **5
///   vertical boning ribs**, and **criss-cross center-back lacing grommets**.
/// - [BlouseFamily.sculptedSweetheartBustier]: ★ **Basque V-hem** + vertical
///   boning ribs + **contoured blush-rose molded bust cups** & gold trim.
class B6BustierSpec {
  const B6BustierSpec._();

  static const Color boneTint = Color(0xFFDCE8F3);
  static const Color cupTint = Color(0xFFECDCE0);
  static const Color goldTrim = Color(0xFF9E741E);

  static bool handles(BlouseFamily family) =>
      family == BlouseFamily.triPanelBustier ||
      family == BlouseFamily.corsetBustier ||
      family == BlouseFamily.sculptedSweetheartBustier;

  static double basqueDipFor(BlouseFamily family) =>
      (family == BlouseFamily.corsetBustier ||
              family == BlouseFamily.sculptedSweetheartBustier)
          ? 0.095
          : 0.0;

  /// Paints crisp B6 bustier/corset channels, boning ribs & lacing inside the
  /// clipped [ThreeDartSpec] bodice silhouette.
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
    final cx = b.cx;
    final h = b.height;
    final topY = b.topY;
    final hemY = b.hemY;
    final dipH = h * basqueDipFor(family);

    final seamPaint = Paint()
      ..color = ThreeDartSpec.inkSeam
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.35 * strokeScale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final boneRailPaint = Paint()
      ..color = goldTrim.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85 * strokeScale
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    if (!isFront) {
      // BACK VIEW: vertical boning channels + criss-cross corset lacing on Corset Bustier!
      final boneXs = family == BlouseFamily.triPanelBustier
          ? const [-0.26, 0.26]
          : const [-0.30, -0.14, 0.14, 0.30];
      for (final f in boneXs) {
        final bx = cx + h * f;
        canvas.drawLine(
          Offset(bx, topY + h * 0.45),
          Offset(bx, hemY + 2),
          seamPaint..strokeWidth = 1.15 * strokeScale,
        );
      }
      if (family == BlouseFamily.corsetBustier ||
          family == BlouseFamily.sculptedSweetheartBustier) {
        // Crisp center-back grommet lacing panel
        final topL = topY + h * 0.68;
        final botL = hemY - h * 0.04;
        final gap = h * 0.055;
        canvas.drawLine(
          Offset(cx - gap, topL - h * 0.02),
          Offset(cx - gap, hemY),
          seamPaint,
        );
        canvas.drawLine(
          Offset(cx + gap, topL - h * 0.02),
          Offset(cx + gap, hemY),
          seamPaint,
        );
        const rows = 4;
        for (var i = 0; i < rows; i++) {
          final y0 = topL + (botL - topL) * (i / rows);
          final y1 = topL + (botL - topL) * ((i + 0.85) / rows);
          canvas.drawCircle(Offset(cx - gap, y0), 1.4 * strokeScale, Paint()..color = goldTrim);
          canvas.drawCircle(Offset(cx + gap, y0), 1.4 * strokeScale, Paint()..color = goldTrim);
          if (i < rows - 1) {
            canvas.drawLine(Offset(cx - gap, y0), Offset(cx + gap, y1), boneRailPaint);
            canvas.drawLine(Offset(cx + gap, y0), Offset(cx - gap, y1), boneRailPaint);
          }
        }
      }
      return;
    }

    // --- FRONT VIEW ---
    if (family == BlouseFamily.triPanelBustier) {
      // 3 crisp structured front panels with subtle slate fill on center panel
      final pL = cx - h * 0.145;
      final pR = cx + h * 0.145;
      final topBandY = topY + h * 0.50;
      canvas.drawRect(
        Rect.fromLTRB(pL, topBandY, pR, hemY + 2),
        Paint()..color = boneTint.withValues(alpha: 0.45),
      );
      // 4 crisp vertical panel seams + outer boning ticks
      for (final f in const [-0.32, -0.145, 0.145, 0.32]) {
        final bxTop = cx + h * f * 1.06;
        final bxBot = cx + h * f * 0.94;
        canvas.drawLine(Offset(bxTop, topY + h * 0.34), Offset(bxBot, hemY + 2), seamPaint);
      }
      // Curved under-bust cradle bar
      for (final s in const [-1.0, 1.0]) {
        final arc = Path()
          ..moveTo(cx, topY + h * 0.725)
          ..quadraticBezierTo(
            cx + s * h * 0.23,
            topY + h * 0.775,
            cx + s * h * 0.46,
            topY + h * 0.715,
          );
        canvas.drawPath(arc, seamPaint);
      }
      return;
    }

    // --- CORSET BUSTIER & ★ SCULPTED SWEETHEART BUSTIER (Basque V-Hem + 5 Boning Ribs!) ---
    if (family == BlouseFamily.sculptedSweetheartBustier) {
      // Soft blush-rose sculpted molded cup domes
      for (final s in const [-1.0, 1.0]) {
        final cup = Path()
          ..moveTo(cx + s * h * 0.02, topY + h * 0.705)
          ..cubicTo(
            cx + s * h * 0.14,
            topY + h * 0.765,
            cx + s * h * 0.34,
            topY + h * 0.765,
            cx + s * h * 0.44,
            topY + h * 0.610,
          )
          ..cubicTo(
            cx + s * h * 0.36,
            topY + h * 0.505,
            cx + s * h * 0.16,
            topY + h * 0.525,
            cx + s * h * 0.02,
            topY + h * 0.580,
          )
          ..close();
        canvas.drawPath(cup, Paint()..color = cupTint.withValues(alpha: 0.72));
        canvas.drawPath(
          cup,
          Paint()
            ..color = goldTrim
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.25 * strokeScale
            ..isAntiAlias = true,
        );
      }
    }

    // 5 vertical sculpted corset boning channels converging subtly toward waist/basque
    for (final f in const [-0.34, -0.175, 0.0, 0.175, 0.34]) {
      final bxTop = cx + h * f * 1.05;
      final bxBot = cx + h * f * 0.88;
      final yStart = f == 0.0 ? (topY + h * 0.505) : (topY + h * 0.420);
      final yEnd = f == 0.0 ? (hemY + dipH) : (hemY + dipH * (1.0 - f.abs() * 2.1).clamp(0.0, 1.0));
      canvas.drawLine(Offset(bxTop, yStart), Offset(bxBot, yEnd + 2), seamPaint);
      // Subtle parallel gold boning rail stitch
      final railOff = (f == 0.0 ? 0.0 : f.sign) * 2.2 * strokeScale;
      if (f != 0.0) {
        canvas.drawLine(
          Offset(bxTop + railOff, yStart + 3),
          Offset(bxBot + railOff, yEnd),
          boneRailPaint,
        );
      }
    }

    // Sculpted under-bust cup cradle seam across waist
    for (final s in const [-1.0, 1.0]) {
      final cradle = Path()
        ..moveTo(cx, topY + h * 0.715)
        ..quadraticBezierTo(
          cx + s * h * 0.23,
          topY + h * 0.770,
          cx + s * h * 0.46,
          topY + h * 0.700,
        );
      canvas.drawPath(cradle, seamPaint);
    }
  }
}
