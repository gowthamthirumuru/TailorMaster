import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import '../../../core/theme/tokens.dart';

/// Compact dynamic ruler bar showing inch/cm ticks synced to canvas zoom/pan.
class RulerBar extends StatelessWidget {
  const RulerBar({
    super.key,
    required this.axis,
    required this.unit,
    required this.pixelsPerMm,
    required this.originOffsetPx,
    required this.worldLengthMm,
  });

  final Axis axis;
  final DisplayUnit unit;
  final double pixelsPerMm;
  final double originOffsetPx;
  final double worldLengthMm;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    return Container(
      width: axis == Axis.vertical ? 28 : double.infinity,
      height: axis == Axis.horizontal ? 24 : double.infinity,
      color: c.surfaceMuted,
      child: CustomPaint(
        painter: _RulerPainter(
          axis: axis,
          unit: unit,
          pixelsPerMm: pixelsPerMm,
          originOffsetPx: originOffsetPx,
          tickColor: c.inkMuted,
        ),
      ),
    );
  }
}

class _RulerPainter extends CustomPainter {
  const _RulerPainter({
    required this.axis,
    required this.unit,
    required this.pixelsPerMm,
    required this.originOffsetPx,
    required this.tickColor,
  });

  final Axis axis;
  final DisplayUnit unit;
  final double pixelsPerMm;
  final double originOffsetPx;
  final Color tickColor;

  @override
  void paint(Canvas canvas, Size size) {
    final stepMm = unit == DisplayUnit.inches ? inchToMm(1.0) : 10.0;
    final stepPx = stepMm * pixelsPerMm;
    if (stepPx <= 4) return;

    final majorStride = stepPx < 12 ? 10 : (stepPx < 24 ? 5 : 2);
    final paint = Paint()
      ..color = tickColor
      ..strokeWidth = 0.8;

    final span = axis == Axis.horizontal ? size.width : size.height;
    final firstIdx = ((-originOffsetPx) / stepPx).floor() - 1;
    final lastIdx = ((span - originOffsetPx) / stepPx).ceil() + 1;

    for (var i = firstIdx; i <= lastIdx; i++) {
      final pos = originOffsetPx + i * stepPx;
      if (pos < -10 || pos > span + 10) continue;
      final isMajor = i % majorStride == 0;
      if (axis == Axis.horizontal) {
        final tickH = isMajor ? 10.0 : 5.0;
        canvas.drawLine(
          Offset(pos, size.height - tickH),
          Offset(pos, size.height),
          paint,
        );
        if (isMajor) {
          final tp = TextPainter(
            text: TextSpan(
              text: '$i',
              style: TextStyle(
                color: tickColor,
                fontSize: 9.5,
                fontFamily: 'JetBrainsMono',
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout();
          tp.paint(canvas, Offset(pos + 2, 2));
        }
      } else {
        final tickW = isMajor ? 9.0 : 4.0;
        canvas.drawLine(
          Offset(size.width - tickW, pos),
          Offset(size.width, pos),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RulerPainter old) =>
      old.axis != axis ||
      old.unit != unit ||
      old.pixelsPerMm != pixelsPerMm ||
      old.originOffsetPx != originOffsetPx ||
      old.tickColor != tickColor;
}
