import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import '../../../core/theme/projector_palettes.dart';
import '../../../core/theme/tokens.dart';

/// Rendering context configuring the shared [PatternPainter].
enum PatternRenderMode { interactive, thumbnail, markingFocus, projector }

/// User-toggleable visibility for every CAD layer on the Pattern Canvas.
@immutable
class PatternLayerVisibility {
  const PatternLayerVisibility({
    this.showGrid = true,
    this.showCut = true,
    this.showStitch = true,
    this.showSeamShade = true,
    this.showDarts = true,
    this.showNotches = true,
    this.showGrain = true,
    this.showFold = true,
    this.showLabels = true,
    this.showDimensions = true,
  });

  final bool showGrid;
  final bool showCut;
  final bool showStitch;
  final bool showSeamShade;
  final bool showDarts;
  final bool showNotches;
  final bool showGrain;
  final bool showFold;
  final bool showLabels;
  final bool showDimensions;

  PatternLayerVisibility copyWith({
    bool? showGrid,
    bool? showCut,
    bool? showStitch,
    bool? showSeamShade,
    bool? showDarts,
    bool? showNotches,
    bool? showGrain,
    bool? showFold,
    bool? showLabels,
    bool? showDimensions,
  }) => PatternLayerVisibility(
    showGrid: showGrid ?? this.showGrid,
    showCut: showCut ?? this.showCut,
    showStitch: showStitch ?? this.showStitch,
    showSeamShade: showSeamShade ?? this.showSeamShade,
    showDarts: showDarts ?? this.showDarts,
    showNotches: showNotches ?? this.showNotches,
    showGrain: showGrain ?? this.showGrain,
    showFold: showFold ?? this.showFold,
    showLabels: showLabels ?? this.showLabels,
    showDimensions: showDimensions ?? this.showDimensions,
  );
}

/// Shared CAD vector renderer driving:
/// - Interactive Pattern Canvas (Phase 6)
/// - Step-by-step Marking Guide focus diagram (Phase 7)
/// - Library mini thumbnails
/// - High-contrast Projector Cutting Mode (Phase 10)
class PatternPainter extends CustomPainter {
  const PatternPainter({
    required this.document,
    required this.unit,
    this.useFractions = false,
    this.layers = const PatternLayerVisibility(),
    this.mode = PatternRenderMode.interactive,
    this.selectedPieceId,
    this.focusPieceId,
    this.highlightPath,
    this.highlightPoint,
    this.highlightLabel,
    this.projectorPalette,
    this.strokeScale = 1.0,
    this.worldPaddingMm = 35.0,
    this.accentColor = const Color(0xFFB88A2E),
  });

  final PatternDocument document;
  final DisplayUnit unit;
  final bool useFractions;
  final PatternLayerVisibility layers;
  final PatternRenderMode mode;
  final String? selectedPieceId;
  final String? focusPieceId;
  final ContourPath? highlightPath;
  final Vec2? highlightPoint;
  final String? highlightLabel;
  final ProjectorPaletteId? projectorPalette;
  final double strokeScale;
  final double worldPaddingMm;
  final Color accentColor;

  /// Computes world-to-canvas transform so all pieces fit neatly inside [size]
  /// with Y flipped from Cartesian up → screen down.
  ({double scale, double originX, double originY, BoundingBox box})
  computeViewport(Size size) {
    final targetPieces = focusPieceId == null
        ? document.pieces
        : document.pieces.where((p) => p.id == focusPieceId).toList();
    final pieces = targetPieces.isEmpty ? document.pieces : targetPieces;
    var box = pieces.first.boundingBox();
    for (final p in pieces.skip(1)) {
      box = box.union(p.boundingBox());
    }
    final padded = box.expand(worldPaddingMm);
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
    if (document.pieces.isEmpty) return;

    final isProj =
        mode == PatternRenderMode.projector && projectorPalette != null;
    final bgColor = isProj ? projectorPalette!.background : Colors.white;
    final cutColor = isProj ? projectorPalette!.cutLine : TmCadColors.cutLine;
    final stitchColor = isProj
        ? projectorPalette!.stitchLine
        : TmCadColors.stitchLine;
    final dartColor = isProj
        ? projectorPalette!.dartLine
        : TmCadColors.dartLine;
    final gridTextColor = isProj
        ? projectorPalette!.gridAndText
        : TmCadColors.gridText;

    canvas.drawRect(Offset.zero & size, Paint()..color = bgColor);

    final vp = computeViewport(size);
    Offset toScreen(Vec2 p) =>
        Offset(vp.originX + p.x * vp.scale, vp.originY - p.y * vp.scale);

    // 1. Construction grid
    if (layers.showGrid && mode != PatternRenderMode.thumbnail) {
      _paintGrid(
        canvas,
        vp.box,
        toScreen,
        isProj ? projectorPalette!.gridAndText : null,
      );
    }

    final pieces = focusPieceId == null
        ? document.pieces
        : document.pieces.where((p) => p.id == focusPieceId).toList();

    for (final piece in pieces) {
      final isSelected = selectedPieceId == piece.id;
      final cutPath = _buildUiPath(piece.cutContour, toScreen);

      // 2. Seam allowance shading tint (light paper mode only)
      if (layers.showSeamShade && !isProj && piece.stitchContour != null) {
        final stitchPath = _buildUiPath(piece.stitchContour!, toScreen);
        final diff = Path.combine(
          PathOperation.difference,
          cutPath,
          stitchPath,
        );
        canvas.drawPath(diff, Paint()..color = TmCadColors.seamTint);
      }

      if (isSelected && !isProj) {
        canvas.drawPath(
          cutPath,
          Paint()..color = accentColor.withValues(alpha: 0.08),
        );
      }

      // 3. Stitch line (dashed, ASTM 14)
      if (layers.showStitch && piece.stitchContour != null) {
        final sp = _buildUiPath(piece.stitchContour!, toScreen);
        _drawDashedPath(
          canvas,
          sp,
          Paint()
            ..color = stitchColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = (1.25 * strokeScale).clamp(0.8, 3.5),
          dashLength: 6.0,
          gapLength: 4.0,
        );
      }

      // 4. Cut line (solid closed contour, ASTM 1)
      if (layers.showCut) {
        canvas.drawPath(
          cutPath,
          Paint()
            ..color = isSelected && !isProj ? accentColor : cutColor
            ..style = PaintingStyle.stroke
            ..strokeWidth =
                ((isSelected ? 2.6 : (isProj ? 2.8 : 1.9)) * strokeScale).clamp(
                  1.0,
                  5.0,
                )
            ..strokeJoin = StrokeJoin.round,
        );
      }

      // 5. Internal cutouts (ASTM 11)
      for (final hole in piece.internalCutouts) {
        canvas.drawPath(
          _buildUiPath(hole, toScreen),
          Paint()
            ..color = cutColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = (1.5 * strokeScale).clamp(0.8, 3.5),
        );
      }

      // 6. Fold edges (long dash-dot; high-contrast on dark projector palettes)
      if (layers.showFold) {
        final foldColor = isProj
            ? projectorPalette!.cutLine
            : TmCadColors.foldLine;
        for (final fold in piece.foldEdges) {
          final fp = Path()
            ..moveTo(toScreen(fold.start).dx, toScreen(fold.start).dy)
            ..lineTo(toScreen(fold.end).dx, toScreen(fold.end).dy);
          _drawDashedPath(
            canvas,
            fp,
            Paint()
              ..color = foldColor
              ..style = PaintingStyle.stroke
              ..strokeWidth = (2.0 * strokeScale).clamp(1.0, 4.0),
            dashLength: 10.0,
            gapLength: 4.0,
          );
        }
      }

      // 7. Darts & bust apex drill hole (ASTM 8 & 13)
      if (layers.showDarts) {
        final legPaint = Paint()
          ..color = dartColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = (1.25 * strokeScale).clamp(0.8, 3.0);
        final centerPaint = Paint()
          ..color = dartColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = (0.85 * strokeScale).clamp(0.6, 2.0);
        for (final dart in piece.darts) {
          final stop = dart.stitchStopPoint ?? dart.apex;
          canvas.drawLine(toScreen(dart.legStart), toScreen(stop), legPaint);
          canvas.drawLine(toScreen(dart.legEnd), toScreen(stop), legPaint);
          canvas.drawLine(
            toScreen(dart.centerBase),
            toScreen(stop),
            centerPaint,
          );
        }
        for (final hole in piece.drillHoles) {
          final c = toScreen(hole);
          canvas.drawCircle(c, 3.6, Paint()..color = dartColor);
          canvas.drawCircle(
            c,
            7.0,
            Paint()
              ..color = dartColor
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.0,
          );
        }
      }

      // 8. Notches (ASTM 4 — symmetric double & T-bar centerTick)
      if (layers.showNotches && mode != PatternRenderMode.thumbnail) {
        final np = Paint()
          ..color = cutColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = (1.4 * strokeScale).clamp(0.9, 3.0);
        for (final notch in piece.notches) {
          final base = notch.position;
          final tip = notch.position + notch.inwardNormal * notch.depthMm;
          final tan = notch.inwardNormal.perpLeft * 2.2;
          if (notch.style == NotchStyle.double) {
            canvas.drawLine(toScreen(base + tan), toScreen(tip + tan), np);
            canvas.drawLine(toScreen(base - tan), toScreen(tip - tan), np);
          } else if (notch.style == NotchStyle.centerTick) {
            canvas.drawLine(toScreen(base), toScreen(tip), np);
            canvas.drawLine(toScreen(tip + tan), toScreen(tip - tan), np);
          } else {
            canvas.drawLine(toScreen(base), toScreen(tip), np);
          }
        }
      }

      // 9. Grainline / 45° BIAS arrow (ASTM 7)
      if (layers.showGrain &&
          piece.grainline != null &&
          mode != PatternRenderMode.thumbnail) {
        final gl = piece.grainline!;
        final a = toScreen(gl.start);
        final b = toScreen(gl.end);
        final gp = Paint()
          ..color = isProj
              ? projectorPalette!.gridAndText
              : TmCadColors.grainLine
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1;
        canvas.drawLine(a, b, gp);
        _drawArrowHead(canvas, a, b, gp);
        _drawArrowHead(canvas, b, a, gp);
      }

      // 10. Piece title block (compact single-line fit on narrow strips like collar stands!)
      if (layers.showLabels &&
          piece.labelPosition != null &&
          mode != PatternRenderMode.thumbnail) {
        final bb = piece.boundingBox();
        final pxW = bb.width * vp.scale;
        final pxH = bb.height * vp.scale;
        final pos = toScreen(piece.labelPosition!);
        final isNarrowStrip = pxH < 44.0 && pxW > pxH * 1.8;
        final isTallNarrowStrip = pxW < 64.0 && pxH > pxW * 2.0;
        if (isNarrowStrip) {
          final fontSize = (isProj ? pxH * 0.42 : pxH * 0.34).clamp(6.8, isProj ? 11.5 : 9.5);
          _drawText(
            canvas,
            '${piece.name} · ${piece.cutInstruction}',
            pos,
            color: gridTextColor,
            fontSize: fontSize,
            bold: true,
            maxWidth: math.max(40.0, pxW - 10.0),
          );
        } else if (isTallNarrowStrip) {
          final fontSize = (isProj ? pxW * 0.30 : pxW * 0.24).clamp(6.8, isProj ? 11.0 : 9.0);
          canvas.save();
          canvas.translate(pos.dx, pos.dy);
          canvas.rotate(-math.pi / 2);
          _drawText(
            canvas,
            '${piece.name} · ${piece.cutInstruction}',
            Offset.zero,
            color: gridTextColor,
            fontSize: fontSize,
            bold: true,
            maxWidth: math.max(40.0, pxH - 12.0),
          );
          canvas.restore();
        } else {
          _drawText(
            canvas,
            '${piece.name}\n${piece.cutInstruction}',
            pos,
            color: gridTextColor,
            fontSize: isProj ? 13 : 10.5,
            bold: true,
          );
        }
      }

      // 11. Dimension callouts
      if (layers.showDimensions &&
          mode != PatternRenderMode.thumbnail &&
          mode != PatternRenderMode.projector) {
        for (final dim in piece.dimensions) {
          final mid = dim.from.lerp(dim.to, 0.5);
          _drawText(
            canvas,
            formatDisplayMeasurement(
              dim.valueMm,
              unit,
              useFractions: useFractions,
              fractionDigits: 1,
            ),
            toScreen(mid) + const Offset(0, 12),
            color: gridTextColor,
            fontSize: 9.5,
          );
        }
      }
    }

    // 12. Optional Marking Guide highlight overlay
    if (highlightPath != null) {
      final hp = _buildUiPath(highlightPath!, toScreen);
      canvas.drawPath(
        hp,
        Paint()
          ..color = accentColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.2
          ..strokeCap = StrokeCap.round,
      );
    }
    if (highlightPoint != null) {
      final pt = toScreen(highlightPoint!);
      canvas.drawCircle(pt, 6.5, Paint()..color = accentColor);
      canvas.drawCircle(
        pt,
        11.0,
        Paint()
          ..color = accentColor.withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      if (highlightLabel != null) {
        _drawText(
          canvas,
          highlightLabel!,
          pt + const Offset(0, -18),
          color: accentColor,
          fontSize: 12,
          bold: true,
        );
      }
    }
  }

  void _paintGrid(
    Canvas canvas,
    BoundingBox box,
    Offset Function(Vec2) toScreen,
    Color? overrideColor,
  ) {
    final stepMm = unit == DisplayUnit.inches ? inchToMm(1.0) : 10.0;
    final majorEvery = 5;
    final minorPaint = Paint()
      ..color = (overrideColor ?? TmCadColors.gridMinor).withValues(
        alpha: overrideColor == null ? 1.0 : 0.22,
      )
      ..strokeWidth = 0.6;
    final majorPaint = Paint()
      ..color = (overrideColor ?? TmCadColors.gridMajor).withValues(
        alpha: overrideColor == null ? 1.0 : 0.48,
      )
      ..strokeWidth = 0.9;

    final startX = (box.minX / stepMm).floor();
    final endX = (box.maxX / stepMm).ceil();
    for (var i = startX; i <= endX; i++) {
      final x = i * stepMm;
      canvas.drawLine(
        toScreen(Vec2(x, box.minY)),
        toScreen(Vec2(x, box.maxY)),
        i % majorEvery == 0 ? majorPaint : minorPaint,
      );
    }

    final startY = (box.minY / stepMm).floor();
    final endY = (box.maxY / stepMm).ceil();
    for (var j = startY; j <= endY; j++) {
      final y = j * stepMm;
      canvas.drawLine(
        toScreen(Vec2(box.minX, y)),
        toScreen(Vec2(box.maxX, y)),
        j % majorEvery == 0 ? majorPaint : minorPaint,
      );
    }
  }

  Path _buildUiPath(ContourPath contour, Offset Function(Vec2) toScreen) {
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
    required double dashLength,
    required double gapLength,
  }) {
    for (final metric in source.computeMetrics()) {
      var dist = 0.0;
      while (dist < metric.length) {
        final end = math.min(dist + dashLength, metric.length);
        canvas.drawPath(metric.extractPath(dist, end), paint);
        dist += dashLength + gapLength;
      }
    }
  }

  void _drawArrowHead(Canvas canvas, Offset from, Offset to, Paint paint) {
    final dx = to.dx - from.dx;
    final dy = to.dy - from.dy;
    final len = math.sqrt(dx * dx + dy * dy);
    if (len < 1) return;
    final ux = dx / len;
    final uy = dy / len;
    const size = 6.0;
    final left = Offset(
      to.dx - ux * size - uy * size * 0.6,
      to.dy - uy * size + ux * size * 0.6,
    );
    final right = Offset(
      to.dx - ux * size + uy * size * 0.6,
      to.dy - uy * size - ux * size * 0.6,
    );
    canvas.drawLine(to, left, paint);
    canvas.drawLine(to, right, paint);
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset center, {
    required Color color,
    double fontSize = 10,
    bool bold = false,
    double maxWidth = 160,
  }) {
    final builder =
        ui.ParagraphBuilder(
            ui.ParagraphStyle(
              textAlign: TextAlign.center,
              fontSize: fontSize,
              fontFamily: 'PlusJakartaSans',
              maxLines: maxWidth > 159 ? null : 1,
              ellipsis: '…',
            ),
          )
          ..pushStyle(
            ui.TextStyle(
              color: color,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            ),
          )
          ..addText(text);
    final paragraph = builder.build()
      ..layout(ui.ParagraphConstraints(width: maxWidth));
    canvas.drawParagraph(
      paragraph,
      Offset(center.dx - maxWidth * 0.5, center.dy - paragraph.height * 0.5),
    );
  }

  @override
  bool shouldRepaint(covariant PatternPainter oldDelegate) =>
      oldDelegate.document != document ||
      oldDelegate.unit != unit ||
      oldDelegate.layers != layers ||
      oldDelegate.mode != mode ||
      oldDelegate.selectedPieceId != selectedPieceId ||
      oldDelegate.focusPieceId != focusPieceId ||
      oldDelegate.highlightPath != highlightPath ||
      oldDelegate.highlightPoint != highlightPoint ||
      oldDelegate.highlightLabel != highlightLabel ||
      oldDelegate.projectorPalette != projectorPalette ||
      oldDelegate.strokeScale != strokeScale ||
      oldDelegate.worldPaddingMm != worldPaddingMm ||
      oldDelegate.accentColor != accentColor;
}
