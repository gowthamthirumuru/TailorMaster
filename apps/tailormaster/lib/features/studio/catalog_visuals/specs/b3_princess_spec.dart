import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import '../flat_kit_core.dart';
import 'three_dart_spec.dart';

/// Hand-crafted **Batch B3 TailorTrix-exact 2D technical flats** built on the
/// pixel-verified [ThreeDartSpec] geometry:
///
/// - [BlouseFamily.princess]: Classic **Armhole Princess Cut** — continuous
///   S-curve seam from exact armhole midpoint through bust apex to hem/belt.
/// - [BlouseFamily.shoulderPrincess]: **Shoulder Princess Cut** — sweeping
///   vertical panel seam from exact shoulder strap midpoint through bust apex
///   down to flat waist hem (unmistakably distinct from Armhole Princess!).
/// - [BlouseFamily.lotusPanelPrincess]: ★ **Lotus Panel Princess** — Armhole
///   Princess panels framed by sculpted twin lower lotus-petal arches.
class B3PrincessSpec {
  const B3PrincessSpec._();

  static const Color lotusFill = Color(0xFFECDCE0);
  static const Color lotusGold = Color(0xFF9E741E);

  static bool handles(BlouseFamily family) =>
      family == BlouseFamily.princess ||
      family == BlouseFamily.shoulderPrincess ||
      family == BlouseFamily.lotusPanelPrincess;

  /// Paints crisp B3 princess-cut panel seams inside the clipped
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
      // Back view: clean TailorTrix twin waist darts + optional BO seam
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

    final showBelt = hasPatti &&
        family != BlouseFamily.shoulderPrincess &&
        family != BlouseFamily.lotusPanelPrincess;
    final cfCupY = topY + h * 0.808;
    final sideCupY = topY + h * 0.790;
    final sideCupX = ThreeDartSpec.pattiCornerHalfW(b);

    // 1. Optional Lotus Petal lower arches (underneath structural seams for crisp layering!)
    if (family == BlouseFamily.lotusPanelPrincess) {
      for (final s in const [-1.0, 1.0]) {
        final petal = Path()
          ..moveTo(cx, hemY + 2)
          ..cubicTo(
            cx + s * h * 0.08,
            topY + h * 0.76,
            cx + s * h * 0.19,
            topY + h * 0.67,
            cx + s * h * 0.278,
            topY + h * 0.72,
          )
          ..lineTo(cx + s * h * 0.268, hemY + 2)
          ..close();
        canvas.drawPath(petal, Paint()..color = lotusFill.withValues(alpha: 0.70));
        final arch = Path()
          ..moveTo(cx, hemY)
          ..cubicTo(
            cx + s * h * 0.08,
            topY + h * 0.76,
            cx + s * h * 0.19,
            topY + h * 0.67,
            cx + s * h * 0.278,
            topY + h * 0.72,
          );
        canvas.drawPath(
          arch,
          Paint()
            ..color = lotusGold
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.35 * strokeScale
            ..strokeCap = StrokeCap.round
            ..isAntiAlias = true,
        );
      }
    }

    // 2. Signature flowing Princess Seam curves (left & right symmetrical!)
    for (final s in const [-1.0, 1.0]) {
      final seamEndY = showBelt ? (topY + h * 0.840) : hemY;
      final Path seam;
      if (family == BlouseFamily.shoulderPrincess) {
        // Shoulder strap midpoint `(±0.362h, 0.014h)` → bust apex → flat waist hem
        seam = Path()
          ..moveTo(cx + s * h * 0.362, topY + h * 0.010)
          ..cubicTo(
            cx + s * h * 0.355,
            topY + h * 0.30,
            cx + s * h * 0.302,
            topY + h * 0.56,
            cx + s * h * 0.285,
            topY + h * 0.69,
          )
          ..cubicTo(
            cx + s * h * 0.276,
            topY + h * 0.80,
            cx + s * h * 0.268,
            topY + h * 0.90,
            cx + s * h * 0.262,
            hemY,
          );
      } else {
        // Armhole midpoint `(±0.472h, 0.275h)` → flowing S-curve through bust apex → waist/belt
        seam = Path()
          ..moveTo(cx + s * h * 0.472, topY + h * 0.275)
          ..cubicTo(
            cx + s * h * 0.365,
            topY + h * 0.42,
            cx + s * h * 0.295,
            topY + h * 0.56,
            cx + s * h * 0.282,
            topY + h * 0.68,
          )
          ..cubicTo(
            cx + s * h * 0.275,
            topY + h * 0.76,
            cx + s * h * 0.270,
            math.min(seamEndY, topY + h * 0.84),
            cx + s * h * 0.268,
            seamEndY,
          );
      }
      canvas.drawPath(seam, seamPaint);
    }

    // 3. Optional Cross-Patti cup-cradle arc (Armhole Princess WP)
    if (showBelt) {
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

    // 4. Center-Front vertical placket seam (`FO` = crisp single dark line)
    if (opening == BlouseOpening.frontOpen) {
      final plTop = math.min(cfCupY - h * 0.12, neckBotY);
      canvas.drawLine(Offset(cx, plTop), Offset(cx, hemY), seamPaint);
    }
  }
}
