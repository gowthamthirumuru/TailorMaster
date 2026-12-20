import 'dart:math' as math;

import '../ir/annotations.dart';
import '../ir/contour_path.dart';
import '../ir/pattern_document.dart';
import '../math/polygon_ops.dart';
import '../math/vec2.dart';

/// Shared layer-filtering options for vector exporters (`.svg`, `.dxf`, `.plt`).
class VectorExportOptions {
  const VectorExportOptions({
    this.includeCut = true,
    this.includeStitch = true,
    this.includeDarts = true,
    this.includeNotches = true,
    this.includeGrain = true,
    this.includeFold = true,
    this.includeLabels = true,
    this.includeDrill = true,
    this.flattenToleranceMm = 0.1,
    this.paddingMm = 15.0,
  });

  final bool includeCut;
  final bool includeStitch;
  final bool includeDarts;
  final bool includeNotches;
  final bool includeGrain;
  final bool includeFold;
  final bool includeLabels;
  final bool includeDrill;
  final double flattenToleranceMm;
  final double paddingMm;
}

/// Result bundle containing serialized content and cut/complexity metrics.
class VectorExportResult {
  const VectorExportResult({
    required this.content,
    required this.extension,
    required this.mimeType,
    required this.entityCount,
    required this.totalCutLengthMm,
    required this.widthMm,
    required this.heightMm,
  });

  final String content;
  final String extension;
  final String mimeType;
  final int entityCount;
  final double totalCutLengthMm;
  final double widthMm;
  final double heightMm;
}

/// Computes the combined bounding box including piece contours AND annotations.
BoundingBox exportBoundingBox(PatternDocument doc, double paddingMm) {
  var box = doc.boundingBox();
  for (final p in doc.pieces) {
    if (p.stitchContour != null && !p.stitchContour!.isEmpty) {
      box = box.union(p.stitchContour!.boundingBox());
    }
    for (final h in p.internalCutouts) {
      if (!h.isEmpty) box = box.union(h.boundingBox());
    }
    for (final n in p.notches) {
      final tip = n.position + n.inwardNormal * n.depthMm;
      box = box.union(
        BoundingBox(
          minX: math.min(n.position.x, tip.x),
          minY: math.min(n.position.y, tip.y),
          maxX: math.max(n.position.x, tip.x),
          maxY: math.max(n.position.y, tip.y),
        ),
      );
    }
    for (final dh in p.drillHoles) {
      const r = 1.2;
      box = box.union(
        BoundingBox(
          minX: dh.x - r,
          minY: dh.y - r,
          maxX: dh.x + r,
          maxY: dh.y + r,
        ),
      );
    }
    if (p.grainline != null) {
      final g = p.grainline!;
      box = box.union(
        BoundingBox(
          minX: math.min(g.start.x, g.end.x),
          minY: math.min(g.start.y, g.end.y),
          maxX: math.max(g.start.x, g.end.x),
          maxY: math.max(g.start.y, g.end.y),
        ),
      );
    }
    for (final d in p.darts) {
      box = box.union(BoundingBox.fromPoints([d.legStart, d.apex, d.legEnd]));
    }
    for (final fold in p.foldEdges) {
      box = box.union(BoundingBox.fromPoints([fold.start, fold.end]));
    }
    if (p.labelPosition != null) {
      box = box.union(BoundingBox.fromPoints([p.labelPosition!]));
    }
  }
  return box.expand(math.max(0.0, paddingMm));
}

/// Exports a [PatternDocument] as a true-scale 1:1 millimeter XML SVG document
/// ready for Inkscape, Cricut Design Space, Adobe Illustrator, or laser cutters.
VectorExportResult exportPatternToSvg(
  PatternDocument doc, {
  VectorExportOptions options = const VectorExportOptions(),
}) {
  final tol = options.flattenToleranceMm.clamp(0.01, 5.0);
  final box = exportBoundingBox(doc, options.paddingMm);
  final w = math.max(1.0, box.width);
  final h = math.max(1.0, box.height);

  String f(double v) => v.toStringAsFixed(3);
  double sx(double wx) => wx - box.minX;
  double sy(double wy) => box.maxY - wy; // Flip Y up -> SVG Y down.

  String pathData(ContourPath contour) {
    final pts = contour.flatten(maxErrorMm: tol);
    if (pts.isEmpty) return '';
    final b = StringBuffer()
      ..write('M ${f(sx(pts.first.x))} ${f(sy(pts.first.y))}');
    final end =
        contour.isClosed &&
            pts.length >= 2 &&
            pts.last.distanceTo(pts.first) <= 0.05
        ? pts.length - 1
        : pts.length;
    for (var i = 1; i < end; i++) {
      b.write(' L ${f(sx(pts[i].x))} ${f(sy(pts[i].y))}');
    }
    if (contour.isClosed) b.write(' Z');
    return b.toString();
  }

  final buf = StringBuffer()
    ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
    ..writeln(
      '<svg xmlns="http://www.w3.org/2000/svg" '
      'width="${f(w)}mm" height="${f(h)}mm" '
      'viewBox="0 0 ${f(w)} ${f(h)}">',
    )
    ..writeln('  <title>${_xmlEsc(doc.title)}</title>');

  var entities = 0;
  var totalCutLen = 0.0;

  if (options.includeCut) {
    buf.writeln(
      '  <g id="layer-cut" fill="none" stroke="#0F172A" stroke-width="0.4">',
    );
    for (final p in doc.pieces) {
      final d = pathData(p.cutContour);
      if (d.isNotEmpty) {
        buf.writeln('    <path id="${_xmlEsc(p.id)}_cut" d="$d"/>');
        totalCutLen += p.cutContour.arcLength();
        entities++;
      }
    }
    buf.writeln('  </g>');

    // Keep internal cutouts in their own ASTM-aligned layer group.
    final hasCutouts = doc.pieces.any((p) => p.internalCutouts.isNotEmpty);
    if (hasCutouts) {
      buf.writeln(
        '  <g id="layer-cutouts" fill="none" stroke="#B91C1C" stroke-width="0.35">',
      );
      for (final p in doc.pieces) {
        for (var i = 0; i < p.internalCutouts.length; i++) {
          final hole = p.internalCutouts[i];
          final hd = pathData(hole);
          if (hd.isNotEmpty) {
            buf.writeln('    <path id="${_xmlEsc(p.id)}_cutout_$i" d="$hd"/>');
            totalCutLen += hole.arcLength();
            entities++;
          }
        }
      }
      buf.writeln('  </g>');
    }
  }

  if (options.includeStitch) {
    buf.writeln(
      '  <g id="layer-stitch" fill="none" stroke="#2F55D4" '
      'stroke-width="0.3" stroke-dasharray="2.5 1.5">',
    );
    for (final p in doc.pieces) {
      if (p.stitchContour == null) continue;
      final d = pathData(p.stitchContour!);
      if (d.isNotEmpty) {
        buf.writeln('    <path id="${_xmlEsc(p.id)}_stitch" d="$d"/>');
        entities++;
      }
    }
    buf.writeln('  </g>');
  }

  if (options.includeFold) {
    buf.writeln(
      '  <g id="layer-fold" fill="none" stroke="#B91C1C" '
      'stroke-width="0.45" stroke-dasharray="4 1.5 1 1.5">',
    );
    for (final p in doc.pieces) {
      for (final fold in p.foldEdges) {
        buf.writeln(
          '    <line x1="${f(sx(fold.start.x))}" y1="${f(sy(fold.start.y))}" '
          'x2="${f(sx(fold.end.x))}" y2="${f(sy(fold.end.y))}"/>',
        );
        entities++;
      }
    }
    buf.writeln('  </g>');
  }

  if (options.includeDarts) {
    buf.writeln(
      '  <g id="layer-darts" fill="none" stroke="#B45309" stroke-width="0.35">',
    );
    for (final p in doc.pieces) {
      for (final dart in p.darts) {
        buf.writeln(
          '    <polyline points="'
          '${f(sx(dart.legStart.x))},${f(sy(dart.legStart.y))} '
          '${f(sx(dart.apex.x))},${f(sy(dart.apex.y))} '
          '${f(sx(dart.legEnd.x))},${f(sy(dart.legEnd.y))}"/>',
        );
        entities++;
        if (dart.stitchStopPoint != null) {
          final stop = dart.stitchStopPoint!;
          buf.writeln(
            '    <circle cx="${f(sx(stop.x))}" cy="${f(sy(stop.y))}" r="0.9" fill="#B45309"/>',
          );
          entities++;
        }
      }
    }
    buf.writeln('  </g>');
  }

  if (options.includeDrill) {
    final hasDrill = doc.pieces.any((p) => p.drillHoles.isNotEmpty);
    if (hasDrill) {
      buf.writeln(
        '  <g id="layer-drill" fill="none" stroke="#9333EA" stroke-width="0.35">',
      );
      for (final p in doc.pieces) {
        for (final hole in p.drillHoles) {
          buf.writeln(
            '    <circle cx="${f(sx(hole.x))}" cy="${f(sy(hole.y))}" r="1.2"/>',
          );
          entities++;
        }
      }
      buf.writeln('  </g>');
    }
  }

  if (options.includeNotches) {
    buf.writeln(
      '  <g id="layer-notches" fill="none" stroke="#0F172A" stroke-width="0.35">',
    );
    for (final p in doc.pieces) {
      for (final n in p.notches) {
        final tip = n.position + n.inwardNormal * n.depthMm;
        final tang = Vec2(-n.inwardNormal.y, n.inwardNormal.x);
        if (n.style == NotchStyle.double) {
          for (final off in [tang * 2.0, tang * -2.0]) {
            buf.writeln(
              '    <line x1="${f(sx(n.position.x + off.x))}" y1="${f(sy(n.position.y + off.y))}" '
              'x2="${f(sx(tip.x + off.x))}" y2="${f(sy(tip.y + off.y))}"/>',
            );
            entities++;
          }
        } else if (n.style == NotchStyle.centerTick) {
          buf.writeln(
            '    <line x1="${f(sx(n.position.x))}" y1="${f(sy(n.position.y))}" '
            'x2="${f(sx(tip.x))}" y2="${f(sy(tip.y))}"/>',
          );
          final capA = tip + tang * 2.2;
          final capB = tip - tang * 2.2;
          buf.writeln(
            '    <line x1="${f(sx(capA.x))}" y1="${f(sy(capA.y))}" '
            'x2="${f(sx(capB.x))}" y2="${f(sy(capB.y))}"/>',
          );
          entities += 2;
        } else {
          buf.writeln(
            '    <line x1="${f(sx(n.position.x))}" y1="${f(sy(n.position.y))}" '
            'x2="${f(sx(tip.x))}" y2="${f(sy(tip.y))}"/>',
          );
          entities++;
        }
      }
    }
    buf.writeln('  </g>');
  }

  if (options.includeGrain) {
    buf.writeln(
      '  <g id="layer-grain" fill="none" stroke="#0F766E" stroke-width="0.35">',
    );
    for (final p in doc.pieces) {
      if (p.grainline == null) continue;
      final g = p.grainline!;
      buf.writeln(
        '    <line x1="${f(sx(g.start.x))}" y1="${f(sy(g.start.y))}" '
        'x2="${f(sx(g.end.x))}" y2="${f(sy(g.end.y))}"/>',
      );
      entities++;
      final dir = g.end - g.start;
      final len = dir.length;
      if (len > 10.0) {
        final u = dir / len;
        final n = Vec2(-u.y, u.x);
        // Arrowheads at both ends
        for (final sign in [1.0, -1.0]) {
          final tip = sign > 0 ? g.end : g.start;
          final back = tip - u * (4.0 * sign);
          final left = back + n * 2.0;
          final right = back - n * 2.0;
          buf.writeln(
            '    <polyline points="'
            '${f(sx(left.x))},${f(sy(left.y))} '
            '${f(sx(tip.x))},${f(sy(tip.y))} '
            '${f(sx(right.x))},${f(sy(right.y))}"/>',
          );
          entities++;
        }
      }
    }
    buf.writeln('  </g>');
  }

  if (options.includeLabels) {
    buf.writeln(
      '  <g id="layer-labels" fill="#162A46" font-family="sans-serif" '
      'font-size="6" text-anchor="middle">',
    );
    for (final p in doc.pieces) {
      final pos = p.labelPosition ?? p.boundingBox().center;
      buf.writeln(
        '    <text x="${f(sx(pos.x))}" y="${f(sy(pos.y))}">${_xmlEsc(p.name)}</text>',
      );
      buf.writeln(
        '    <text x="${f(sx(pos.x))}" y="${f(sy(pos.y - 7.0))}" font-size="4">${_xmlEsc(p.cutInstruction)}</text>',
      );
      entities += 2;
    }
    buf.writeln('  </g>');
  }

  buf.writeln('</svg>');

  return VectorExportResult(
    content: buf.toString(),
    extension: 'svg',
    mimeType: 'image/svg+xml',
    entityCount: entities,
    totalCutLengthMm: totalCutLen,
    widthMm: w,
    heightMm: h,
  );
}

String _xmlEsc(String s) => s
    .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]'), '')
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&apos;');
