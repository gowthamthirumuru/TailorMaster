import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import '../flat_kit_core.dart';
import 'three_dart_spec.dart';

/// Hand-crafted **Batch B1 2D technical flats** built directly on the `B0`
/// [ThreeDartSpec] hourglass cubic-Bezier grammar so `3-Dart`, `4-Dart`,
/// `Cross-Cut 3-Dart (45° Bias)`, and `Straight-Cut 4-Dart` share identical
/// TailorTrix-grade line hierarchy, shoulders & bust shaping while staying
/// unmistakably distinct on cards and `LIVE BLOUSE`:
///
/// - [BlouseFamily.fourDart]: 3 darts + bold tapered **4th Side-Seam Dart**
///   pointing from the side bust seam into the apex with subtle fold shadow.
/// - [BlouseFamily.crossCutThreeDart]: 3 darts + crisp **45° bias grain lines**
///   & double-headed diagonal arrow.
/// - [BlouseFamily.straightCutFourDart]: 4 darts + crisp **vertical straight-
///   grain weave ticks** & vertical arrow cue contrasting against Cross-Cut.
class B1DartedFamilySpec {
  const B1DartedFamilySpec._();

  static bool handles(BlouseFamily family) =>
      family == BlouseFamily.fourDart ||
      family == BlouseFamily.crossCutThreeDart ||
      family == BlouseFamily.straightCutFourDart;

  /// Paints family-specific internal construction inside the clipped hourglass
  /// [ThreeDartSpec] bodice path.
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
    // 1. Subtle grain weave background cues BEFORE structural seams (front only)
    if (isFront && family == BlouseFamily.crossCutThreeDart) {
      _paintDiagonalBiasWeave(canvas, b, strokeScale);
    } else if (isFront && family == BlouseFamily.straightCutFourDart) {
      _paintVerticalStraightWeave(canvas, b, strokeScale);
    }

    // 2. Shared gold-standard B0 3-Dart hourglass construction + micro-shading
    ThreeDartSpec.paintConstruction(
      canvas,
      b,
      opening: opening,
      hasPatti: hasPatti,
      isFront: isFront,
      strokeScale: strokeScale,
      neckStyle: neckStyle,
      collarStyle: collarStyle,
    );

    if (!isFront) return;

    // 3. Family-defining feature overlays (razor clear even at small card size!)
    if (family == BlouseFamily.fourDart ||
        family == BlouseFamily.straightCutFourDart) {
      _paintFourthSideDart(canvas, b, strokeScale);
    }
    if (family == BlouseFamily.crossCutThreeDart) {
      _paintBiasArrowBadge(canvas, b, strokeScale);
    } else if (family == BlouseFamily.straightCutFourDart) {
      _paintStraightArrowBadge(canvas, b, strokeScale);
    }
  }

  /// Crisp tapered **4th Side-Seam Dart** anchored along the lower bust side
  /// seam angled cleanly toward the bust apex (with warm slate fold wedge).
  static void _paintFourthSideDart(
    Canvas canvas,
    FlatBodiceBox b,
    double strokeScale,
  ) {
    final cx = b.cx;
    final h = b.height;

    final seamPaint = Paint()
      ..color = const Color(0xFF9C5B1A) // Subtle warm amber tailor-chalk dart accent!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.35 * strokeScale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;
    final wedgePaint = Paint()
      ..color = const Color(0xFFE5A952).withValues(alpha: 0.24)
      ..style = PaintingStyle.fill;

    for (final s in const [-1.0, 1.0]) {
      final tip = Offset(cx + s * h * 0.295, b.topY + h * 0.605);
      final baseTop = Offset(cx + s * h * 0.494, b.topY + h * 0.560);
      final baseBot = Offset(cx + s * h * 0.482, b.topY + h * 0.650);

      final wedge = Path()
        ..moveTo(baseTop.dx, baseTop.dy)
        ..lineTo(tip.dx, tip.dy)
        ..lineTo(baseBot.dx, baseBot.dy)
        ..close();
      canvas.drawPath(wedge, wedgePaint);
      canvas.drawPath(wedge, seamPaint);
    }
  }

  /// Delicate 45° diagonal dashed lines across front bodice signaling Bias Cut.
  static void _paintDiagonalBiasWeave(
    Canvas canvas,
    FlatBodiceBox b,
    double strokeScale,
  ) {
    final p = Paint()
      ..color = const Color(0xFF3A6A9B).withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85 * strokeScale
      ..strokeCap = StrokeCap.round;

    final left = b.cx - b.chestW * 1.25;
    final right = b.cx + b.chestW * 1.25;
    final top = b.topY - 6;
    final bot = b.hemY + 6;
    final step = math.max(5.5, b.height * 0.14);

    for (var x = left - b.height; x < right + b.height; x += step) {
      canvas.drawLine(Offset(x, bot), Offset(x + b.height, top), p);
    }
  }

  /// Subtle vertical straight-grain weave ticks distinguishing Straight-Cut
  /// cleanly from Cross-Cut 45° bias.
  static void _paintVerticalStraightWeave(
    Canvas canvas,
    FlatBodiceBox b,
    double strokeScale,
  ) {
    final p = Paint()
      ..color = const Color(0xFF2D5D4B).withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.80 * strokeScale
      ..strokeCap = StrokeCap.round;

    final step = math.max(5.5, b.waistW * 0.34);
    for (var dx = -b.chestW; dx <= b.chestW; dx += step) {
      canvas.drawLine(
        Offset(b.cx + dx, b.topY + 4),
        Offset(b.cx + dx, b.hemY - 4),
        p,
      );
    }
  }

  /// Crisp small **45° bias double-arrow** on lower Cross-Patti / waist band.
  static void _paintBiasArrowBadge(
    Canvas canvas,
    FlatBodiceBox b,
    double strokeScale,
  ) {
    final center = Offset(b.cx + b.height * 0.21, (b.pattiY + b.hemY) * 0.5 + 1);
    final len = b.waistW * 0.34;
    final a = Offset(center.dx - len, center.dy + len * 0.65);
    final c = Offset(center.dx + len, center.dy - len * 0.65);
    final paint = Paint()
      ..color = const Color(0xFF1F4E79)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25 * strokeScale
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(a, c, paint);
    final dir = (c - a) / math.max(1.0, (c - a).distance);
    final perp = Offset(-dir.dy, dir.dx);
    for (final (tip, s) in [(c, -1.0), (a, 1.0)]) {
      canvas.drawLine(tip, tip + dir * (s * 3.0 * strokeScale) + perp * (2.2 * strokeScale), paint);
      canvas.drawLine(tip, tip + dir * (s * 3.0 * strokeScale) - perp * (2.2 * strokeScale), paint);
    }
  }

  /// Crisp small **vertical straight-grain double-arrow** on lower waist band.
  static void _paintStraightArrowBadge(
    Canvas canvas,
    FlatBodiceBox b,
    double strokeScale,
  ) {
    final cx = b.cx + b.waistW * 0.46;
    final top = b.pattiY + b.height * 0.04;
    final bot = b.hemY - b.height * 0.04;
    final paint = Paint()
      ..color = const Color(0xFF1B5E4B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25 * strokeScale
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx, top), Offset(cx, bot), paint);
    canvas.drawLine(Offset(cx, top), Offset(cx - 2.4 * strokeScale, top + 2.8 * strokeScale), paint);
    canvas.drawLine(Offset(cx, top), Offset(cx + 2.4 * strokeScale, top + 2.8 * strokeScale), paint);
    canvas.drawLine(Offset(cx, bot), Offset(cx - 2.4 * strokeScale, bot - 2.8 * strokeScale), paint);
    canvas.drawLine(Offset(cx, bot), Offset(cx + 2.4 * strokeScale, bot - 2.8 * strokeScale), paint);
  }
}
