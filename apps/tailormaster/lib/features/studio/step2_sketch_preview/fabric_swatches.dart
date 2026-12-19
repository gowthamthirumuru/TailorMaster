import 'package:flutter/material.dart';

/// Built-in procedural Indian textile swatch definitions rendered crisply at
/// any resolution with zero external image bloat.
enum FabricSwatchId {
  kanjeevaramCheck(
    label: 'Zari Check',
    baseColor: Color(0xFF7B1E2E),
    accentColor: Color(0xFFD4AF37),
  ),
  ikatIndigo(
    label: 'Indigo Ikat',
    baseColor: Color(0xFF1E3A5F),
    accentColor: Color(0xFFE5C97B),
  ),
  emeraldBrocade(
    label: 'Emerald Brocade',
    baseColor: Color(0xFF115E59),
    accentColor: Color(0xFFF3D58D),
  ),
  banarasiDot(
    label: 'Banarasi Buti',
    baseColor: Color(0xFF4C1D95),
    accentColor: Color(0xFFFBBF24),
  ),
  roseStripe(
    label: 'Silk Stripe',
    baseColor: Color(0xFF9D174D),
    accentColor: Color(0xFFFCE7F3),
  ),
  ivoryGold(
    label: 'Tissue Gold',
    baseColor: Color(0xFFF3ECE0),
    accentColor: Color(0xFFC89B3C),
  );

  const FabricSwatchId({
    required this.label,
    required this.baseColor,
    required this.accentColor,
  });

  final String label;
  final Color baseColor;
  final Color accentColor;

  static FabricSwatchId? byName(String? name) {
    if (name == null) return null;
    for (final s in values) {
      if (s.name == name) return s;
    }
    return null;
  }
}

/// Draws a procedural textile pattern inside the currently clipped [rect].
void paintFabricSwatch(
  Canvas canvas,
  Rect rect,
  FabricSwatchId swatch, {
  double scale = 1.0,
}) {
  canvas.drawRect(rect, Paint()..color = swatch.baseColor);
  final step = (18.0 * scale).clamp(8.0, 48.0);
  final accent = Paint()
    ..color = swatch.accentColor.withValues(alpha: 0.72)
    ..style = PaintingStyle.stroke
    ..strokeWidth = (1.4 * scale).clamp(0.8, 3.0);
  final fillAccent = Paint()
    ..color = swatch.accentColor.withValues(alpha: 0.80);

  switch (swatch) {
    case FabricSwatchId.kanjeevaramCheck:
      for (var x = rect.left; x <= rect.right; x += step) {
        canvas.drawLine(Offset(x, rect.top), Offset(x, rect.bottom), accent);
      }
      for (var y = rect.top; y <= rect.bottom; y += step) {
        canvas.drawLine(Offset(rect.left, y), Offset(rect.right, y), accent);
      }
    case FabricSwatchId.ikatIndigo:
      for (var y = rect.top; y <= rect.bottom + step; y += step) {
        for (var x = rect.left; x <= rect.right + step; x += step) {
          final d = Path()
            ..moveTo(x, y - step * 0.36)
            ..lineTo(x + step * 0.28, y)
            ..lineTo(x, y + step * 0.36)
            ..lineTo(x - step * 0.28, y)
            ..close();
          canvas.drawPath(d, accent);
        }
      }
    case FabricSwatchId.emeraldBrocade:
      for (var y = rect.top; y <= rect.bottom + step; y += step) {
        final offset = (((y - rect.top) ~/ step).isOdd) ? step * 0.5 : 0.0;
        for (var x = rect.left; x <= rect.right + step; x += step) {
          canvas.drawCircle(Offset(x + offset, y), step * 0.16, accent);
          canvas.drawCircle(Offset(x + offset, y), step * 0.06, fillAccent);
        }
      }
    case FabricSwatchId.banarasiDot:
      for (var y = rect.top; y <= rect.bottom + step; y += step) {
        final offset = (((y - rect.top) ~/ step).isOdd) ? step * 0.5 : 0.0;
        for (var x = rect.left; x <= rect.right + step; x += step) {
          canvas.drawCircle(Offset(x + offset, y), step * 0.12, fillAccent);
        }
      }
    case FabricSwatchId.roseStripe:
      for (var x = rect.left; x <= rect.right; x += step * 0.65) {
        canvas.drawLine(
          Offset(x, rect.top),
          Offset(x, rect.bottom),
          accent..strokeWidth = (2.0 * scale).clamp(1.0, 4.0),
        );
      }
    case FabricSwatchId.ivoryGold:
      for (
        var y = rect.top - rect.width;
        y <= rect.bottom + rect.width;
        y += step
      ) {
        canvas.drawLine(
          Offset(rect.left, y),
          Offset(rect.right, y + rect.width * 0.65),
          accent,
        );
      }
  }
}
