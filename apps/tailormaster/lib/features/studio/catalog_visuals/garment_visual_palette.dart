import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Shared studio-lit silk, skin, shadow, and antique-gold zari palette used by
/// all 195 realistic garment preview painters (Phase 2).
class GarmentVisualPalette {
  const GarmentVisualPalette._();

  static const Color bgStudioTop = Color(0xFFFAF8F5);
  static const Color bgStudioBot = Color(0xFFEDE7DE);

  // Warm mannequin skin tones so necklines & back cutouts pop clearly.
  static const Color skinLight = Color(0xFFF3D2BA);
  static const Color skinMid = Color(0xFFE1B497);
  static const Color skinShadow = Color(0xFFC99474);

  // Default royal silk blouse tone (can be overridden by selected fabric color).
  static const Color silkDefaultLight = Color(0xFF2F5380);
  static const Color silkDefaultMid = Color(0xFF1E3A5F);
  static const Color silkDefaultDeep = Color(0xFF12233B);

  // Rich contrasting brocade / patch / accent silk tone.
  static const Color contrastLight = Color(0xFFB54153);
  static const Color contrastMid = Color(0xFF8C2435);
  static const Color contrastDeep = Color(0xFF5D1320);

  // Antique gold zari / piping / maggam embroidery / latkan hardware.
  static const Color goldBright = Color(0xFFE8C872);
  static const Color goldMid = Color(0xFFC59B38);
  static const Color goldDark = Color(0xFF8B691E);

  /// Soft studio backdrop behind every card illustration.
  static void paintStudioBackdrop(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(10)),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [bgStudioTop, bgStudioBot],
        ).createShader(rect),
    );
  }

  /// Shaded silk gradient derived from an optional [baseColor].
  static Shader silkShader(Rect bounds, {Color? baseColor}) {
    final mid = baseColor ?? silkDefaultMid;
    final hsl = HSLColor.fromColor(mid);
    final light = hsl
        .withLightness((hsl.lightness + 0.14).clamp(0.0, 0.92))
        .toColor();
    final deep = hsl
        .withLightness((hsl.lightness - 0.13).clamp(0.04, 0.85))
        .toColor();
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [light, mid, deep],
      stops: const [0.0, 0.52, 1.0],
    ).createShader(bounds);
  }

  /// Shaded contrast brocade gradient for patches, yokes, and belts.
  static Shader contrastShader(Rect bounds) => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [contrastLight, contrastMid, contrastDeep],
  ).createShader(bounds);

  /// Warm mannequin skin gradient giving instant figure depth.
  static Shader skinShader(Rect bounds) => const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [skinLight, skinMid, skinShadow],
  ).createShader(bounds);

  /// Subtle bust/torso highlight dome simulating directional studio light.
  static void paintBustHighlights(
    Canvas canvas, {
    required double cx,
    required double bustY,
    required double spreadX,
    required double radius,
  }) {
    for (final sign in const [-1.0, 1.0]) {
      final center = Offset(cx + sign * spreadX, bustY);
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(alpha: 0.22),
              Colors.white.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
      // Soft under-bust shadow crescent
      final shPath = Path()
        ..moveTo(center.dx - radius * 0.72, center.dy + radius * 0.55)
        ..quadraticBezierTo(
          center.dx,
          center.dy + radius * 0.98,
          center.dx + radius * 0.72,
          center.dy + radius * 0.55,
        );
      canvas.drawPath(
        shPath,
        Paint()
          ..color = Colors.black.withValues(alpha: 0.22)
          ..style = PaintingStyle.stroke
          ..strokeWidth = (radius * 0.16).clamp(1.2, 3.0)
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
      );
    }
  }

  /// Soft gather/pleat fold shading along a curved vertical sleeve region.
  static void paintFoldLines(
    Canvas canvas,
    Rect area, {
    int count = 5,
    double alpha = 0.28,
  }) {
    for (var i = 0; i < count; i++) {
      final t = count == 1 ? 0.5 : (i + 0.5) / count;
      final x = area.left + area.width * t;
      final bow = (t - 0.5) * area.width * 0.18;
      final p = Path()
        ..moveTo(x - bow * 0.3, area.top)
        ..quadraticBezierTo(x + bow, area.center.dy, x - bow * 0.3, area.bottom);
      canvas.drawPath(
        p,
        Paint()
          ..color = Colors.black.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawPath(
        p.shift(const Offset(1.1, 0)),
        Paint()
          ..color = Colors.white.withValues(alpha: alpha * 0.65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  /// Draws translucent diagonal cross-hatch mesh representing sheer bridal net.
  static void paintSheerMesh(Canvas canvas, Path clipPath, Rect bounds) {
    canvas.save();
    canvas.clipPath(clipPath);
    canvas.drawRect(
      bounds,
      Paint()..color = skinMid.withValues(alpha: 0.55),
    );
    final p = Paint()
      ..color = Colors.white.withValues(alpha: 0.38)
      ..strokeWidth = 0.7;
    const step = 6.0;
    for (var d = -bounds.height; d < bounds.width + bounds.height; d += step) {
      canvas.drawLine(
        Offset(bounds.left + d, bounds.top),
        Offset(bounds.left + d + bounds.height, bounds.bottom),
        p,
      );
      canvas.drawLine(
        Offset(bounds.left + d, bounds.bottom),
        Offset(bounds.left + d + bounds.height, bounds.top),
        p,
      );
    }
    canvas.restore();
  }

  /// Draws crisp antique-gold zari border trim line.
  static Paint goldTrim({double width = 1.6}) => Paint()
    ..color = goldBright
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  /// Draws a fine garment stitch seam line.
  static Paint seamLine({double alpha = 0.68, double width = 1.1, Color? color}) =>
      Paint()
        ..color = (color ?? Colors.white).withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

  /// Draws dark outer tailoring edge contour.
  static Paint outline({double width = 1.4}) => Paint()
    ..color = const Color(0xFF0E1D31)
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;

  /// Draws a delicate bead/potli button sphere with specular glint.
  static void drawPotliButton(Canvas canvas, Offset center, double radius) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.35),
          colors: const [goldBright, goldMid, goldDark],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  /// Draws hanging dori cords and ornate bell latkan tassels.
  static void drawLatkanTassel(Canvas canvas, Offset anchor, double scale) {
    final len = 10 * scale;
    final tip = anchor + Offset(0, len);
    canvas.drawLine(anchor, tip, goldTrim(width: 1.2 * scale));
    final bell = Path()
      ..moveTo(tip.dx, tip.dy - 1 * scale)
      ..lineTo(tip.dx - 3.6 * scale, tip.dy + 5.5 * scale)
      ..quadraticBezierTo(
        tip.dx,
        tip.dy + 7.2 * scale,
        tip.dx + 3.6 * scale,
        tip.dy + 5.5 * scale,
      )
      ..close();
    canvas.drawPath(bell, Paint()..color = goldMid);
    canvas.drawPath(bell, outline(width: 0.7));
    drawPotliButton(canvas, tip + Offset(0, 5.8 * scale), 1.4 * scale);
  }

  /// Draws subtle repeating diagonal silk/bias grain hatching lines.
  static void paintBiasHatching(Canvas canvas, Path clipPath, Rect bounds) {
    canvas.save();
    canvas.clipPath(clipPath);
    final p = Paint()
      ..color = goldBright.withValues(alpha: 0.24)
      ..strokeWidth = 0.85;
    for (var x = bounds.left - bounds.height; x < bounds.right; x += 8.5) {
      canvas.drawLine(
        Offset(x, bounds.bottom),
        Offset(x + bounds.height, bounds.top),
        p,
      );
    }
    canvas.restore();
  }

  /// Helper building a soft oval closed path.
  static Path ovalPath(double cx, double cy, double rx, double ry) =>
      Path()..addOval(Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2));

  /// Helper building a star/mandala polygon path.
  static Path starPath(double cx, double cy, double rOut, double rIn, int pts) {
    final path = Path();
    for (var i = 0; i < pts * 2; i++) {
      final a = math.pi * i / pts - math.pi / 2;
      final r = i.isEven ? rOut : rIn;
      final pt = Offset(cx + r * math.cos(a), cy + r * math.sin(a));
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    return path..close();
  }
}
