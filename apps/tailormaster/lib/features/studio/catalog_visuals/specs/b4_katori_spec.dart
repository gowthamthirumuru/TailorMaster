import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import '../flat_kit_core.dart';
import 'three_dart_spec.dart';

/// Hand-crafted **Batch B4 TailorTrix-exact 2D technical flats** built on the
/// pixel-verified [ThreeDartSpec] geometry:
///
/// - [BlouseFamily.katori]: Classic **Single-Piece Katori** — sculpted rounded
///   Katori cup seam sweeping from neck-side around bust apex into Cross-Patti,
///   with crisp vertical cup dart.
/// - [BlouseFamily.doubleKatori]: **2-Piece Split-Cup Double Katori** — adds
///   the exact curved horizontal **bust-equator split seam** + soft slate
///   crescent lower-sling cue (`45°` upper dome vs `0°` straight lower cradle).
/// - [BlouseFamily.doubleYokeKatori]: ★ **Double-Yoke Katori** — adds the
///   contrast blush-rose upper shoulder yoke panel framed by antique-gold trim.
class B4KatoriSpec {
  const B4KatoriSpec._();

  static const Color lowerSlingTint = Color(0xFFDCE8F3);
  static const Color yokeTint = Color(0xFFECDCE0);
  static const Color goldTrim = Color(0xFF9E741E);

  static bool handles(BlouseFamily family) =>
      family == BlouseFamily.katori ||
      family == BlouseFamily.doubleKatori ||
      family == BlouseFamily.doubleYokeKatori;

  /// Paints crisp B4 Katori / Double Katori / Double-Yoke Katori construction
  /// inside the clipped [ThreeDartSpec] bodice silhouette.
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

    // Optional contrast upper shoulder yoke on ★ Double-Yoke Katori (Front & Back!)
    if (family == BlouseFamily.doubleYokeKatori) {
      final yokeY = topY + h * 0.27;
      canvas.drawRect(
        Rect.fromLTRB(cx - h * 0.54, topY - 2, cx + h * 0.54, yokeY),
        Paint()..color = yokeTint.withValues(alpha: 0.78),
      );
      canvas.drawLine(
        Offset(cx - h * 0.54, yokeY),
        Offset(cx + h * 0.54, yokeY),
        Paint()
          ..color = goldTrim
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.35 * strokeScale
          ..isAntiAlias = true,
      );
    }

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

    final cfCupY = topY + h * 0.808;
    final sideCupY = topY + h * 0.790;
    final sideCupX = ThreeDartSpec.pattiCornerHalfW(b);
    final isDouble = family == BlouseFamily.doubleKatori ||
        family == BlouseFamily.doubleYokeKatori;

    // 1. Optional lower crescent sling tint for Double Katori (visually splits 2-piece cup!)
    if (isDouble) {
      for (final s in const [-1.0, 1.0]) {
        final lowerSling = Path()
          ..moveTo(cx, topY + h * 0.650)
          ..quadraticBezierTo(
            cx + s * h * 0.19,
            topY + h * 0.695,
            cx + s * h * 0.340,
            topY + h * 0.640,
          )
          ..cubicTo(
            cx + s * h * 0.350,
            topY + h * 0.725,
            cx + s * h * 0.320,
            topY + h * 0.805,
            cx + s * h * 0.258,
            hasPatti ? (topY + h * 0.846) : hemY,
          )
          ..cubicTo(
            cx + s * h * 0.145,
            topY + h * 0.858,
            cx + s * h * 0.045,
            topY + h * 0.835,
            cx,
            cfCupY,
          )
          ..close();
        canvas.drawPath(
          lowerSling,
          Paint()..color = lowerSlingTint.withValues(alpha: 0.56),
        );
      }
    }

    // 2. Signature Katori curved cup seam (sweeping smoothly from upper neck/chest → bust → Cross Patti!)
    for (final s in const [-1.0, 1.0]) {
      final katoriStart = Offset(cx + s * h * 0.235, topY + h * 0.350);
      final katoriArc = Path()
        ..moveTo(katoriStart.dx, katoriStart.dy)
        ..cubicTo(
          cx + s * h * 0.345,
          topY + h * 0.440,
          cx + s * h * 0.382,
          topY + h * 0.665,
          cx + s * h * 0.258,
          hasPatti ? (topY + h * 0.846) : hemY,
        );
      canvas.drawPath(katoriArc, seamPaint);

      if (isDouble) {
        // Signature curved horizontal bust-equator seam (exact match to Double Katori draft!)
        final eqCurve = Path()
          ..moveTo(cx, topY + h * 0.650)
          ..quadraticBezierTo(
            cx + s * h * 0.19,
            topY + h * 0.695,
            cx + s * h * 0.340,
            topY + h * 0.640,
          );
        canvas.drawPath(eqCurve, seamPaint);
      } else {
        // Single-piece Katori center cup dart
        canvas.drawLine(
          Offset(cx + s * h * 0.160, hasPatti ? (topY + h * 0.840) : hemY),
          Offset(cx + s * h * 0.158, topY + h * 0.695),
          seamPaint,
        );
      }
    }

    // 3. Classic Cross-Patti cup-cradle arc (standard on Katori blouses)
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

    // 4. Center-Front vertical placket seam (`FO` = crisp single dark line)
    if (opening == BlouseOpening.frontOpen) {
      final plTop = math.min(cfCupY - h * 0.12, neckBotY);
      canvas.drawLine(Offset(cx, plTop), Offset(cx, hemY), seamPaint);
    }
  }
}
