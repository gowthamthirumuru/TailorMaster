import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import '../../../core/theme/tokens.dart';

/// Dedicated progressive CAD painter exclusively for the **Blueprint Marking Guide**.
///
/// Renders one piece cleanly without title/shading clutter:
/// - Subtle 1" / 1 cm construction grid
/// - Master Box (`A, B, C, D` corner badges outside the perimeter)
/// - Optional ghost preview of the finished cut contour & stitch line
/// - Completed steps (`completedSoFar`) in calm slate gray
/// - Current step hero layer: bold lines, dimension arrows w/ pill badges,
///   numbered curve plot dots (`1..N` / `F1..B3`), sharp-corner diamonds,
///   perpendicular ruler leader lines, true 45° corner diagonal, dart stop `X`,
///   exact `FoldEdge` ribbon, and notch snips.
class MarkingDiagramPainter extends CustomPainter {
  const MarkingDiagramPainter({
    required this.piece,
    required this.piecePlan,
    required this.step,
    required this.unit,
    this.useFractions = false,
    this.checkedDotIds = const {},
    this.showPreviewOutline = false,
    this.showStitchLine = false,
    this.accentColor = const Color(0xFFB45309),
  });

  final PatternPiece piece;
  final PieceMarkingPlan piecePlan;
  final MarkingStep step;
  final DisplayUnit unit;
  final bool useFractions;
  final Set<String> checkedDotIds;
  final bool showPreviewOutline;
  final bool showStitchLine;
  final Color accentColor;

  static const Color _completedColor = Color(0xFF64748B);
  static const Color _curvePrimary = Color(
    0xFF059669,
  ); // Emerald (Neck/Arm/Front Cap)
  static const Color _curveAlt = Color(0xFF0284C7); // Sky/Blue (Back Cap)
  static const Color _diagColor = Color(0xFFDB2777); // Magenta 45° diagonal
  static const Color _dartColor = Color(0xFFC2410C); // Burnt orange darts
  static const Color _foldColor = Color(0xFFDC2626); // Red fold edge
  static const Color _refColor = Color(0xFF94A3B8);

  ({double scale, double originX, double originY, BoundingBox box})
  computeViewport(Size size) {
    final padMm = math.max(
      52.0,
      math.max(piecePlan.masterBox.width, piecePlan.masterBox.height) * 0.14,
    );
    final padded = piecePlan.masterBox.expand(padMm);
    final sx = size.width / math.max(1.0, padded.width);
    final sy = size.height / math.max(1.0, padded.height);
    final scale = math.min(sx, sy);
    final drawnW = padded.width * scale;
    final drawnH = padded.height * scale;
    final offsetX = (size.width - drawnW) * 0.5;
    final offsetY = (size.height - drawnH) * 0.5;
    return (
      scale: scale,
      originX: offsetX - padded.minX * scale,
      originY: offsetY + padded.maxY * scale,
      box: padded,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    if (size.width <= 10 || size.height <= 10) return;

    final vp = computeViewport(size);
    Offset toScreen(Vec2 p) =>
        Offset(vp.originX + p.x * vp.scale, vp.originY - p.y * vp.scale);

    // 1. Subtle 1" / 1 cm grid
    _paintGrid(canvas, vp.box, toScreen);

    // 2. Master Box dashed frame + external A, B, C, D corner badges
    final box = piecePlan.masterBox;
    final boxRect = Rect.fromPoints(
      toScreen(Vec2(box.minX, box.maxY)),
      toScreen(Vec2(box.maxX, box.minY)),
    );
    _drawDashedPath(
      canvas,
      Path()..addRect(boxRect),
      Paint()
        ..color = _refColor.withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
      dash: 5,
      gap: 4,
    );

    // 3. Optional finished shape preview outline
    if (showPreviewOutline) {
      canvas.drawPath(
        _buildPath(piece.cutContour, toScreen),
        Paint()
          ..color = const Color(0xFF0F172A).withValues(alpha: 0.16)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }

    // 4. Optional stitch line reference overlay
    if (showStitchLine && piece.stitchContour != null) {
      _drawDashedPath(
        canvas,
        _buildPath(piece.stitchContour!, toScreen),
        Paint()
          ..color = TmCadColors.stitchLine.withValues(alpha: 0.65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.25,
        dash: 5,
        gap: 3.5,
      );
    }

    // 5. Progressive build-up: previously completed steps in calm slate gray
    for (final p in step.completedSoFar) {
      _paintPrimitive(canvas, p, toScreen, isCompletedLayer: true);
    }

    // 6. Curve ruler leader lines (drawn underneath current curve & dots)
    for (final dot in step.curvePoints) {
      final dotColor = dot.isSecondary ? _curveAlt : _curvePrimary;
      final a = toScreen(dot.leaderStart);
      final b = toScreen(dot.leaderEnd);
      if ((b - a).distance > 3.0) {
        _drawDashedPath(
          canvas,
          Path()
            ..moveTo(a.dx, a.dy)
            ..lineTo(b.dx, b.dy),
          Paint()
            ..color = dotColor.withValues(alpha: 0.52)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
          dash: 3.5,
          gap: 3.0,
        );
      }
    }

    // 7. Current step bold hero primitives
    final dimLabelsToPaint = <({Offset pos, String text, Color color})>[];
    for (final p in step.primitives) {
      _paintPrimitive(
        canvas,
        p,
        toScreen,
        isCompletedLayer: false,
        dimLabels: dimLabelsToPaint,
      );
    }

    // 8. True 45° corner diagonal guide arrow (magenta/coral)
    if (step.diagonalGuide case final diag?) {
      final cPt = toScreen(diag.corner);
      final hitPt = toScreen(diag.curvePoint);
      final paint = Paint()
        ..color = _diagColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      _drawDashedPath(
        canvas,
        Path()
          ..moveTo(cPt.dx, cPt.dy)
          ..lineTo(hitPt.dx, hitPt.dy),
        paint,
        dash: 4.5,
        gap: 3.0,
      );
      _drawArrowHead(canvas, cPt, hitPt, paint, size: 6.5);
      canvas.drawCircle(hitPt, 4.0, Paint()..color = _diagColor);
      dimLabelsToPaint.add((
        pos: Offset.lerp(cPt, hitPt, 0.5)!,
        text:
            '45° ${formatDisplayMeasurement(diag.distanceMm, unit, useFractions: useFractions)}',
        color: _diagColor,
      ));
    }

    // 9. Numbered curve plot dots (filled circle or sharp-corner diamond)
    for (final dot in step.curvePoints) {
      final pt = toScreen(dot.position);
      final isChecked = checkedDotIds.contains(dot.id);
      final baseColor = isChecked
          ? const Color(0xFF475569)
          : (dot.isSecondary ? _curveAlt : _curvePrimary);

      if (dot.isCornerVertex) {
        final dPath = Path()
          ..moveTo(pt.dx, pt.dy - 9.0)
          ..lineTo(pt.dx + 9.0, pt.dy)
          ..lineTo(pt.dx, pt.dy + 9.0)
          ..lineTo(pt.dx - 9.0, pt.dy)
          ..close();
        canvas.drawPath(dPath, Paint()..color = baseColor);
        canvas.drawPath(
          dPath,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
      } else {
        canvas.drawCircle(pt, 9.0, Paint()..color = Colors.white);
        canvas.drawCircle(pt, 7.6, Paint()..color = baseColor);
      }

      _drawCenteredText(
        canvas,
        isChecked ? '✓' : dot.tag,
        pt,
        color: Colors.white,
        fontSize: dot.tag.length > 1 ? 7.5 : 8.5,
        bold: true,
      );
    }

    // 10. External corner badges (A, B, C, D) on the Master Box
    for (final corner in piecePlan.corners) {
      final p = toScreen(corner.position);
      final offset = Offset(
        corner.position.x <= box.minX + 1 ? -13 : 13,
        corner.position.y >= box.maxY - 1 ? -12 : 12,
      );
      _drawPillBadge(
        canvas,
        corner.id,
        p + offset,
        bg: corner.isOrigin ? accentColor : const Color(0xFFE2E8F0),
        fg: corner.isOrigin ? Colors.white : const Color(0xFF334155),
        fontSize: 9.0,
      );
    }

    // 11. Draw dimension pill badges last so they stay crisp & readable
    for (final lbl in dimLabelsToPaint) {
      _drawPillBadge(
        canvas,
        lbl.text,
        lbl.pos,
        bg: Colors.white.withValues(alpha: 0.96),
        fg: lbl.color,
        border: lbl.color.withValues(alpha: 0.55),
        fontSize: 9.5,
      );
    }
  }

  void _paintPrimitive(
    Canvas canvas,
    MarkingGuidePrimitive primitive,
    Offset Function(Vec2) toScreen, {
    required bool isCompletedLayer,
    List<({Offset pos, String text, Color color})>? dimLabels,
  }) {
    switch (primitive) {
      case MarkingSegmentPrimitive():
        final a = toScreen(primitive.from);
        final b = toScreen(primitive.to);
        if (primitive.style == MarkingLineStyle.foldRibbon) {
          canvas.drawLine(
            a,
            b,
            Paint()
              ..color = _foldColor.withValues(
                alpha: isCompletedLayer ? 0.16 : 0.24,
              )
              ..strokeWidth = isCompletedLayer ? 5.0 : 8.0
              ..strokeCap = StrokeCap.round,
          );
          _drawDashedPath(
            canvas,
            Path()
              ..moveTo(a.dx, a.dy)
              ..lineTo(b.dx, b.dy),
            Paint()
              ..color = _foldColor.withValues(
                alpha: isCompletedLayer ? 0.65 : 1.0,
              )
              ..style = PaintingStyle.stroke
              ..strokeWidth = isCompletedLayer ? 1.8 : 2.6,
            dash: 8,
            gap: 4,
          );
        } else if (primitive.style == MarkingLineStyle.dashedReference) {
          _drawDashedPath(
            canvas,
            Path()
              ..moveTo(a.dx, a.dy)
              ..lineTo(b.dx, b.dy),
            Paint()
              ..color = const Color(0xFF475569).withValues(alpha: 0.72)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.4,
            dash: 5,
            gap: 3.5,
          );
        } else if (primitive.style == MarkingLineStyle.completedGhost) {
          canvas.drawLine(
            a,
            b,
            Paint()
              ..color = _completedColor.withValues(alpha: 0.65)
              ..strokeWidth = 1.6
              ..strokeCap = StrokeCap.round,
          );
        } else {
          canvas.drawLine(
            a,
            b,
            Paint()
              ..color = Colors.white.withValues(alpha: 0.85)
              ..strokeWidth = 5.2
              ..strokeCap = StrokeCap.round,
          );
          canvas.drawLine(
            a,
            b,
            Paint()
              ..color = accentColor
              ..strokeWidth = 3.0
              ..strokeCap = StrokeCap.round,
          );
        }

        if (!isCompletedLayer &&
            primitive.dimensionLabel != null &&
            dimLabels != null &&
            (b - a).distance > 22) {
          final mid = Offset.lerp(a, b, 0.5)!;
          final dir = b - a;
          final perp = Offset(-dir.dy, dir.dx) / dir.distance;
          final color = primitive.style == MarkingLineStyle.foldRibbon
              ? _foldColor
              : (primitive.style == MarkingLineStyle.dashedReference
                    ? const Color(0xFF334155)
                    : accentColor);
          if (primitive.showDimensionArrows) {
            final ap = Paint()
              ..color = color
              ..strokeWidth = 1.25;
            _drawArrowHead(canvas, a, b, ap, size: 5.5);
            _drawArrowHead(canvas, b, a, ap, size: 5.5);
          }
          dimLabels.add((
            pos: mid + perp * 14.0,
            text: primitive.dimensionLabel!,
            color: color,
          ));
        }

      case MarkingCurvePrimitive():
        final path = _buildPath(primitive.path, toScreen);
        if (primitive.style == MarkingLineStyle.completedGhost) {
          canvas.drawPath(
            path,
            Paint()
              ..color = _completedColor.withValues(alpha: 0.62)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6,
          );
        } else if (primitive.style == MarkingLineStyle.solidCurrent) {
          canvas.drawPath(
            path,
            Paint()
              ..color = Colors.white.withValues(alpha: 0.9)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 4.6
              ..strokeJoin = StrokeJoin.round,
          );
          canvas.drawPath(
            path,
            Paint()
              ..color = accentColor
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.6
              ..strokeJoin = StrokeJoin.round,
          );
        } else {
          final c = primitive.style == MarkingLineStyle.curveGuideAlt
              ? _curveAlt
              : _curvePrimary;
          canvas.drawPath(
            path,
            Paint()
              ..color = c.withValues(alpha: 0.16)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 6.5,
          );
          _drawDashedPath(
            canvas,
            path,
            Paint()
              ..color = c
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.4,
            dash: 6.0,
            gap: 3.5,
          );
        }

      case MarkingPointPrimitive():
        final pt = toScreen(primitive.position);
        canvas.drawCircle(
          pt,
          primitive.isOrigin ? 9.5 : 7.0,
          Paint()..color = accentColor.withValues(alpha: 0.18),
        );
        canvas.drawCircle(
          pt,
          primitive.isOrigin ? 5.2 : 4.2,
          Paint()..color = accentColor,
        );
        if (primitive.label != null && dimLabels != null) {
          dimLabels.add((
            pos: pt + const Offset(0, -15),
            text: primitive.label!,
            color: accentColor,
          ));
        }

      case MarkingDartPrimitive():
        final d = primitive.dart;
        final stop = d.stitchStopPoint ?? d.apex;
        final p1 = toScreen(d.legStart);
        final p2 = toScreen(d.legEnd);
        final ps = toScreen(stop);
        final pa = toScreen(d.apex);
        final dc = isCompletedLayer
            ? _completedColor.withValues(alpha: 0.65)
            : _dartColor;
        final stroke = Paint()
          ..color = dc
          ..strokeWidth = isCompletedLayer ? 1.2 : 2.3
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(p1, ps, stroke);
        canvas.drawLine(p2, ps, stroke);
        _drawDashedPath(
          canvas,
          Path()
            ..moveTo(toScreen(d.centerBase).dx, toScreen(d.centerBase).dy)
            ..lineTo(pa.dx, pa.dy),
          Paint()
            ..color = dc.withValues(alpha: 0.6)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1,
          dash: 3.5,
          gap: 3.0,
        );
        if (!isCompletedLayer) {
          // Distinct X stop mark showing where sewing STOPS short of bust apex
          final xp = Paint()
            ..color = const Color(0xFFB91C1C)
            ..strokeWidth = 2.0
            ..strokeCap = StrokeCap.round;
          canvas.drawLine(
            ps + const Offset(-4, -4),
            ps + const Offset(4, 4),
            xp,
          );
          canvas.drawLine(
            ps + const Offset(4, -4),
            ps + const Offset(-4, 4),
            xp,
          );
        }

      case MarkingNotchPrimitive():
        final n = primitive.notch;
        final base = n.position;
        final tip = n.position + n.inwardNormal * (n.depthMm * 1.45);
        final tan = n.inwardNormal.perpLeft * 2.5;
        final np = Paint()
          ..color = isCompletedLayer ? _completedColor : const Color(0xFF0F172A)
          ..strokeWidth = isCompletedLayer ? 1.4 : 2.4
          ..strokeCap = StrokeCap.round;
        if (n.style == NotchStyle.double) {
          canvas.drawLine(toScreen(base + tan), toScreen(tip + tan), np);
          canvas.drawLine(toScreen(base - tan), toScreen(tip - tan), np);
        } else if (n.style == NotchStyle.centerTick) {
          canvas.drawLine(toScreen(base), toScreen(tip), np);
          canvas.drawLine(toScreen(tip + tan), toScreen(tip - tan), np);
        } else {
          canvas.drawLine(toScreen(base), toScreen(tip), np);
        }
    }
  }

  void _paintGrid(
    Canvas canvas,
    BoundingBox box,
    Offset Function(Vec2) toScreen,
  ) {
    final stepMm = unit == DisplayUnit.inches ? inchToMm(1.0) : 10.0;
    final minorPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..strokeWidth = 0.6;
    final majorPaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 0.9;

    final sx = (box.minX / stepMm).floor();
    final ex = (box.maxX / stepMm).ceil();
    for (var i = sx; i <= ex; i++) {
      final x = i * stepMm;
      canvas.drawLine(
        toScreen(Vec2(x, box.minY)),
        toScreen(Vec2(x, box.maxY)),
        i % 5 == 0 ? majorPaint : minorPaint,
      );
    }
    final sy = (box.minY / stepMm).floor();
    final ey = (box.maxY / stepMm).ceil();
    for (var j = sy; j <= ey; j++) {
      final y = j * stepMm;
      canvas.drawLine(
        toScreen(Vec2(box.minX, y)),
        toScreen(Vec2(box.maxX, y)),
        j % 5 == 0 ? majorPaint : minorPaint,
      );
    }
  }

  Path _buildPath(ContourPath contour, Offset Function(Vec2) toScreen) {
    final path = Path();
    if (contour.isEmpty) return path;
    final s = toScreen(contour.start);
    path.moveTo(s.dx, s.dy);
    for (final seg in contour.segments) {
      switch (seg) {
        case LineSegment():
          final e = toScreen(seg.end);
          path.lineTo(e.dx, e.dy);
        case CubicSegment():
          final c1 = toScreen(seg.curve.p1);
          final c2 = toScreen(seg.curve.p2);
          final e = toScreen(seg.curve.p3);
          path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, e.dx, e.dy);
      }
    }
    if (contour.isClosed) path.close();
    return path;
  }

  void _drawDashedPath(
    Canvas canvas,
    Path source,
    Paint paint, {
    required double dash,
    required double gap,
  }) {
    for (final metric in source.computeMetrics()) {
      var dist = 0.0;
      while (dist < metric.length) {
        final end = math.min(dist + dash, metric.length);
        canvas.drawPath(metric.extractPath(dist, end), paint);
        dist += dash + gap;
      }
    }
  }

  void _drawArrowHead(
    Canvas canvas,
    Offset from,
    Offset to,
    Paint paint, {
    double size = 6.0,
  }) {
    final d = to - from;
    final len = d.distance;
    if (len < 1) return;
    final u = d / len;
    final perp = Offset(-u.dy, u.dx);
    canvas.drawLine(to, to - u * size + perp * (size * 0.55), paint);
    canvas.drawLine(to, to - u * size - perp * (size * 0.55), paint);
  }

  void _drawPillBadge(
    Canvas canvas,
    String text,
    Offset center, {
    required Color bg,
    required Color fg,
    Color? border,
    double fontSize = 9.5,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: fg,
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          fontFamily: 'JetBrainsMono',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: center,
        width: tp.width + 8,
        height: tp.height + 4,
      ),
      const Radius.circular(5),
    );
    canvas.drawRRect(rect, Paint()..color = bg);
    if (border != null) {
      canvas.drawRRect(
        rect,
        Paint()
          ..color = border
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
    }
    tp.paint(canvas, center - Offset(tp.width * 0.5, tp.height * 0.5));
  }

  void _drawCenteredText(
    Canvas canvas,
    String text,
    Offset center, {
    required Color color,
    double fontSize = 8.5,
    bool bold = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
          fontFamily: 'JetBrainsMono',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width * 0.5, tp.height * 0.5));
  }

  @override
  bool shouldRepaint(covariant MarkingDiagramPainter old) =>
      old.piece != piece ||
      old.piecePlan != piecePlan ||
      old.step != step ||
      old.unit != unit ||
      old.checkedDotIds != checkedDotIds ||
      old.showPreviewOutline != showPreviewOutline ||
      old.showStitchLine != showStitchLine ||
      old.accentColor != accentColor;
}
