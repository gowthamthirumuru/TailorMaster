import 'dart:math' as math;

import '../ir/annotations.dart';
import '../ir/contour_path.dart';
import '../ir/pattern_document.dart';
import '../math/vec2.dart';
import 'svg_exporter.dart';

/// Exports a [PatternDocument] as an AutoCAD R12 / AAMA **ASTM D6673** layered
/// ASCII DXF file in exact millimeters (`$MEASUREMENT = 1`).
///
/// Official ASTM D6673 Layer Mapping:
/// - `1`  Cut Perimeter (+ piece label / cut instruction text)
/// - `4`  Notches
/// - `7`  Grainline
/// - `8`  Internal Lines / Darts / Fold Edges
/// - `11` Internal Cutouts
/// - `13` Drill Holes (Bust Apex)
/// - `14` Stitch / Seam Line
VectorExportResult exportPatternToDxf(
  PatternDocument doc, {
  VectorExportOptions options = const VectorExportOptions(),
}) {
  final tol = options.flattenToleranceMm.clamp(0.01, 5.0);
  final box = exportBoundingBox(doc, options.paddingMm);
  final b = StringBuffer();
  String f(double v) => v.toStringAsFixed(4);
  double ox(double x) => x - box.minX;
  double oy(double y) => y - box.minY;

  void pair(int code, Object value) {
    b.writeln(code);
    b.writeln(value);
  }

  void lineEntity(String layer, Vec2 a, Vec2 z) {
    pair(0, 'LINE');
    pair(8, layer);
    pair(10, f(ox(a.x)));
    pair(20, f(oy(a.y)));
    pair(30, '0.0');
    pair(11, f(ox(z.x)));
    pair(21, f(oy(z.y)));
    pair(31, '0.0');
  }

  void polylineEntity(String layer, ContourPath contour) {
    final raw = contour.flatten(maxErrorMm: tol);
    if (raw.length < 2) return;
    // Closed DXF POLYLINE (flag 70=1) implicitly connects last->first; strip
    // duplicate closing vertex so CAD/cutter software does not cut twice.
    final pts =
        contour.isClosed &&
            raw.length >= 3 &&
            raw.last.distanceTo(raw.first) <= 0.05
        ? raw.sublist(0, raw.length - 1)
        : raw;
    pair(0, 'POLYLINE');
    pair(8, layer);
    pair(66, 1);
    pair(70, contour.isClosed ? 1 : 0);
    for (final p in pts) {
      pair(0, 'VERTEX');
      pair(8, layer);
      pair(10, f(ox(p.x)));
      pair(20, f(oy(p.y)));
      pair(30, '0.0');
    }
    pair(0, 'SEQEND');
    pair(8, layer);
  }

  // HEADER (strict AutoCAD R12 / AC1009 metric header)
  pair(0, 'SECTION');
  pair(2, 'HEADER');
  pair(9, r'$ACADVER');
  pair(1, 'AC1009');
  pair(9, r'$MEASUREMENT');
  pair(70, 1); // Metric (millimeters)
  pair(0, 'ENDSEC');

  // TABLES (declare LTYPE + all 7 ASTM D6673 layers cleanly)
  pair(0, 'SECTION');
  pair(2, 'TABLES');
  pair(0, 'TABLE');
  pair(2, 'LTYPE');
  pair(70, 1);
  pair(0, 'LTYPE');
  pair(2, 'CONTINUOUS');
  pair(70, 0);
  pair(3, 'Solid line');
  pair(72, 65);
  pair(73, 0);
  pair(40, '0.0');
  pair(0, 'ENDTAB');
  pair(0, 'TABLE');
  pair(2, 'LAYER');
  const layers = [
    (name: '1', color: 7), // Cut + Text (Black/White)
    (name: '4', color: 3), // Notches (Green)
    (name: '7', color: 4), // Grainline (Cyan)
    (name: '8', color: 30), // Internal / Darts / Fold (Orange)
    (name: '11', color: 1), // Internal Cutouts (Red)
    (name: '13', color: 6), // Drill Holes (Magenta)
    (name: '14', color: 5), // Stitch Line (Blue)
  ];
  pair(70, layers.length);
  for (final l in layers) {
    pair(0, 'LAYER');
    pair(2, l.name);
    pair(70, 0);
    pair(62, l.color);
    pair(6, 'CONTINUOUS');
  }
  pair(0, 'ENDTAB');
  pair(0, 'ENDSEC');

  // ENTITIES
  pair(0, 'SECTION');
  pair(2, 'ENTITIES');

  var entities = 0;
  var totalCutLen = 0.0;

  for (final p in doc.pieces) {
    if (options.includeCut) {
      polylineEntity('1', p.cutContour);
      totalCutLen += p.cutContour.arcLength();
      entities++;
      for (final hole in p.internalCutouts) {
        polylineEntity('11', hole);
        totalCutLen += hole.arcLength();
        entities++;
      }
    }

    if (options.includeStitch && p.stitchContour != null) {
      polylineEntity('14', p.stitchContour!);
      entities++;
    }

    if (options.includeFold) {
      for (final fold in p.foldEdges) {
        lineEntity('8', fold.start, fold.end);
        entities++;
      }
    }

    if (options.includeDarts) {
      for (final dart in p.darts) {
        lineEntity('8', dart.legStart, dart.apex);
        lineEntity('8', dart.legEnd, dart.apex);
        entities += 2;
      }
    }

    if (options.includeDrill) {
      for (final hole in p.drillHoles) {
        pair(0, 'POINT');
        pair(8, '13');
        pair(10, f(ox(hole.x)));
        pair(20, f(oy(hole.y)));
        pair(30, '0.0');
        entities++;
      }
    }

    if (options.includeNotches) {
      for (final n in p.notches) {
        final tip = n.position + n.inwardNormal * n.depthMm;
        final tang = Vec2(-n.inwardNormal.y, n.inwardNormal.x);
        if (n.style == NotchStyle.double) {
          lineEntity('4', n.position + tang * 2.0, tip + tang * 2.0);
          lineEntity('4', n.position - tang * 2.0, tip - tang * 2.0);
          entities += 2;
        } else if (n.style == NotchStyle.centerTick) {
          lineEntity('4', n.position, tip);
          lineEntity('4', tip + tang * 2.2, tip - tang * 2.2);
          entities += 2;
        } else {
          lineEntity('4', n.position, tip);
          entities++;
        }
      }
    }

    if (options.includeGrain && p.grainline != null) {
      lineEntity('7', p.grainline!.start, p.grainline!.end);
      entities++;
    }

    if (options.includeLabels) {
      final pos = p.labelPosition ?? p.boundingBox().center;
      pair(0, 'TEXT');
      pair(8, '1'); // ASTM D6673 Layer 1 holds piece text labels.
      pair(10, f(ox(pos.x)));
      pair(20, f(oy(pos.y)));
      pair(30, '0.0');
      pair(40, '6.0');
      pair(1, p.name);
      pair(0, 'TEXT');
      pair(8, '1');
      pair(10, f(ox(pos.x)));
      pair(20, f(oy(pos.y - 7.5)));
      pair(30, '0.0');
      pair(40, '4.0');
      pair(1, p.cutInstruction);
      entities += 2;
    }
  }

  pair(0, 'ENDSEC');
  pair(0, 'EOF');

  return VectorExportResult(
    content: b.toString(),
    extension: 'dxf',
    mimeType: 'application/dxf',
    entityCount: entities,
    totalCutLengthMm: totalCutLen,
    widthMm: math.max(1.0, box.width),
    heightMm: math.max(1.0, box.height),
  );
}
