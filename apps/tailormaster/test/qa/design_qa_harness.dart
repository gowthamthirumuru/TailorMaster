import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:tailormaster/features/studio/catalog_visuals/backdrop_visual_painter.dart';
import 'package:tailormaster/features/studio/catalog_visuals/body_visual_painter.dart';
import 'package:tailormaster/features/studio/catalog_visuals/collar_visual_painter.dart';
import 'package:tailormaster/features/studio/catalog_visuals/composite_blouse_painter.dart';
import 'package:tailormaster/features/studio/catalog_visuals/neck_visual_painter.dart';
import 'package:tailormaster/features/studio/catalog_visuals/patch_visual_painter.dart';
import 'package:tailormaster/features/studio/catalog_visuals/sleeve_visual_painter.dart';

/// Reusable **2-Sheet Design QA Harness** (2D + Math) used for every batch
/// (`B0–B9`, `S1–S13`, `N1–N14`, `C1–C6`, `D1–D12`, `P1–P9`) to visually inspect:
/// - `<tag>_2d.png`: High-res Card + `LIVE BLOUSE` Front / Back / Tinted Silk
/// - `<tag>_math.png`: Exact drafted CAD pieces (Cut, Stitch, Darts, Grainline,
///   Notches) across sizes `32"`, `36"`, and `42"` + printed diagnostics report!
class DesignQaHarness {
  const DesignQaHarness._();

  static const String outDir =
      r'C:\Users\91888\.gemini\antigravity\brain\904df6ac-0264-4142-ab3a-138d62b8194c\scratch\qa';

  static Future<File> render2DSheet({
    required String tag,
    required BlouseFamily family,
    required BasicSleeveStyle sleeve,
    required BasicNeckStyle frontNeck,
    required BasicNeckStyle backNeck,
    BlouseOpening opening = BlouseOpening.frontOpen,
    bool hasPatti = true,
    CollarStyle collar = CollarStyle.none,
    BackDropStyle backDrop = BackDropStyle.none,
    PatchStyle patch = PatchStyle.none,
    Color silkTint = const Color(0xFF83B86C), // TailorTrix sage green check!
  }) async {
    const cellW = 360.0;
    const cellH = 340.0;
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    c.drawRect(
      const Rect.fromLTWH(0, 0, cellW * 2, cellH * 2),
      Paint()..color = const Color(0xFFF3F5F8),
    );

    final panels = <(String, CustomPainter, Color)>[
      (
        'Card · FO + WP',
        BodyVisualPainter(
          family: family,
          opening: opening,
          hasPatti: hasPatti,
        ),
        Colors.white,
      ),
      (
        'Card · BO + WP',
        BodyVisualPainter(
          family: family,
          opening: BlouseOpening.backOpen,
          hasPatti: hasPatti,
        ),
        Colors.white,
      ),
      (
        'Live Front (Silk)',
        CompositeBlousePainter(
          view: CompositeViewMode.front,
          family: family,
          opening: opening,
          hasPatti: hasPatti,
          sleeveStyle: sleeve,
          frontNeckStyle: frontNeck,
          backNeckStyle: backNeck,
          collarStyle: collar,
          backDropStyle: backDrop,
          patchStyle: patch,
          baseColor: silkTint,
        ),
        Colors.white,
      ),
      (
        'Live Back (White)',
        CompositeBlousePainter(
          view: CompositeViewMode.back,
          family: family,
          opening: opening,
          hasPatti: hasPatti,
          sleeveStyle: sleeve,
          frontNeckStyle: frontNeck,
          backNeckStyle: backNeck,
          collarStyle: collar,
          backDropStyle: backDrop,
          patchStyle: patch,
        ),
        Colors.white,
      ),
    ];

    for (var i = 0; i < panels.length; i++) {
      final col = i % 2;
      final row = i ~/ 2;
      final origin = Offset(col * cellW + 12, row * cellH + 12);
      final inner = Size(cellW - 24, cellH - 42);
      c.drawRRect(
        RRect.fromRectAndRadius(origin & inner, const Radius.circular(10)),
        Paint()..color = panels[i].$3,
      );
      c.save();
      c.translate(origin.dx, origin.dy);
      panels[i].$2.paint(c, inner);
      c.restore();
      _drawLabel(
        c,
        panels[i].$1,
        Offset(origin.dx + 8, origin.dy + inner.height + 5),
      );
    }

    final pic = rec.endRecording();
    final img = await pic.toImage((cellW * 2).toInt(), (cellH * 2).toInt());
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    return _save('${tag}_2d.png', bytes!.buffer.asUint8List());
  }

  static Future<File> renderMathSheet({
    required String tag,
    required BlouseFamily family,
    required BasicSleeveStyle sleeve,
    required BasicNeckStyle frontNeck,
    required BasicNeckStyle backNeck,
    BlouseOpening opening = BlouseOpening.backOpen,
    bool hasPatti = true,
    List<int> sizes = const [32, 36, 42],
  }) async {
    const colW = 420.0;
    const sheetH = 620.0;
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    c.drawRect(
      Rect.fromLTWH(0, 0, colW * sizes.length, sheetH),
      Paint()..color = const Color(0xFFFFFFFF),
    );

    for (var sIdx = 0; sIdx < sizes.length; sIdx++) {
      final sz = sizes[sIdx];
      final doc = const DraftingEngine().draftBlouse(
        BlouseDraftRequest(
          id: 'qa_${tag}_$sz',
          title: '${family.label} Size $sz',
          measurements: standardBlouseMeasurementsForSize(sz),
          family: family,
          opening: opening,
          hasPatti: hasPatti,
          sleeveStyle: sleeve,
          frontNeckStyle: frontNeck,
          backNeckStyle: backNeck,
        ),
      );

      final ox = sIdx * colW;
      c.save();
      c.translate(ox, 0);
      c.drawLine(
        const Offset(colW - 1, 0),
        const Offset(colW - 1, sheetH),
        Paint()..color = const Color(0xFFE2E8F0),
      );

      final armIn = mmToInch(doc.computedMetricsMm['totalArmholeArc'] ?? 0);
      final capIn = mmToInch(doc.computedMetricsMm['sleeveCapArc'] ?? 0);
      final easeIn = capIn - armIn;
      final shIn = mmToInch(doc.computedMetricsMm['effectiveHalfShoulder'] ?? 0);
      _drawLabel(
        c,
        'SIZE $sz"  ·  Sh:${shIn.toStringAsFixed(2)}"  ·  Arm:${armIn.toStringAsFixed(2)}"  Cap:${capIn.toStringAsFixed(2)}" (${easeIn >= 0 ? "+" : ""}${easeIn.toStringAsFixed(2)}")',
        const Offset(10, 10),
        fontSize: 10.5,
      );

      // Compute combined bounding box of all pieces
      var minX = double.infinity;
      var minY = double.infinity;
      var maxX = double.negativeInfinity;
      var maxY = double.negativeInfinity;
      for (final p in doc.pieces) {
        final bb = p.boundingBox();
        minX = math.min(minX, bb.minX);
        minY = math.min(minY, bb.minY);
        maxX = math.max(maxX, bb.maxX);
        maxY = math.max(maxY, bb.maxY);
      }
      final spanX = math.max(1.0, maxX - minX);
      final spanY = math.max(1.0, maxY - minY);
      final drawArea = const Rect.fromLTWH(16, 36, colW - 32, sheetH - 120);
      final sc = math.min(drawArea.width / spanX, drawArea.height / spanY);
      final tx = drawArea.left + (drawArea.width - spanX * sc) * 0.5;
      final ty = drawArea.top + (drawArea.height - spanY * sc) * 0.5;

      Offset toPt(Vec2 v) => Offset(tx + (v.x - minX) * sc, ty + (maxY - v.y) * sc);

      final cutPaint = Paint()
        ..color = const Color(0xFF142F4D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6;
      final stitchPaint = Paint()
        ..color = const Color(0xFF2563EB)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      final dartPaint = Paint()
        ..color = const Color(0xFFB45309)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      final fillPaint = Paint()..color = const Color(0xFFF1F5F9);

      for (final piece in doc.pieces) {
        final cutPath = _contourToPath(piece.cutContour, toPt);
        c.drawPath(cutPath, fillPaint);
        c.drawPath(cutPath, cutPaint);
        if (piece.stitchContour != null) {
          c.drawPath(_contourToPath(piece.stitchContour!, toPt), stitchPaint);
        }
        for (final d in piece.darts) {
          final stop = d.stitchStopPoint ?? d.apex;
          c.drawLine(toPt(d.legStart), toPt(stop), dartPaint);
          c.drawLine(toPt(d.legEnd), toPt(stop), dartPaint);
          c.drawCircle(toPt(d.apex), 2.5, dartPaint);
        }
        if (piece.labelPosition != null) {
          _drawLabel(c, piece.name, toPt(piece.labelPosition!) - const Offset(24, 6), fontSize: 9.0);
        }
      }

      // Diagnostics summary footer
      final warns = doc.diagnostics.map((d) => '${d.severity.name}: ${d.message}').toList();
      _drawLabel(
        c,
        warns.isEmpty ? 'Diagnostics: 0 warnings / 0 errors' : warns.take(3).join('\n'),
        const Offset(10, sheetH - 70),
        fontSize: 9.0,
        color: warns.isEmpty ? const Color(0xFF047857) : const Color(0xFFB45309),
      );

      c.restore();
    }

    final pic = rec.endRecording();
    final img = await pic.toImage((colW * sizes.length).toInt(), sheetH.toInt());
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    return _save('${tag}_math.png', bytes!.buffer.asUint8List());
  }

  /// Renders a 2×2 **Sleeve QA Sheet**: `[Sleeve Pair Card, Live Front (White),
  /// Live Front (Silk), Live Back (White)]` on the crisp `3-Dart` hero frame.
  static Future<File> renderSleeve2DSheet({
    required String tag,
    required BasicSleeveStyle sleeve,
    Color silkTint = const Color(0xFF83B86C),
  }) async {
    const cellW = 360.0;
    const cellH = 340.0;
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    c.drawRect(
      const Rect.fromLTWH(0, 0, cellW * 2, cellH * 2),
      Paint()..color = const Color(0xFFF3F5F8),
    );

    final panels = <(String, CustomPainter)>[
      ('Sleeve Card · Paired', SleeveVisualPainter(style: sleeve)),
      (
        'Live Front (White)',
        CompositeBlousePainter(
          view: CompositeViewMode.front,
          family: BlouseFamily.threeDart,
          opening: BlouseOpening.frontOpen,
          hasPatti: true,
          sleeveStyle: sleeve,
          frontNeckStyle: BasicNeckStyle.round,
          backNeckStyle: BasicNeckStyle.uDeep,
        ),
      ),
      (
        'Live Front (Silk)',
        CompositeBlousePainter(
          view: CompositeViewMode.front,
          family: BlouseFamily.threeDart,
          opening: BlouseOpening.frontOpen,
          hasPatti: true,
          sleeveStyle: sleeve,
          frontNeckStyle: BasicNeckStyle.round,
          backNeckStyle: BasicNeckStyle.uDeep,
          baseColor: silkTint,
        ),
      ),
      (
        'Live Back (White)',
        CompositeBlousePainter(
          view: CompositeViewMode.back,
          family: BlouseFamily.threeDart,
          opening: BlouseOpening.frontOpen,
          hasPatti: true,
          sleeveStyle: sleeve,
          frontNeckStyle: BasicNeckStyle.round,
          backNeckStyle: BasicNeckStyle.uDeep,
        ),
      ),
    ];

    for (var i = 0; i < panels.length; i++) {
      final col = i % 2;
      final row = i ~/ 2;
      final origin = Offset(col * cellW + 12, row * cellH + 12);
      final inner = Size(cellW - 24, cellH - 42);
      c.drawRRect(
        RRect.fromRectAndRadius(origin & inner, const Radius.circular(10)),
        Paint()..color = Colors.white,
      );
      c.save();
      c.translate(origin.dx, origin.dy);
      panels[i].$2.paint(c, inner);
      c.restore();
      _drawLabel(
        c,
        panels[i].$1,
        Offset(origin.dx + 8, origin.dy + inner.height + 5),
      );
    }

    final pic = rec.endRecording();
    final img = await pic.toImage((cellW * 2).toInt(), (cellH * 2).toInt());
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    return _save('${tag}_2d.png', bytes!.buffer.asUint8List());
  }

  /// Renders a high-density **Neck Batch QA Sheet**: one row per neckline with
  /// `[Picker Card | Live Front (White) | Live Back (White)]` so an entire
  /// double-batch (`6–7` necks) can be visually audited in one screenshot!
  static Future<File> renderNeckBatchSheet({
    required String tag,
    required List<BasicNeckStyle> necks,
  }) async {
    const cellW = 290.0;
    const cellH = 220.0;
    final sheetW = cellW * 3;
    final sheetH = cellH * necks.length;
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    c.drawRect(
      Rect.fromLTWH(0, 0, sheetW, sheetH),
      Paint()..color = const Color(0xFFF3F5F8),
    );

    for (var r = 0; r < necks.length; r++) {
      final neck = necks[r];
      final panels = <(String, CustomPainter)>[
        ('${neck.label} · Card', NeckVisualPainter(style: neck)),
        (
          'Live Front',
          CompositeBlousePainter(
            view: CompositeViewMode.front,
            family: BlouseFamily.threeDart,
            opening: BlouseOpening.frontOpen,
            hasPatti: true,
            sleeveStyle: BasicSleeveStyle.basic,
            frontNeckStyle: neck,
            backNeckStyle: neck,
          ),
        ),
        (
          'Live Back',
          CompositeBlousePainter(
            view: CompositeViewMode.back,
            family: BlouseFamily.threeDart,
            opening: BlouseOpening.backOpen,
            hasPatti: true,
            sleeveStyle: BasicSleeveStyle.basic,
            frontNeckStyle: neck,
            backNeckStyle: neck,
          ),
        ),
      ];
      for (var col = 0; col < panels.length; col++) {
        final origin = Offset(col * cellW + 10, r * cellH + 10);
        final inner = Size(cellW - 20, cellH - 36);
        c.drawRRect(
          RRect.fromRectAndRadius(origin & inner, const Radius.circular(10)),
          Paint()..color = Colors.white,
        );
        c.save();
        c.translate(origin.dx, origin.dy);
        panels[col].$2.paint(c, inner);
        c.restore();
        _drawLabel(
          c,
          panels[col].$1,
          Offset(origin.dx + 8, origin.dy + inner.height + 4),
          fontSize: 10.5,
        );
      }
    }

    final pic = rec.endRecording();
    final img = await pic.toImage(sheetW.toInt(), sheetH.toInt());
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    return _save('${tag}_necks.png', bytes!.buffer.asUint8List());
  }

  /// Renders a high-density **Collar Batch QA Sheet**: one row per collar with
  /// `[Picker Card | Live Front (White) | Live Back (White)]`.
  static Future<File> renderCollarBatchSheet({
    required String tag,
    required List<CollarStyle> collars,
  }) async {
    const cellW = 290.0;
    const cellH = 220.0;
    final sheetW = cellW * 3;
    final sheetH = cellH * collars.length;
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    c.drawRect(
      Rect.fromLTWH(0, 0, sheetW, sheetH),
      Paint()..color = const Color(0xFFF3F5F8),
    );

    for (var r = 0; r < collars.length; r++) {
      final collar = collars[r];
      final panels = <(String, CustomPainter)>[
        ('${collar.label} · Card', CollarVisualPainter(style: collar)),
        (
          'Live Front',
          CompositeBlousePainter(
            view: CompositeViewMode.front,
            family: BlouseFamily.threeDart,
            opening: BlouseOpening.frontOpen,
            hasPatti: true,
            sleeveStyle: BasicSleeveStyle.basic,
            frontNeckStyle: BasicNeckStyle.close,
            backNeckStyle: BasicNeckStyle.close,
            collarStyle: collar,
          ),
        ),
        (
          'Live Back',
          CompositeBlousePainter(
            view: CompositeViewMode.back,
            family: BlouseFamily.threeDart,
            opening: BlouseOpening.backOpen,
            hasPatti: true,
            sleeveStyle: BasicSleeveStyle.basic,
            frontNeckStyle: BasicNeckStyle.close,
            backNeckStyle: BasicNeckStyle.close,
            collarStyle: collar,
          ),
        ),
      ];
      for (var col = 0; col < panels.length; col++) {
        final origin = Offset(col * cellW + 10, r * cellH + 10);
        final inner = Size(cellW - 20, cellH - 36);
        c.drawRRect(
          RRect.fromRectAndRadius(origin & inner, const Radius.circular(10)),
          Paint()..color = Colors.white,
        );
        c.save();
        c.translate(origin.dx, origin.dy);
        panels[col].$2.paint(c, inner);
        c.restore();
        _drawLabel(
          c,
          panels[col].$1,
          Offset(origin.dx + 8, origin.dy + inner.height + 4),
          fontSize: 10.5,
        );
      }
    }

    final pic = rec.endRecording();
    final img = await pic.toImage(sheetW.toInt(), sheetH.toInt());
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    return _save('${tag}_collars.png', bytes!.buffer.asUint8List());
  }

  /// Renders a high-density **Back Drop Batch QA Sheet**: one row per style
  /// with `[Back Drop Card | Live Back (White) | Live Back (Silk)]`.
  static Future<File> renderBackDropBatchSheet({
    required String tag,
    required List<BackDropStyle> drops,
    Color silkTint = const Color(0xFF83B86C),
  }) async {
    const cellW = 290.0;
    const cellH = 220.0;
    final sheetW = cellW * 3;
    final sheetH = cellH * drops.length;
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    c.drawRect(
      Rect.fromLTWH(0, 0, sheetW, sheetH),
      Paint()..color = const Color(0xFFF3F5F8),
    );

    for (var r = 0; r < drops.length; r++) {
      final drop = drops[r];
      final neck = drop == BackDropStyle.none
          ? BasicNeckStyle.uDeep
          : BasicNeckStyle.close;
      final panels = <(String, CustomPainter)>[
        ('${drop.label} · Card', BackDropVisualPainter(style: drop)),
        (
          'Live Back (White)',
          CompositeBlousePainter(
            view: CompositeViewMode.back,
            family: BlouseFamily.threeDart,
            opening: BlouseOpening.backOpen,
            hasPatti: true,
            sleeveStyle: BasicSleeveStyle.short,
            frontNeckStyle: BasicNeckStyle.round,
            backNeckStyle: neck,
            backDropStyle: drop,
          ),
        ),
        (
          'Live Back (Silk)',
          CompositeBlousePainter(
            view: CompositeViewMode.back,
            family: BlouseFamily.threeDart,
            opening: BlouseOpening.backOpen,
            hasPatti: true,
            sleeveStyle: BasicSleeveStyle.short,
            frontNeckStyle: BasicNeckStyle.round,
            backNeckStyle: neck,
            backDropStyle: drop,
            baseColor: silkTint,
          ),
        ),
      ];
      for (var col = 0; col < panels.length; col++) {
        final origin = Offset(col * cellW + 10, r * cellH + 10);
        final inner = Size(cellW - 20, cellH - 36);
        c.drawRRect(
          RRect.fromRectAndRadius(origin & inner, const Radius.circular(10)),
          Paint()..color = Colors.white,
        );
        c.save();
        c.translate(origin.dx, origin.dy);
        panels[col].$2.paint(c, inner);
        c.restore();
        _drawLabel(
          c,
          panels[col].$1,
          Offset(origin.dx + 8, origin.dy + inner.height + 4),
          fontSize: 10.5,
        );
      }
    }

    final pic = rec.endRecording();
    final img = await pic.toImage(sheetW.toInt(), sheetH.toInt());
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    return _save('${tag}_backdrops.png', bytes!.buffer.asUint8List());
  }

  /// Renders a high-density **Patch Batch QA Sheet**: one row per style with
  /// `[Patch Card | Live Front (White) | Live Front (Silk)]`.
  static Future<File> renderPatchBatchSheet({
    required String tag,
    required List<PatchStyle> patches,
    Color silkTint = const Color(0xFF83B86C),
  }) async {
    const cellW = 290.0;
    const cellH = 220.0;
    final sheetW = cellW * 3;
    final sheetH = cellH * patches.length;
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    c.drawRect(
      Rect.fromLTWH(0, 0, sheetW, sheetH),
      Paint()..color = const Color(0xFFF3F5F8),
    );

    for (var r = 0; r < patches.length; r++) {
      final patch = patches[r];
      final panels = <(String, CustomPainter)>[
        ('${patch.label} · Card', PatchVisualPainter(style: patch)),
        (
          'Live Front (White)',
          CompositeBlousePainter(
            view: CompositeViewMode.front,
            family: BlouseFamily.threeDart,
            opening: BlouseOpening.frontOpen,
            hasPatti: true,
            sleeveStyle: BasicSleeveStyle.short,
            frontNeckStyle: BasicNeckStyle.round,
            backNeckStyle: BasicNeckStyle.uDeep,
            patchStyle: patch,
          ),
        ),
        (
          'Live Front (Silk)',
          CompositeBlousePainter(
            view: CompositeViewMode.front,
            family: BlouseFamily.threeDart,
            opening: BlouseOpening.frontOpen,
            hasPatti: true,
            sleeveStyle: BasicSleeveStyle.short,
            frontNeckStyle: BasicNeckStyle.round,
            backNeckStyle: BasicNeckStyle.uDeep,
            patchStyle: patch,
            baseColor: silkTint,
          ),
        ),
      ];
      for (var col = 0; col < panels.length; col++) {
        final origin = Offset(col * cellW + 10, r * cellH + 10);
        final inner = Size(cellW - 20, cellH - 36);
        c.drawRRect(
          RRect.fromRectAndRadius(origin & inner, const Radius.circular(10)),
          Paint()..color = Colors.white,
        );
        c.save();
        c.translate(origin.dx, origin.dy);
        panels[col].$2.paint(c, inner);
        c.restore();
        _drawLabel(
          c,
          panels[col].$1,
          Offset(origin.dx + 8, origin.dy + inner.height + 4),
          fontSize: 10.5,
        );
      }
    }

    final pic = rec.endRecording();
    final img = await pic.toImage(sheetW.toInt(), sheetH.toInt());
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    return _save('${tag}_patches.png', bytes!.buffer.asUint8List());
  }

  static Path _contourToPath(ContourPath contour, Offset Function(Vec2) toPt) {
    final p = Path();
    var first = true;
    for (final seg in contour.segments) {
      if (first) {
        final s = toPt(seg.start);
        p.moveTo(s.dx, s.dy);
        first = false;
      }
      if (seg is LineSegment) {
        final e = toPt(seg.end);
        p.lineTo(e.dx, e.dy);
      } else if (seg is CubicSegment) {
        final b = seg.curve;
        final c1 = toPt(b.p1);
        final c2 = toPt(b.p2);
        final e = toPt(b.p3);
        p.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, e.dx, e.dy);
      }
    }
    if (contour.isClosed) p.close();
    return p;
  }

  static void _drawLabel(
    Canvas canvas,
    String text,
    Offset offset, {
    double fontSize = 11.5,
    Color color = const Color(0xFF142F4D),
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 400);
    tp.paint(canvas, offset);
  }

  static Future<File> _save(String filename, List<int> bytes) async {
    final file = File('$outDir\\$filename');
    file.parent.createSync(recursive: true);
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }
}
