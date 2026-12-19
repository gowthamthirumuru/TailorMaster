import 'dart:math' as math;

import 'package:meta/meta.dart';

import '../ir/annotations.dart';
import '../ir/pattern_document.dart';
import '../ir/pattern_piece.dart';
import '../math/units.dart';
import '../math/vec2.dart';

/// Standard fabric & wide-format plotter roll widths.
enum FabricRollWidth {
  roll24In('24" Plotter', 609.6),
  a0('A0 (841 mm)', 841.0),
  cloth36In('36" Cotton', 914.4),
  cloth44In('44" Saree / Silk', 1117.6),
  cloth60In('60" Wide', 1524.0);

  const FabricRollWidth(this.label, this.widthMm);
  final String label;
  final double widthMm;
}

/// One placed piece rectangle inside a nested roll layout.
@immutable
class PlacedPiece {
  const PlacedPiece({
    required this.piece,
    required this.positionMm,
    required this.widthMm,
    required this.heightMm,
    required this.rotated90,
  });

  final PatternPiece piece;

  /// Bottom-left corner inside the roll coordinate system `(0..rollW, 0..usedLen)`.
  final Vec2 positionMm;
  final double widthMm;
  final double heightMm;
  final bool rotated90;

  /// Returns the transformed [PatternPiece] ready to render directly in roll coords.
  PatternPiece toWorldPiece() {
    final base = rotated90 ? piece.rotated(math.pi / 2.0) : piece;
    final b = base.boundingBox();
    return base.translated(positionMm - Vec2(b.minX, b.minY));
  }
}

/// Output of the shelf-based fabric nesting & yardage estimator.
@immutable
class NestedLayout {
  const NestedLayout({
    required this.rollWidthMm,
    required this.usedLengthMm,
    required this.marginMm,
    required this.gapMm,
    required this.placed,
    required this.efficiencyPercent,
  });

  final double rollWidthMm;
  final double usedLengthMm;
  final double marginMm;
  final double gapMm;
  final List<PlacedPiece> placed;
  final double efficiencyPercent;

  /// Estimated main fabric meterage rounded up to the nearest `0.05 m`
  /// (includes a 5% cutting/shrinkage buffer).
  double get estimatedMainMeters {
    final raw = (usedLengthMm / 1000.0) * 1.05;
    return ((raw / 0.05).ceil() * 0.05).clamp(0.5, 10.0);
  }

  /// Estimated cotton lining (`asthar`) meterage.
  double get estimatedLiningMeters => estimatedMainMeters;

  List<PatternPiece> toWorldPieces() =>
      placed.map((p) => p.toWorldPiece()).toList(growable: false);
}

/// Packs all pieces in [document] onto a roll of width [rollWidthMm] using
/// a deterministic height-sorted shelf packing algorithm.
///
/// Pieces on `GrainType.straight` may rotate 90° only if [allowRotateStraight]
/// is true; `45° BIAS` pieces keep their authored orientation so grain stays true.
NestedLayout nestPatternForRoll(
  PatternDocument document, {
  double rollWidthMm = 914.4,
  double marginMm = 15.0,
  double gapMm = 12.0,
  bool allowRotateStraight = false,
}) {
  final usableW = math.max(100.0, rollWidthMm - 2 * marginMm);

  // Sort tallest first for tighter shelf efficiency.
  final sorted = [...document.pieces]
    ..sort((a, b) {
      final bh = b.boundingBox().height.compareTo(a.boundingBox().height);
      if (bh != 0) return bh;
      return b.boundingBox().width.compareTo(a.boundingBox().width);
    });

  final placed = <PlacedPiece>[];
  var cursorX = marginMm;
  var cursorY = marginMm;
  var shelfH = 0.0;
  var pieceAreaSum = 0.0;

  for (final piece in sorted) {
    final box = piece.boundingBox();
    var w = box.width;
    var h = box.height;
    var rotated = false;

    final canRotate =
        allowRotateStraight && piece.grainType == GrainType.straight;
    if (w > usableW && canRotate && h <= usableW) {
      final tmp = w;
      w = h;
      h = tmp;
      rotated = true;
    }

    if (cursorX + w > marginMm + usableW && cursorX > marginMm) {
      // Advance to next shelf
      cursorX = marginMm;
      cursorY += shelfH + gapMm;
      shelfH = 0.0;
    }

    placed.add(
      PlacedPiece(
        piece: piece,
        positionMm: Vec2(cursorX, cursorY),
        widthMm: w,
        heightMm: h,
        rotated90: rotated,
      ),
    );
    cursorX += w + gapMm;
    if (h > shelfH) shelfH = h;
    pieceAreaSum += w * h;
  }

  final usedLen = placed.isEmpty ? inchToMm(10) : cursorY + shelfH + marginMm;
  final totalRollArea = math.max(1.0, rollWidthMm * usedLen);
  final eff = ((pieceAreaSum / totalRollArea) * 100.0).clamp(0.0, 100.0);

  return NestedLayout(
    rollWidthMm: rollWidthMm,
    usedLengthMm: usedLen,
    marginMm: marginMm,
    gapMm: gapMm,
    placed: List.unmodifiable(placed),
    efficiencyPercent: eff,
  );
}
