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
  final box = doc.boundingBox().expand(options.paddingMm);
  final b = StringBuffer()
    ..write('IN;')
    ..write('VS30;');

  int u(double mm) => math.max(0, (mm * kHpglUnitsPerMm).round());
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
    final pts = contour.flatten(maxErrorMm: options.flattenToleranceMm);
    if (pts.length < 2) return;
    b.write('PU${ux(pts.first.x)},${uy(pts.first.y)};');
    b.write('PD');
    for (var i = 1; i < pts.length; i++) {
      if (i > 1) b.write(',');
      b.write('${ux(pts[i].x)},${uy(pts[i].y)}');
    }
    if (contour.isClosed) {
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

  // Pen 2: Stitch lines, darts, notches, grainlines, fold edges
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
    if (options.includeNotches) {
      for (final n in p.notches) {
        final tip = n.position + n.inwardNormal * n.depthMm;
        final tang = Vec2(-n.inwardNormal.y, n.inwardNormal.x);
        if (n.style == NotchStyle.double) {
          emitLine(n.position + tang * 2.0, tip + tang * 2.0);
          emitLine(n.position - tang * 2.0, tip - tang * 2.0);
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
