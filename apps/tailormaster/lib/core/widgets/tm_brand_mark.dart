import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Minimalist TailorMaster brand emblem combining a French curve arc and
/// gold bust-apex diamond crosshair.
class TmBrandMark extends StatelessWidget {
  const TmBrandMark({super.key, this.size = 36, this.inverted = false});

  final double size;
  final bool inverted;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    final bg = inverted ? Colors.white.withValues(alpha: 0.14) : c.primary;
    const stroke = Colors.white;
    final accent = c.accent;

    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(size * 0.24),
        ),
        child: CustomPaint(
          painter: _BrandMarkPainter(stroke: stroke, accent: accent),
        ),
      ),
    );
  }
}

class _BrandMarkPainter extends CustomPainter {
  const _BrandMarkPainter({required this.stroke, required this.accent});

  final Color stroke;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final curvePaint = Paint()
      ..color = stroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.085
      ..strokeCap = StrokeCap.round;

    // Stylized French curve / bodice neckline arc.
    final path = Path()
      ..moveTo(w * 0.22, h * 0.72)
      ..cubicTo(w * 0.24, h * 0.24, w * 0.70, h * 0.22, w * 0.78, h * 0.44);
    canvas.drawPath(path, curvePaint);

    // Subtle horizontal rule (tailor's square).
    canvas.drawLine(
      Offset(w * 0.22, h * 0.72),
      Offset(w * 0.76, h * 0.72),
      curvePaint..strokeWidth = w * 0.065,
    );

    // Gold apex diamond crosshair.
    final cx = w * 0.56;
    final cy = h * 0.50;
    final r = w * 0.11;
    final diamond = Path()
      ..moveTo(cx, cy - r)
      ..lineTo(cx + r, cy)
      ..lineTo(cx, cy + r)
      ..lineTo(cx - r, cy)
      ..close();
    canvas.drawPath(diamond, Paint()..color = accent);
  }

  @override
  bool shouldRepaint(covariant _BrandMarkPainter oldDelegate) =>
      oldDelegate.stroke != stroke || oldDelegate.accent != accent;
}
