import 'dart:math' as math;

import 'package:meta/meta.dart';

import '../ir/pattern_document.dart';
import '../ir/pattern_piece.dart';
import '../math/polygon_ops.dart';
import '../math/units.dart';
import '../math/vec2.dart';

/// Supported sheet sizes for tiled home/office PDF printing.
enum PdfPaperSize {
  a4('A4', 210.0, 297.0),
  a3('A3', 297.0, 420.0),
  letter('Letter', 215.9, 279.4);

  const PdfPaperSize(this.label, this.shortSideMm, this.longSideMm);

  final String label;
  final double shortSideMm;
  final double longSideMm;

  double get shortSidePt => mmToPt(shortSideMm);
  double get longSidePt => mmToPt(longSideMm);
}

/// Orientation selection for the tiled grid optimizer.
enum PdfOrientation { auto, portrait, landscape }

/// Configuration for planning a true-scale tiled PDF layout.
@immutable
class PdfTilePlanConfig {
  const PdfTilePlanConfig({
    this.paperSize = PdfPaperSize.a4,
    this.orientation = PdfOrientation.auto,
    this.marginMm = 12.0,
    this.overlapMm = 10.0,
    this.suppressBlankTiles = true,
    this.paddingMm = 8.0,
  });

  final PdfPaperSize paperSize;
  final PdfOrientation orientation;
  final double marginMm;
  final double overlapMm;
  final bool suppressBlankTiles;
  final double paddingMm;

  PdfTilePlanConfig copyWith({
    PdfPaperSize? paperSize,
    PdfOrientation? orientation,
    double? marginMm,
    double? overlapMm,
    bool? suppressBlankTiles,
    double? paddingMm,
  }) => PdfTilePlanConfig(
    paperSize: paperSize ?? this.paperSize,
    orientation: orientation ?? this.orientation,
    marginMm: marginMm ?? this.marginMm,
    overlapMm: overlapMm ?? this.overlapMm,
    suppressBlankTiles: suppressBlankTiles ?? this.suppressBlankTiles,
    paddingMm: paddingMm ?? this.paddingMm,
  );
}

/// One sheet tile in a tiled true-scale PDF grid.
@immutable
class PdfTile {
  const PdfTile({
    required this.row,
    required this.col,
    required this.worldBounds,
    required this.trimBounds,
    required this.isBlank,
    this.printIndex,
  });

  /// Zero-based row from top (`0` = top row of assembly map).
  final int row;

  /// Zero-based column from left (`0` = leftmost column).
  final int col;

  /// Full printable world region covered by this page (includes overlap).
  final BoundingBox worldBounds;

  /// Logical non-overlapping join window aligned to the registration crosses.
  final BoundingBox trimBounds;

  /// True if no pattern contours or annotations intersect this tile.
  final bool isBlank;

  /// 1-based sheet number among printed tiles (`null` if suppressed blank).
  final int? printIndex;

  /// Human-friendly grid label (e.g. `R1C1`, `R2C3`).
  String get label => 'R${row + 1}C${col + 1}';

  bool get shouldPrint => printIndex != null;
}

/// Complete true-scale tiling plan ready for PDF vector rendering.
@immutable
class PdfTilePlan {
  const PdfTilePlan({
    required this.paperSize,
    required this.isLandscape,
    required this.pageWidthMm,
    required this.pageHeightMm,
    required this.marginMm,
    required this.overlapMm,
    required this.stepXMm,
    required this.stepYMm,
    required this.totalRows,
    required this.totalCols,
    required this.patternBounds,
    required this.allTiles,
  });

  final PdfPaperSize paperSize;
  final bool isLandscape;
  final double pageWidthMm;
  final double pageHeightMm;
  final double marginMm;
  final double overlapMm;
  final double stepXMm;
  final double stepYMm;
  final int totalRows;
  final int totalCols;
  final BoundingBox patternBounds;
  final List<PdfTile> allTiles;

  double get printableWidthMm => pageWidthMm - 2 * marginMm;
  double get printableHeightMm => pageHeightMm - 2 * marginMm;

  List<PdfTile> get printedTiles =>
      allTiles.where((t) => t.shouldPrint).toList(growable: false);

  int get suppressedBlankCount => allTiles.where((t) => !t.shouldPrint).length;

  /// Returns tile at grid coordinate `(row, col)`, or `null` if out of bounds.
  PdfTile? tileAt(int row, int col) {
    if (row < 0 || row >= totalRows || col < 0 || col >= totalCols) {
      return null;
    }
    return allTiles[row * totalCols + col];
  }
}

/// Plans a minimum-sheet true-scale tiled layout for [document].
///
/// When [PdfTilePlanConfig.orientation] is [PdfOrientation.auto], evaluates both
/// portrait and landscape orientations and selects whichever requires fewer
/// printed pages (ties broken by total grid size, then portrait).
PdfTilePlan planPdfTiles(
  PatternDocument document, {
  PdfTilePlanConfig config = const PdfTilePlanConfig(),
}) {
  if (config.orientation == PdfOrientation.portrait) {
    return _buildPlan(document, config, isLandscape: false);
  }
  if (config.orientation == PdfOrientation.landscape) {
    return _buildPlan(document, config, isLandscape: true);
  }

  final portrait = _buildPlan(document, config, isLandscape: false);
  final landscape = _buildPlan(document, config, isLandscape: true);

  final pCount = portrait.printedTiles.length;
  final lCount = landscape.printedTiles.length;
  if (lCount < pCount) return landscape;
  if (pCount < lCount) return portrait;
  if (landscape.allTiles.length < portrait.allTiles.length) return landscape;
  return portrait;
}

PdfTilePlan _buildPlan(
  PatternDocument document,
  PdfTilePlanConfig config, {
  required bool isLandscape,
}) {
  final pageW = isLandscape
      ? config.paperSize.longSideMm
      : config.paperSize.shortSideMm;
  final pageH = isLandscape
      ? config.paperSize.shortSideMm
      : config.paperSize.longSideMm;

  final margin = config.marginMm.clamp(4.0, 30.0);
  final printableW = math.max(20.0, pageW - 2 * margin);
  final printableH = math.max(20.0, pageH - 2 * margin);
  final overlap = config.overlapMm.clamp(
    0.0,
    math.min(printableW, printableH) * 0.25,
  );

  final stepX = math.max(10.0, printableW - overlap);
  final stepY = math.max(10.0, printableH - overlap);

  final rawBounds = document.pieces.isEmpty
      ? const BoundingBox(minX: 0, minY: 0, maxX: 100, maxY: 100)
      : document.boundingBox();
  final bounds = rawBounds.expand(config.paddingMm);

  final totalCols = bounds.width <= printableW
      ? 1
      : 1 + ((bounds.width - printableW) / stepX).ceil();
  final totalRows = bounds.height <= printableH
      ? 1
      : 1 + ((bounds.height - printableH) / stepY).ceil();

  // Pre-sample piece contours once for fast & accurate blank-tile detection.
  final sampledPieces = [
    for (final p in document.pieces) _SampledPiece.fromPiece(p),
  ];

  // Center the pattern slightly inside the tiled grid so margins feel balanced.
  final gridW = (totalCols - 1) * stepX + printableW;
  final gridH = (totalRows - 1) * stepY + printableH;
  final originLeft = bounds.minX - (gridW - bounds.width) * 0.5;
  final originTop = bounds.maxY + (gridH - bounds.height) * 0.5;

  final halfOv = overlap * 0.5;
  final tiles = <PdfTile>[];
  var nextPrintIndex = 1;

  for (var r = 0; r < totalRows; r++) {
    final maxY = originTop - r * stepY;
    final minY = maxY - printableH;
    final trimTop = r == 0 ? maxY : maxY - halfOv;
    final trimBottom = r == totalRows - 1 ? minY : minY + halfOv;

    for (var c = 0; c < totalCols; c++) {
      final minX = originLeft + c * stepX;
      final maxX = minX + printableW;
      final trimLeft = c == 0 ? minX : minX + halfOv;
      final trimRight = c == totalCols - 1 ? maxX : maxX - halfOv;

      final worldRect = BoundingBox(
        minX: minX,
        minY: minY,
        maxX: maxX,
        maxY: maxY,
      );
      final trimRect = BoundingBox(
        minX: trimLeft,
        minY: trimBottom,
        maxX: trimRight,
        maxY: trimTop,
      );

      final isBlank = !sampledPieces.any((sp) => sp.intersects(worldRect));
      final printIndex = (!isBlank || !config.suppressBlankTiles)
          ? nextPrintIndex++
          : null;

      tiles.add(
        PdfTile(
          row: r,
          col: c,
          worldBounds: worldRect,
          trimBounds: trimRect,
          isBlank: isBlank,
          printIndex: printIndex,
        ),
      );
    }
  }

  return PdfTilePlan(
    paperSize: config.paperSize,
    isLandscape: isLandscape,
    pageWidthMm: pageW,
    pageHeightMm: pageH,
    marginMm: margin,
    overlapMm: overlap,
    stepXMm: stepX,
    stepYMm: stepY,
    totalRows: totalRows,
    totalCols: totalCols,
    patternBounds: rawBounds,
    allTiles: List.unmodifiable(tiles),
  );
}

class _SampledPiece {
  const _SampledPiece({
    required this.box,
    required this.cutPoints,
    required this.extraPoints,
  });

  final BoundingBox box;
  final List<Vec2> cutPoints;
  final List<Vec2> extraPoints;

  factory _SampledPiece.fromPiece(PatternPiece piece) {
    final cutPts = piece.cutContour.flatten(maxErrorMm: 0.5);
    final extra = <Vec2>[
      if (piece.stitchContour != null)
        ...piece.stitchContour!.flatten(maxErrorMm: 1.0),
      for (final hole in piece.internalCutouts)
        ...hole.flatten(maxErrorMm: 1.0),
      for (final l in piece.internalLines) ...l.flatten(maxErrorMm: 1.0),
      for (final fold in piece.foldEdges) ...[fold.start, fold.end],
      for (final n in piece.notches) ...[
        n.position,
        n.position + n.inwardNormal * n.depthMm,
      ],
      for (final dh in piece.drillHoles) dh,
      if (piece.grainline != null) ...[
        piece.grainline!.start,
        piece.grainline!.end,
      ],
      for (final d in piece.darts) ...[d.legStart, d.apex, d.legEnd],
      if (piece.labelPosition != null) piece.labelPosition!,
    ];
    var box = piece.boundingBox();
    for (final pt in extra) {
      box = box.union(
        BoundingBox(minX: pt.x, minY: pt.y, maxX: pt.x, maxY: pt.y),
      );
    }
    return _SampledPiece(box: box, cutPoints: cutPts, extraPoints: extra);
  }

  bool intersects(BoundingBox tileRect) {
    if (box.maxX < tileRect.minX ||
        box.minX > tileRect.maxX ||
        box.maxY < tileRect.minY ||
        box.minY > tileRect.maxY) {
      return false;
    }
    for (final pt in cutPoints) {
      if (tileRect.containsPoint(pt)) return true;
    }
    for (final pt in extraPoints) {
      if (tileRect.containsPoint(pt)) return true;
    }
    for (var i = 0; i < cutPoints.length - 1; i++) {
      final a = cutPoints[i];
      final b = cutPoints[i + 1];
      final segBox = BoundingBox(
        minX: math.min(a.x, b.x),
        minY: math.min(a.y, b.y),
        maxX: math.max(a.x, b.x),
        maxY: math.max(a.y, b.y),
      );
      if (segBox.maxX >= tileRect.minX &&
          segBox.minX <= tileRect.maxX &&
          segBox.maxY >= tileRect.minY &&
          segBox.minY <= tileRect.maxY) {
        if (_segmentIntersectsRect(a, b, tileRect)) return true;
      }
    }
    final center = tileRect.center;
    if (box.containsPoint(center) && _pointInPolygon(center, cutPoints)) {
      return true;
    }
    return false;
  }

  static bool _segmentIntersectsRect(Vec2 a, Vec2 b, BoundingBox r) {
    // Liang-Barsky clip test
    final dx = b.x - a.x;
    final dy = b.y - a.y;
    var t0 = 0.0;
    var t1 = 1.0;

    bool clip(double p, double q) {
      if (p == 0) return q >= 0;
      final t = q / p;
      if (p < 0) {
        if (t > t1) return false;
        if (t > t0) t0 = t;
      } else {
        if (t < t0) return false;
        if (t < t1) t1 = t;
      }
      return true;
    }

    return clip(-dx, a.x - r.minX) &&
        clip(dx, r.maxX - a.x) &&
        clip(-dy, a.y - r.minY) &&
        clip(dy, r.maxY - a.y);
  }

  static bool _pointInPolygon(Vec2 p, List<Vec2> poly) {
    var inside = false;
    for (var i = 0, j = poly.length - 1; i < poly.length; j = i++) {
      final xi = poly[i].x, yi = poly[i].y;
      final xj = poly[j].x, yj = poly[j].y;
      final intersect =
          ((yi > p.y) != (yj > p.y)) &&
          (p.x <
              (xj - xi) * (p.y - yi) / ((yj - yi) == 0 ? 1e-9 : (yj - yi)) +
                  xi);
      if (intersect) inside = !inside;
    }
    return inside;
  }
}
