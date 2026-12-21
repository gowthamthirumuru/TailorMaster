import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import '../flat_kit_core.dart';
import 'three_dart_spec.dart';

/// Hand-crafted **Batch B5 TailorTrix-exact 2D technical flats** built on the
/// pixel-verified [ThreeDartSpec] geometry:
///
/// - [BlouseFamily.sabyasachi]: Signature **wide contoured bridal midriff belt**
///   (`4.25"`) + flowing Armhole Princess upper bodice + delicate gold rail.
/// - [BlouseFamily.asymmetricPleatedSabyasachi]: ★ Couture Sabyasachi wide belt
///   paired with a **sweeping diagonal pleated silk drape** from left shoulder
///   across the bust down into the right belt seam.
/// - [BlouseFamily.paddedBraCut]: Armhole Princess bodice with **sculpted twin
///   molded bra-cup rings** & delicate inner padding stitch arcs.
class B5SabyaBraCutSpec {
  const B5SabyaBraCutSpec._();

  static const Color sabyaBeltTint = Color(0xFFDCE8F3);
  static const Color drapeTint = Color(0xFFECDCE0);
  static const Color padTint = Color(0xFFF3E9DC);
  static const Color goldTrim = Color(0xFF9E741E);

  static bool handles(BlouseFamily family) =>
      family == BlouseFamily.sabyasachi ||
      family == BlouseFamily.asymmetricPleatedSabyasachi ||
      family == BlouseFamily.paddedBraCut;

  /// Paints crisp B5 construction inside the clipped [ThreeDartSpec] bodice path.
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
      // Back view: crisp TailorTrix twin waist darts + optional BO seam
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

    if (family == BlouseFamily.paddedBraCut) {
      _paintPaddedBraCut(canvas, b, opening, hasPatti, strokeScale, neckBotY, seamPaint);
      return;
    }

    // --- SABYASACHI & ★ ASYMMETRIC PLEATED SABYASACHI ---
    final cfBeltY = topY + h * 0.735;
    final sideBeltY = topY + h * 0.720;
    final sideBeltX = h * 0.456;

    // 1. Broad contoured Sabyasachi midriff belt fill
    final beltPath = Path()
      ..moveTo(cx - sideBeltX, sideBeltY)
      ..cubicTo(
        cx - h * 0.29,
        topY + h * 0.790,
        cx - h * 0.11,
        topY + h * 0.775,
        cx,
        cfBeltY,
      )
      ..cubicTo(
        cx + h * 0.11,
        topY + h * 0.775,
        cx + h * 0.29,
        topY + h * 0.790,
        cx + sideBeltX,
        sideBeltY,
      )
      ..lineTo(cx + h * 0.42, hemY + 2)
      ..lineTo(cx - h * 0.42, hemY + 2)
      ..close();
    canvas.drawPath(
      beltPath,
      Paint()..color = sabyaBeltTint.withValues(alpha: 0.58),
    );

    // 2. Princess seams curving down smoothly into the wide belt
    for (final s in const [-1.0, 1.0]) {
      final seam = Path()
        ..moveTo(cx + s * h * 0.472, topY + h * 0.275)
        ..cubicTo(
          cx + s * h * 0.365,
          topY + h * 0.415,
          cx + s * h * 0.295,
          topY + h * 0.560,
          cx + s * h * 0.278,
          topY + h * 0.770,
        );
      canvas.drawPath(seam, seamPaint);
    }

    // 3. Asymmetric sweeping pleated drape overlay (★ couture showstopper!)
    if (family == BlouseFamily.asymmetricPleatedSabyasachi) {
      final drape = Path()
        ..moveTo(cx - h * 0.45, topY + h * 0.02)
        ..lineTo(cx - h * 0.24, topY + h * 0.01)
        ..cubicTo(
          cx - h * 0.06,
          topY + h * 0.36,
          cx + h * 0.18,
          topY + h * 0.55,
          cx + h * 0.38,
          sideBeltY + h * 0.03,
        )
        ..lineTo(cx + h * 0.10, topY + h * 0.768)
        ..cubicTo(
          cx - h * 0.12,
          topY + h * 0.56,
          cx - h * 0.32,
          topY + h * 0.34,
          cx - h * 0.45,
          topY + h * 0.02,
        )
        ..close();
      canvas.drawPath(drape, Paint()..color = drapeTint.withValues(alpha: 0.70));
      canvas.drawPath(
        drape,
        Paint()
          ..color = ThreeDartSpec.inkSeam
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.25 * strokeScale
          ..isAntiAlias = true,
      );
      // 4 graceful diagonal pleat lines following drape sweep
      final pleatPaint = Paint()
        ..color = ThreeDartSpec.inkFine.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.90 * strokeScale
        ..strokeCap = StrokeCap.round
        ..isAntiAlias = true;
      for (var i = 0; i < 4; i++) {
        final t = 0.20 + i * 0.20;
        final xTop = cx - h * (0.42 - 0.16 * t);
        final xBot = cx + h * (0.13 + 0.22 * t);
        final p = Path()
          ..moveTo(xTop, topY + h * 0.03)
          ..quadraticBezierTo(
            (xTop + xBot) * 0.48,
            topY + h * (0.46 + 0.02 * i),
            xBot,
            topY + h * (0.765 - 0.012 * i),
          );
        canvas.drawPath(p, pleatPaint);
      }
    }

    // 4. Crisp belt top contour + delicate antique-gold trim rail
    final goldRail = Paint()
      ..color = goldTrim.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.90 * strokeScale
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    for (final s in const [-1.0, 1.0]) {
      final topCurve = Path()
        ..moveTo(cx, cfBeltY)
        ..cubicTo(
          cx + s * h * 0.11,
          topY + h * 0.775,
          cx + s * h * 0.29,
          topY + h * 0.790,
          cx + s * sideBeltX,
          sideBeltY,
        );
      canvas.drawPath(topCurve, seamPaint);
      final dy = 3.2 * strokeScale;
      final railCurve = Path()
        ..moveTo(cx, cfBeltY + dy)
        ..cubicTo(
          cx + s * h * 0.11,
          topY + h * 0.775 + dy,
          cx + s * h * 0.29,
          topY + h * 0.790 + dy,
          cx + s * sideBeltX,
          sideBeltY + dy,
        );
      canvas.drawPath(railCurve, goldRail);
    }

    if (opening == BlouseOpening.frontOpen) {
      final plTop = math.min(cfBeltY - h * 0.10, neckBotY);
      canvas.drawLine(Offset(cx, plTop), Offset(cx, hemY), seamPaint);
    }
  }

  static void _paintPaddedBraCut(
    Canvas canvas,
    FlatBodiceBox b,
    BlouseOpening opening,
    bool hasPatti,
    double strokeScale,
    double neckBotY,
    Paint seamPaint,
  ) {
    final cx = b.cx;
    final h = b.height;
    final topY = b.topY;
    final hemY = b.hemY;
    final cfCupY = topY + h * 0.808;
    final sideCupY = topY + h * 0.790;
    final sideCupX = ThreeDartSpec.pattiCornerHalfW(b);

    // 1. Subtle molded foam cup pads (soft warm champagne tint + ring + inner curve)
    final cupRingPaint = Paint()
      ..color = goldTrim.withValues(alpha: 0.78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15 * strokeScale
      ..isAntiAlias = true;
    for (final s in const [-1.0, 1.0]) {
      final center = Offset(cx + s * h * 0.245, topY + h * 0.650);
      final rx = h * 0.145;
      final ry = h * 0.132;
      final rect = Rect.fromCenter(center: center, width: rx * 2, height: ry * 2);
      canvas.drawOval(rect, Paint()..color = padTint.withValues(alpha: 0.65));
      canvas.drawOval(rect, cupRingPaint);
      // Tiny inner apex dart circle cue
      canvas.drawCircle(
        center,
        2.0 * strokeScale,
        Paint()..color = ThreeDartSpec.inkSeam.withValues(alpha: 0.65),
      );
    }

    // 2. Classic Armhole Princess seam crossing smoothly through padded cups
    for (final s in const [-1.0, 1.0]) {
      final seamEndY = hasPatti ? (topY + h * 0.840) : hemY;
      final seam = Path()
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
      canvas.drawPath(seam, seamPaint);
    }

    // 3. Optional Cross-Patti cup-cradle arc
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

    if (opening == BlouseOpening.frontOpen) {
      final plTop = math.min(cfCupY - h * 0.12, neckBotY);
      canvas.drawLine(Offset(cx, plTop), Offset(cx, hemY), seamPaint);
    }
  }
}
