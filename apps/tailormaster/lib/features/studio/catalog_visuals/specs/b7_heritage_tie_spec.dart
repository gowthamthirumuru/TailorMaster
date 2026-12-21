import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import '../flat_kit_core.dart';
import 'three_dart_spec.dart';

/// Hand-crafted **Batch B7 TailorTrix-exact 2D technical flats** built on the
/// pixel-verified [ThreeDartSpec] geometry:
///
/// - [BlouseFamily.splitBackCorsetCholi]: ★ Corset-boned Armhole Princess front
///   + dramatic **split open center-back laced panel** with gold grommets.
/// - [BlouseFamily.angrakhaWrap]: Asymmetric **diagonal overlapping wrap front**
///   with blush-rose inner panel edge, gold binding & side waist tie-bow tassels.
/// - [BlouseFamily.tieBackCholi]: Clean no-patti 3-dart choli front + **twin
///   horizontal tie-back ribbons** with crisp bows & hanging latkan tassels.
class B7HeritageTieSpec {
  const B7HeritageTieSpec._();

  static const Color wrapTint = Color(0xFFECDCE0);
  static const Color goldTrim = Color(0xFF9E741E);

  static bool handles(BlouseFamily family) =>
      family == BlouseFamily.splitBackCorsetCholi ||
      family == BlouseFamily.angrakhaWrap ||
      family == BlouseFamily.tieBackCholi;

  /// Paints crisp B7 construction details inside the clipped [ThreeDartSpec] path.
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
    final seamPaint = Paint()
      ..color = ThreeDartSpec.inkSeam
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.38 * strokeScale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;
    final goldPaint = Paint()
      ..color = goldTrim
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05 * strokeScale
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    if (family == BlouseFamily.splitBackCorsetCholi) {
      if (!isFront) {
        // Dramatic split-back lacing gap with warm-gold grommets & ribbons
        final gap = h * 0.085;
        final topL = topY + h * 0.68;
        final botL = hemY - h * 0.05;
        canvas.drawRect(
          Rect.fromLTRB(cx - gap, topL - h * 0.04, cx + gap, hemY + 2),
          Paint()..color = const Color(0xFFF3F6F9),
        );
        for (final s in const [-1.0, 1.0]) {
          canvas.drawLine(Offset(cx + s * gap, topL - h * 0.04), Offset(cx + s * gap, hemY), seamPaint);
          canvas.drawLine(
            Offset(cx + s * h * 0.28, topY + h * 0.50),
            Offset(cx + s * h * 0.26, hemY),
            seamPaint..strokeWidth = 1.1 * strokeScale,
          );
        }
        const rows = 4;
        for (var i = 0; i < rows; i++) {
          final y0 = topL + (botL - topL) * (i / rows);
          final y1 = topL + (botL - topL) * ((i + 0.85) / rows);
          canvas.drawCircle(Offset(cx - gap, y0), 1.5 * strokeScale, Paint()..color = goldTrim);
          canvas.drawCircle(Offset(cx + gap, y0), 1.5 * strokeScale, Paint()..color = goldTrim);
          if (i < rows - 1) {
            canvas.drawLine(Offset(cx - gap, y0), Offset(cx + gap, y1), goldPaint);
            canvas.drawLine(Offset(cx + gap, y0), Offset(cx - gap, y1), goldPaint);
          }
        }
      } else {
        // Boned princess front
        for (final s in const [-1.0, 1.0]) {
          final seam = Path()
            ..moveTo(cx + s * h * 0.472, topY + h * 0.275)
            ..cubicTo(
              cx + s * h * 0.365,
              topY + h * 0.42,
              cx + s * h * 0.295,
              topY + h * 0.56,
              cx + s * h * 0.275,
              hemY,
            );
          canvas.drawPath(seam, seamPaint);
          canvas.drawLine(
            Offset(cx + s * h * 0.145, topY + h * 0.50),
            Offset(cx + s * h * 0.135, hemY),
            goldPaint,
          );
        }
      }
      return;
    }

    if (family == BlouseFamily.angrakhaWrap) {
      if (!isFront) {
        for (final s in const [-1.0, 1.0]) {
          final dx = cx + s * h * 0.223;
          canvas.drawLine(
            Offset(dx, hemY),
            Offset(dx, topY + h * 0.775),
            seamPaint..strokeWidth = 1.15 * strokeScale,
          );
        }
        return;
      }
      // Underlying right flap edge
      canvas.drawLine(
        Offset(cx + h * 0.24, topY + h * 0.01),
        Offset(cx - h * 0.14, topY + h * 0.72),
        seamPaint..color = ThreeDartSpec.inkFine,
      );
      // Dominant left-to-right overlapping diagonal wrap panel (6.5 cm overlap cue!)
      final wrapOverlay = Path()
        ..moveTo(cx - h * 0.48, topY + h * 0.02)
        ..lineTo(cx - h * 0.24, topY + h * 0.01)
        ..cubicTo(
          cx - h * 0.05,
          topY + h * 0.36,
          cx + h * 0.16,
          topY + h * 0.64,
          cx + h * 0.32,
          hemY,
        )
        ..lineTo(cx - h * 0.40, hemY)
        ..close();
      canvas.drawPath(wrapOverlay, Paint()..color = wrapTint.withValues(alpha: 0.44));
      final wrapEdge = Path()
        ..moveTo(cx - h * 0.24, topY + h * 0.01)
        ..cubicTo(
          cx - h * 0.05,
          topY + h * 0.36,
          cx + h * 0.16,
          topY + h * 0.64,
          cx + h * 0.32,
          hemY,
        );
      canvas.drawPath(wrapEdge, seamPaint..color = ThreeDartSpec.inkSeam);
      // Delicate antique-gold piping along wrap edge
      canvas.drawPath(
        wrapEdge.shift(Offset(-2.2 * strokeScale, 0)),
        goldPaint,
      );
      // Waist tie-knot & dual dori tassels at right side overlap!
      final tie = Offset(cx + h * 0.30, hemY - h * 0.08);
      canvas.drawCircle(tie, 2.4 * strokeScale, Paint()..color = goldTrim);
      canvas.drawLine(tie, tie + Offset(h * 0.08, h * 0.07), goldPaint);
      canvas.drawLine(tie, tie + Offset(h * 0.04, h * 0.11), goldPaint);
      return;
    }

    // --- TIE-BACK CHOLI ---
    if (!isFront) {
      // Back ribbons & bows are painted unclipped via paintTieBackRibbons(...)
      // so they span cleanly across the open deep-U back cutout!
      return;
    }

    // Front view: clean no-patti 3-dart choli shaping
    final neckBotY = ThreeDartSpec.neckBottomY(
      neckStyle,
      topY,
      hemY,
      isFront: true,
      collar: collarStyle,
    );
    ThreeDartSpec.paintConstruction(
      canvas,
      b,
      opening: opening,
      hasPatti: false,
      isFront: true,
      strokeScale: strokeScale,
      neckStyle: neckStyle,
      collarStyle: collarStyle,
    );
    // Subtle waist drawstring hem binding cue
    canvas.drawLine(
      Offset(cx - h * 0.39, hemY - h * 0.04),
      Offset(cx + h * 0.39, hemY - h * 0.04),
      goldPaint,
    );
      if (opening == BlouseOpening.frontOpen) {
      canvas.drawLine(
        Offset(cx, math.min(hemY - h * 0.14, neckBotY)),
        Offset(cx, hemY),
        seamPaint,
      );
    }
  }

  /// Paints Tie-Back Choli's twin horizontal ribbons, bows & hanging tassels
  /// **unclipped** so they span gracefully across the open deep-U back cutout.
  static void paintTieBackRibbons(
    Canvas canvas,
    FlatBodiceBox b, {
    required double strokeScale,
  }) {
    final cx = b.cx;
    final h = b.height;
    final topY = b.topY;
    final hemY = b.hemY;
    final goldPaint = Paint()
      ..color = goldTrim
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.05 * strokeScale
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    final upperTieY = topY + h * 0.22;
    final lowerTieY = hemY - h * 0.11;
    for (final y in [upperTieY, lowerTieY]) {
      canvas.drawLine(
        Offset(cx - h * 0.26, y),
        Offset(cx + h * 0.26, y),
        goldPaint..strokeWidth = 2.0 * strokeScale,
      );
      for (final s in const [-1.0, 1.0]) {
        final loop = Path()
          ..moveTo(cx, y)
          ..cubicTo(
            cx + s * h * 0.075,
            y - h * 0.06,
            cx + s * h * 0.115,
            y + h * 0.025,
            cx,
            y,
          );
        canvas.drawPath(loop, Paint()..color = wrapTint);
        canvas.drawPath(loop, goldPaint..strokeWidth = 1.05 * strokeScale);
      }
      canvas.drawCircle(Offset(cx, y), 2.1 * strokeScale, Paint()..color = goldTrim);
      canvas.drawLine(Offset(cx, y), Offset(cx - h * 0.045, y + h * 0.10), goldPaint);
      canvas.drawLine(Offset(cx, y), Offset(cx + h * 0.045, y + h * 0.10), goldPaint);
    }
  }
}
