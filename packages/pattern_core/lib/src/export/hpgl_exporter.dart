import 'dart:math' as math;

import '../ir/annotations.dart';
import '../ir/contour_path.dart';
import '../ir/pattern_document.dart';
import '../math/units.dart';
import '../math/vec2.dart';
import 'svg_exporter.dart';

/// Exports a [PatternDocument] as an HPGL `.plt` cutting/plotting file with
/// guaranteed non-negative coordinates, pen separation (`SP1` Cut, `SP2` Stitch/Mark),
/// and balanced `PU`/`PD` motion commands.
VectorExportResult exportPatternToHpgl(
  PatternDocument doc, {
  VectorExportOptions options = const VectorExportOptions(),
}) {
  final tol = options.flattenToleranceMm.clamp(0.01, 5.0);
  // Annotation-aware bounding box guarantees all shifted coords are >= 0
  // WITHOUT distorting geometry via per-point clamping.
  final box = exportBoundingBox(doc, options.paddingMm);
  final b = StringBuffer()
    ..write('IN;')
    ..write('VS30;');

  int u(double mm) => (mm * kHpglUnitsPerMm).round();
  int ux(double wx) => u(wx - box.minX);
  int uy(double wy) => u(wy - box.minY);

  var entities = 0;
  var totalCutLen = 0.0;

  void emitLine(Vec2 a, Vec2 z) {
    b.write('PU${ux(a.x)},${uy(a.y)};');
    b.write('PD${ux(z.x)},${uy(z.y)};');
    entities++;
  }

  void emitContour(ContourPath contour) {
    final pts = contour.flatten(maxErrorMm: tol);
    if (pts.length < 2) return;
    final isAlreadyClosed = pts.last.distanceTo(pts.first) <= 0.05;
    b.write('PU${ux(pts.first.x)},${uy(pts.first.y)};');
    b.write('PD');
    for (var i = 1; i < pts.length; i++) {
      if (i > 1) b.write(',');
      b.write('${ux(pts[i].x)},${uy(pts[i].y)}');
    }
    if (contour.isClosed && !isAlreadyClosed) {
      b.write(',${ux(pts.first.x)},${uy(pts.first.y)}');
    }
    b.write(';');
    entities++;
  }

  // Pen 1: Cut contours + internal cutouts
  if (options.includeCut) {
    b.write('SP1;');
    for (final p in doc.pieces) {
      emitContour(p.cutContour);
      totalCutLen += p.cutContour.arcLength();
      for (final hole in p.internalCutouts) {
        emitContour(hole);
        totalCutLen += hole.arcLength();
      }
    }
  }

  // Pen 2: Stitch lines, darts, drill holes, notches, grainlines, fold edges, labels
  b.write('SP2;');
  for (final p in doc.pieces) {
    if (options.includeStitch && p.stitchContour != null) {
      emitContour(p.stitchContour!);
    }
    if (options.includeDarts) {
      for (final d in p.darts) {
        emitLine(d.legStart, d.apex);
        emitLine(d.legEnd, d.apex);
      }
    }
    if (options.includeDrill) {
      for (final dh in p.drillHoles) {
        const r = 1.2;
        emitLine(dh - const Vec2(r, 0), dh + const Vec2(r, 0));
        emitLine(dh - const Vec2(0, r), dh + const Vec2(0, r));
      }
    }
    if (options.includeNotches) {
      for (final n in p.notches) {
        final tip = n.position + n.inwardNormal * n.depthMm;
        final tang = Vec2(-n.inwardNormal.y, n.inwardNormal.x);
        if (n.style == NotchStyle.double) {
          emitLine(n.position + tang * 2.0, tip + tang * 2.0);
          emitLine(n.position - tang * 2.0, tip - tang * 2.0);
        } else if (n.style == NotchStyle.centerTick) {
          emitLine(n.position, tip);
          emitLine(tip + tang * 2.2, tip - tang * 2.2);
        } else {
          emitLine(n.position, tip);
        }
      }
    }
    if (options.includeGrain && p.grainline != null) {
      emitLine(p.grainline!.start, p.grainline!.end);
    }
    if (options.includeFold) {
      for (final f in p.foldEdges) {
        emitLine(f.start, f.end);
      }
    }
    if (options.includeLabels) {
      final pos = p.labelPosition ?? p.boundingBox().center;
      final safeName = p.name
          .replaceAll(RegExp(r'[^\x20-\x7E]'), '')
          .replaceAll('\x03', '');
      if (safeName.isNotEmpty) {
        b.write('PU${ux(pos.x)},${uy(pos.y)};SI0.20,0.35;LB$safeName\x03;');
        entities++;
      }
    }
  }

  b.write('PU0,0;SP0;');

  return VectorExportResult(
    content: b.toString(),
    extension: 'plt',
    mimeType: 'application/vnd.hp-hpgl',
    entityCount: entities,
    totalCutLengthMm: totalCutLen,
    widthMm: math.max(1.0, box.width),
    heightMm: math.max(1.0, box.height),
  );
}
