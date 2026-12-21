import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import '../flat_kit_core.dart';
import 'three_dart_spec.dart';

/// Hand-crafted **Batch S3 TailorTrix-exact 2D sleeve specs**:
///
/// - [BasicSleeveStyle.spaghettiStrap]: Crisp ultra-slender twin shoulder straps
///   with delicate antique-gold adjuster rings & stitched strap loops.
/// - [BasicSleeveStyle.oneShoulderDrape]: Asymmetric sweeping silk waterfall
///   drape cascading diagonally from a gathered shoulder knot (single-sided!).
class S3StrapDrapeSpec {
  const S3StrapDrapeSpec._();

  static const Color drapeTint = Color(0xFFDCE8F3);
  static const Color goldTrim = Color(0xFF9E741E);

  static bool handles(BasicSleeveStyle style) =>
      style == BasicSleeveStyle.spaghettiStrap ||
      style == BasicSleeveStyle.oneShoulderDrape;

  /// Pure-white TailorTrix picker card flat for S3.
  static void paintPairCard(Canvas canvas, Size size, BasicSleeveStyle style) {
    FlatKitPalette.paintCardBackground(canvas, size);
    final w = size.width;
    final h = size.height;
    final unit = math.min(w, h);
    final strokeScale = (unit / 100.0).clamp(0.75, 2.0);
    final cx = w * 0.5;
    final cy = h * 0.50;

    final ink = Paint()
      ..color = ThreeDartSpec.inkOuter
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.45 * strokeScale
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    final fine = Paint()
      ..color = ThreeDartSpec.inkFine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85 * strokeScale
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    final goldRing = Paint()
      ..color = goldTrim
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2 * strokeScale
      ..isAntiAlias = true;

    if (style == BasicSleeveStyle.spaghettiStrap) {
      for (final s in const [-1.0, 1.0]) {
        canvas.save();
        canvas.translate(cx + s * w * 0.20, cy);
        if (s < 0) canvas.scale(-1.0, 1.0);
        final top = -unit * 0.28;
        final bot = unit * 0.26;
        final sw = unit * 0.052;
        final strap = Path()
          ..moveTo(-sw * 0.5, top)
          ..lineTo(sw * 0.5, top)
          ..lineTo(sw * 0.65, bot)
          ..lineTo(-sw * 0.35, bot)
          ..close();
        canvas.drawPath(strap, Paint()..color = drapeTint.withValues(alpha: 0.58));
        canvas.drawPath(strap, ink);
        // Tiny gold adjuster slider ring near upper third
        final ry = top + (bot - top) * 0.34;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(sw * 0.05, ry), width: sw * 1.45, height: sw * 0.85),
            Radius.circular(1.2 * strokeScale),
          ),
          goldRing,
        );
        // Subtle anchor hem seam tick at bottom
        canvas.drawLine(Offset(-sw * 1.35, bot), Offset(sw * 1.65, bot), fine);
        canvas.restore();
      }
      return;
    }

    // --- ONE-SHOULDER DRAPE: single sculpted cascading waterfall flat ---
    canvas.save();
    canvas.translate(cx, cy - unit * 0.02);
    final knot = Offset(-unit * 0.16, -unit * 0.30);
    final drape = Path()
      ..moveTo(knot.dx - unit * 0.03, knot.dy)
      ..cubicTo(
        unit * 0.04,
        -unit * 0.32,
        unit * 0.28,
        -unit * 0.06,
        unit * 0.24,
        unit * 0.32,
      )
      ..quadraticBezierTo(unit * 0.12, unit * 0.36, unit * 0.04, unit * 0.24)
      ..cubicTo(
        -unit * 0.04,
        unit * 0.36,
        -unit * 0.18,
        unit * 0.34,
        -unit * 0.24,
        unit * 0.22,
      )
      ..cubicTo(
        -unit * 0.28,
        -unit * 0.02,
        -unit * 0.24,
        -unit * 0.22,
        knot.dx - unit * 0.03,
        knot.dy,
      )
      ..close();
    canvas.drawPath(drape, Paint()..color = drapeTint.withValues(alpha: 0.44));
    canvas.drawPath(drape, ink);

    // Silky internal waterfall fold curves sweeping from knot
    for (final (ctrlX, endX, endY) in const [
      (0.08, 0.12, 0.26),
      (-0.04, -0.02, 0.24),
      (-0.14, -0.14, 0.20),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(knot.dx + unit * 0.01, knot.dy + unit * 0.03)
          ..quadraticBezierTo(
            unit * ctrlX,
            unit * 0.02,
            unit * endX,
            unit * endY,
          ),
        fine..color = ThreeDartSpec.inkSeam,
      );
    }
    // Delicate antique-gold gather clasp band at shoulder knot
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: knot + Offset(unit * 0.01, unit * 0.01), width: unit * 0.10, height: unit * 0.045),
        Radius.circular(2 * strokeScale),
      ),
      Paint()..color = goldTrim,
    );
    canvas.restore();
  }

  /// Paints attached **Batch S3** strap / single waterfall drape onto [ThreeDartSpec].
  static void paintAttached(
    Canvas canvas,
    FlatBodiceBox b, {
    required double sign,
    required BasicSleeveStyle style,
    required double strokeScale,
    Color fillColor = FlatKitPalette.paper,
    bool isFront = true,
  }) {
    final h = b.height;
    final shX = b.cx + sign * h * (isFront ? 0.480 : 0.494);
    final shY = b.topY + h * (isFront ? 0.025 : 0.022);

    final ink = Paint()
      ..color = ThreeDartSpec.inkOuter
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.65 * strokeScale
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    final fine = Paint()
      ..color = ThreeDartSpec.inkSeam
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.95 * strokeScale
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    if (style == BasicSleeveStyle.spaghettiStrap) {
      // Crisp narrow spaghetti strap tab rising gently above shoulder line
      // with delicate antique-gold adjuster ring.
      final strapX = b.cx + sign * h * 0.345;
      final sw = h * 0.048;
      final strap = Path()
        ..moveTo(strapX - sw * 0.5, shY - h * 0.145)
        ..lineTo(strapX + sw * 0.5, shY - h * 0.145)
        ..lineTo(strapX + sw * 0.55, shY + h * 0.028)
        ..lineTo(strapX - sw * 0.55, shY + h * 0.028)
        ..close();
      canvas.drawPath(strap, FlatKitPalette.fill(fillColor));
      canvas.drawPath(strap, ink);
      canvas.drawCircle(
        Offset(strapX, shY - h * 0.06),
        math.max(1.8, h * 0.018),
        Paint()
          ..color = goldTrim
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2 * strokeScale
          ..isAntiAlias = true,
      );
      return;
    }

    // --- ONE-SHOULDER DRAPE: cascading single waterfall anchored at high shoulder ---
    final anchor = Offset(shX - sign * h * 0.02, shY + h * 0.01);
    final drape = Path()
      ..moveTo(anchor.dx, anchor.dy)
      ..cubicTo(
        shX + sign * h * 0.24,
        shY + h * 0.04,
        shX + sign * h * 0.50,
        shY + h * 0.42,
        shX + sign * h * 0.48,
        shY + h * 1.12,
      )
      ..quadraticBezierTo(
        shX + sign * h * 0.34,
        shY + h * 1.20,
        shX + sign * h * 0.26,
        shY + h * 1.00,
      )
      ..cubicTo(
        shX + sign * h * 0.18,
        shY + h * 1.14,
        shX + sign * h * 0.06,
        shY + h * 1.06,
        shX + sign * h * 0.02,
        shY + h * 0.86,
      )
      ..cubicTo(
        shX - sign * h * 0.01,
        shY + h * 0.52,
        shX - sign * h * 0.02,
        shY + h * 0.22,
        anchor.dx,
        anchor.dy,
      )
      ..close();

    canvas.drawPath(drape, FlatKitPalette.fill(fillColor));
    canvas.drawPath(drape, ink);

    // Sweeping vertical silk waterfall fold lines
    for (final (cxF, exF, eyF) in const [
      (0.32, 0.36, 1.04),
      (0.20, 0.22, 0.96),
      (0.09, 0.10, 0.84),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(anchor.dx + sign * h * 0.02, anchor.dy + h * 0.04)
          ..quadraticBezierTo(
            shX + sign * h * cxF,
            shY + h * 0.42,
            shX + sign * h * exF,
            shY + h * eyF,
          ),
        fine,
      );
    }
    // Delicate antique-gold gather clasp band at shoulder
    canvas.drawCircle(
      anchor + Offset(sign * h * 0.025, h * 0.025),
      math.max(2.1, h * 0.022),
      Paint()..color = goldTrim,
    );
  }
}
