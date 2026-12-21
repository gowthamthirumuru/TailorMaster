import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import '../flat_kit_core.dart';
import 'three_dart_spec.dart';

/// Hand-crafted **Batch S4 TailorTrix-exact 2D specs** for the **Puff Sleeve
/// Family** (`puff`, `elbowPuff`, `megaPuff`, `doublePuff`) — modeled directly
/// after TailorTrix's uploaded paired puff cards (`media_1797831763605_a399be63.jpg`
/// showing crisp gathered bubbles with soft organic fold lines & neat cuff bands!).
class S4PuffSleevesSpec {
  const S4PuffSleevesSpec._();

  static bool handles(BasicSleeveStyle style) =>
      style == BasicSleeveStyle.puff ||
      style == BasicSleeveStyle.elbowPuff ||
      style == BasicSleeveStyle.megaPuff ||
      style == BasicSleeveStyle.doublePuff;

  /// Pure-white TailorTrix paired sleeve card flat for all 4 Puff styles.
  static void paintPairCard(Canvas canvas, Size size, BasicSleeveStyle style) {
    FlatKitPalette.paintCardBackground(canvas, size);
    final w = size.width;
    final h = size.height;
    final unit = math.min(w, h);
    final strokeScale = (unit / 100.0).clamp(0.75, 2.0);
    final cx = w * 0.5;
    final cy = h * 0.50;

    final fill = FlatKitPalette.fill(FlatKitPalette.paper);
    final ink = Paint()
      ..color = ThreeDartSpec.inkOuter
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.42 * strokeScale
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    final fold = Paint()
      ..color = ThreeDartSpec.inkFine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85 * strokeScale
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    void drawGatherFolds(double ox, double y0, double y1, double hw, int count) {
      for (var i = 0; i < count; i++) {
        final t = count == 1 ? 0.0 : -1.0 + 2.0 * i / (count - 1);
        canvas.drawPath(
          Path()
            ..moveTo(ox + t * hw * 0.36, y0 + 2.5)
            ..quadraticBezierTo(
              ox + t * hw * 1.12,
              (y0 + y1) * 0.5,
              ox + t * hw * 0.42,
              y1 - 2.5,
            ),
          fold,
        );
      }
    }

    for (final s in const [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(cx + s * w * 0.215, cy);
      if (s < 0) canvas.scale(-1.0, 1.0);
      canvas.rotate(-0.18);

      if (style == BasicSleeveStyle.doublePuff) {
        // Exact TailorTrix Double Puff: twin stacked gathered bubbles + cinched bands
        final rW = unit * 0.22;
        final rH = unit * 0.20;
        for (final by in [-unit * 0.14, unit * 0.09]) {
          final bubble = Path()
            ..moveTo(-rW * 0.34, by - rH * 0.50)
            ..cubicTo(
              rW * 0.42,
              by - rH * 0.62,
              rW * 0.72,
              by - rH * 0.10,
              rW * 0.48,
              by + rH * 0.48,
            )
            ..lineTo(-rW * 0.36, by + rH * 0.48)
            ..cubicTo(
              -rW * 0.66,
              by + rH * 0.08,
              -rW * 0.64,
              by - rH * 0.36,
              -rW * 0.34,
              by - rH * 0.50,
            )
            ..close();
          canvas.drawPath(bubble, fill);
          drawGatherFolds(rW * 0.04, by - rH * 0.48, by + rH * 0.46, rW * 0.38, 4);
          canvas.drawPath(bubble, ink);
        }
        // Mid cinched band & crisp lower cuff band
        for (final (bandY, bandH) in [(-unit * 0.025, unit * 0.042), (unit * 0.21, unit * 0.052)]) {
          final band = RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(rW * 0.05, bandY), width: rW * 0.80, height: bandH),
            Radius.circular(1.4 * strokeScale),
          );
          canvas.drawRRect(band, fill);
          canvas.drawRRect(band, ink);
        }
      } else {
        final (bW, bH, bandH, lift, folds) = switch (style) {
          BasicSleeveStyle.megaPuff => (0.34, 0.42, 0.060, 0.12, 5),
          BasicSleeveStyle.elbowPuff => (0.28, 0.48, 0.065, 0.06, 4),
          _ => (0.26, 0.32, 0.056, 0.05, 4), // classic puff
        };
        final bw = unit * bW;
        final bh = unit * bH;
        final topY = -bh * 0.52 - unit * lift * 0.3;
        final botY = topY + bh;
        final puff = Path()
          ..moveTo(-bw * 0.30, topY + bh * 0.06)
          ..cubicTo(
            bw * 0.28,
            topY - bh * (0.22 + lift * 0.6), // soft sculpted puff loft
            bw * 0.72,
            topY + bh * 0.26,
            bw * 0.42,
            botY,
          )
          ..lineTo(-bw * 0.32, botY)
          ..cubicTo(
            -bw * 0.62,
            topY + bh * 0.72,
            -bw * 0.60,
            topY + bh * 0.18,
            -bw * 0.30,
            topY + bh * 0.06,
          )
          ..close();
        canvas.drawPath(puff, fill);
        drawGatherFolds(bw * 0.04, topY + bh * 0.03, botY, bw * 0.34, folds);
        canvas.drawPath(puff, ink);

        // Crisp cuff band
        final band = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(bw * 0.05, botY + unit * bandH * 0.46),
            width: bw * 0.74,
            height: unit * bandH,
          ),
          Radius.circular(1.4 * strokeScale),
        );
        canvas.drawRRect(band, fill);
        canvas.drawRRect(band, ink);
      }

      canvas.restore();
    }
  }

  /// Paints attached **Batch S4 Puff** sleeves onto [ThreeDartSpec]'s exact
  /// pixel-verified shoulder tip & armhole seam.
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
    final armX = b.cx + sign * h * (isFront ? 0.478 : 0.510);
    final armY = b.topY + h * (isFront ? 0.390 : 0.490);

    final fill = FlatKitPalette.fill(fillColor);
    final ink = Paint()
      ..color = ThreeDartSpec.inkOuter
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.72 * strokeScale
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    final fold = Paint()
      ..color = ThreeDartSpec.inkFine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.92 * strokeScale
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    void drawBand(Offset c0, Offset c1, double depthFrac) {
      final d = c1 - c0;
      // Perpendicular pointing strictly DOWNWARD/OUTWARD away from shoulder.
      final n = Offset(sign * d.dy, -sign * d.dx);
      final nLen = math.max(1.0, n.distance);
      final step = (n / nLen) * (h * depthFrac);
      final band = Path()
        ..moveTo(c0.dx, c0.dy)
        ..lineTo(c1.dx, c1.dy)
        ..lineTo(c1.dx + step.dx, c1.dy + step.dy)
        ..lineTo(c0.dx + step.dx, c0.dy + step.dy)
        ..close();
      canvas.drawPath(band, fill);
      canvas.drawPath(band, ink);
    }

    if (style == BasicSleeveStyle.doublePuff) {
      // Upper gathered puff bubble
      final mOut = Offset(shX + sign * h * 0.30, shY + h * 0.36);
      final mIn = Offset(armX + sign * h * 0.09, armY + h * 0.08);
      final top = Path()
        ..moveTo(shX - sign * 1.0, shY)
        ..cubicTo(
          shX + sign * h * 0.28,
          shY - h * 0.06,
          shX + sign * h * 0.44,
          shY + h * 0.16,
          mOut.dx,
          mOut.dy,
        )
        ..lineTo(mIn.dx, mIn.dy)
        ..lineTo(armX, armY)
        ..close();
      canvas.drawPath(top, fill);
      for (var i = 0; i < 4; i++) {
        final t = 0.20 + i * 0.20;
        final sPt = Offset.lerp(Offset(shX, shY), Offset(armX, armY), t * 0.55)!;
        final ePt = Offset.lerp(mOut, mIn, t)!;
        canvas.drawPath(
          Path()
            ..moveTo(sPt.dx, sPt.dy + 2)
            ..quadraticBezierTo(
              (sPt.dx + ePt.dx) * 0.5 + sign * h * 0.055 * (1 - t),
              (sPt.dy + ePt.dy) * 0.5,
              ePt.dx,
              ePt.dy - 2,
            ),
          fold,
        );
      }
      canvas.drawPath(top, ink);
      drawBand(mOut, mIn, 0.048);

      // Lower gathered puff bubble + cuff band (use exact same downward normal as drawBand!)
      final mVec = mIn - mOut;
      final n1 = Offset(sign * mVec.dy, -sign * mVec.dx);
      final n1u = n1 / math.max(1.0, n1.distance);
      final bTopOut = mOut + n1u * (h * 0.048);
      final bTopIn = mIn + n1u * (h * 0.048);
      final eOut = bTopOut + Offset(sign * h * 0.13, h * 0.30);
      final eIn = bTopIn + Offset(sign * h * 0.08, h * 0.31);
      final bot = Path()
        ..moveTo(bTopOut.dx, bTopOut.dy)
        ..cubicTo(
          bTopOut.dx + sign * h * 0.22,
          bTopOut.dy + h * 0.04,
          eOut.dx + sign * h * 0.16,
          eOut.dy - h * 0.05,
          eOut.dx,
          eOut.dy,
        )
        ..lineTo(eIn.dx, eIn.dy)
        ..cubicTo(
          bTopIn.dx - sign * h * 0.08,
          bTopIn.dy + h * 0.22,
          bTopIn.dx - sign * h * 0.08,
          bTopIn.dy + h * 0.06,
          bTopIn.dx,
          bTopIn.dy,
        )
        ..close();
      canvas.drawPath(bot, fill);
      for (var i = 0; i < 4; i++) {
        final t = 0.20 + i * 0.20;
        final sPt = Offset.lerp(bTopOut, bTopIn, t)!;
        final ePt = Offset.lerp(eOut, eIn, t)!;
        canvas.drawPath(
          Path()
            ..moveTo(sPt.dx, sPt.dy + 2)
            ..quadraticBezierTo(
              (sPt.dx + ePt.dx) * 0.5 + sign * h * 0.045 * (0.5 - t),
              (sPt.dy + ePt.dy) * 0.5,
              ePt.dx,
              ePt.dy - 2,
            ),
          fold,
        );
      }
      canvas.drawPath(bot, ink);
      drawBand(eOut, eIn, 0.058);
      return;
    }

    // --- PUFF / ELBOW PUFF / MEGA PUFF ---
    final (liftY, flareX, reachX, reachY, bandDepth, foldCount) = switch (style) {
      BasicSleeveStyle.megaPuff => (0.145, 0.46, 0.34, 0.50, 0.068, 5),
      BasicSleeveStyle.elbowPuff => (0.090, 0.40, 0.44, 0.72, 0.066, 4),
      _ => (0.065, 0.34, 0.30, 0.44, 0.058, 4), // classic puff
    };

    final pOuter = Offset(shX + sign * h * reachX, shY + h * reachY);
    final pInner = Offset(pOuter.dx - sign * h * 0.21, pOuter.dy + h * 0.13);

    final puff = Path()
      ..moveTo(shX - sign * 1.2, shY)
      ..cubicTo(
        shX + sign * h * flareX * 0.60,
        shY - h * liftY, // high sculpted puff crown loft
        shX + sign * h * flareX * 1.18,
        shY + h * reachY * 0.48,
        pOuter.dx,
        pOuter.dy,
      )
      ..lineTo(pInner.dx, pInner.dy)
      ..lineTo(armX, armY)
      ..close();

    canvas.drawPath(puff, fill);

    // Delicate sweeping vertical gather fold lines curving around puff volume
    for (var i = 0; i < foldCount; i++) {
      final t = (i + 1) / (foldCount + 1);
      final sPt = Offset(
        shX + sign * h * (0.02 + t * 0.04),
        shY + h * (0.02 + t * 0.12),
      );
      final ePt = Offset.lerp(pOuter, pInner, t)!;
      final swell = (1.0 - t) * h * flareX * 0.34;
      canvas.drawPath(
        Path()
          ..moveTo(sPt.dx, sPt.dy)
          ..quadraticBezierTo(
            (sPt.dx + ePt.dx) * 0.5 + sign * swell,
            (sPt.dy + ePt.dy) * 0.5 - h * liftY * (1 - t) * 0.35,
            ePt.dx,
            ePt.dy,
          ),
        fold,
      );
    }

    canvas.drawPath(puff, ink);
    drawBand(pOuter, pInner, bandDepth);
  }
}
