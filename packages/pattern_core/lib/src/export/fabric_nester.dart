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

/// One physical cut copy placed inside a nested roll layout.
@immutable
class PlacedPiece {
  const PlacedPiece({
    required this.piece,
    required this.positionMm,
    required this.widthMm,
    required this.heightMm,
    required this.rotated90,
    this.copyIndex = 1,
    this.totalCopies = 1,
    this.isMirroredCopy = false,
    this.isUnfoldedOnFold = false,
    this.overflowsRoll = false,
  });

  final PatternPiece piece;

  /// Bottom-left corner inside the roll coordinate system `(0..rollW, 0..usedLen)`.
  final Vec2 positionMm;
  final double widthMm;
  final double heightMm;
  final bool rotated90;
  final int copyIndex;
  final int totalCopies;
  final bool isMirroredCopy;

  /// True when a `isCutOnFold` piece reserves double width for both halves.
  final bool isUnfoldedOnFold;

  /// True when this piece exceeds the usable roll width even after allowed rotation.
  final bool overflowsRoll;

  String get displayName {
    if (isUnfoldedOnFold) return '${piece.name} (Unfolded)';
    if (totalCopies > 1) {
      final tag = isMirroredCopy ? ' Mirror' : '';
      return '${piece.name} ($copyIndex/$totalCopies$tag)';
    }
    return piece.name;
  }

  /// Returns the transformed [PatternPiece] positioned in roll coordinates.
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
    this.overflowingPieceIds = const [],
  });

  final double rollWidthMm;
  final double usedLengthMm;
  final double marginMm;
  final double gapMm;
  final List<PlacedPiece> placed;
  final double efficiencyPercent;

  /// IDs of pieces wider than the usable roll width even after allowed rotation.
  final List<String> overflowingPieceIds;

  bool get hasOverflow => overflowingPieceIds.isNotEmpty;

  /// Estimated main fabric meterage rounded up to the nearest `0.05 m`
  /// (includes a 5% cutting/shrinkage buffer, no artificial upper cap).
  double get estimatedMainMeters {
    final raw = (usedLengthMm / 1000.0) * 1.05;
    return math.max(0.25, (raw / 0.05).ceil() * 0.05);
  }

  /// Estimated cotton lining (`asthar`) meterage.
  double get estimatedLiningMeters => estimatedMainMeters;

  List<PatternPiece> toWorldPieces() =>
      placed.map((p) => p.toWorldPiece()).toList(growable: false);
}

class _NestCandidate {
  const _NestCandidate({
    required this.piece,
    required this.widthMm,
    required this.heightMm,
    required this.polygonAreaMm2,
    required this.copyIndex,
    required this.totalCopies,
    required this.isMirroredCopy,
    required this.isUnfoldedOnFold,
  });

  final PatternPiece piece;
  final double widthMm;
  final double heightMm;
  final double polygonAreaMm2;
  final int copyIndex;
  final int totalCopies;
  final bool isMirroredCopy;
  final bool isUnfoldedOnFold;
}

/// Packs all physical cut pieces in [document] onto a roll of width [rollWidthMm]
/// using a deterministic height-sorted shelf packing algorithm.
///
/// When [expandQuantities] is true (default), respects:
/// - `cutQuantity` (e.g., emits both sleeves, both cross pattis, both cups)
/// - `isMirroredPair` (tags paired copies)
/// - `isCutOnFold` (reserves `2 × half-width` so open-cloth meterage is accurate!)
///
/// Pieces on `GrainType.straight` may rotate 90° only if [allowRotateStraight]
/// is true; `45° BIAS` pieces always keep their authored diagonal orientation.
NestedLayout nestPatternForRoll(
  PatternDocument document, {
  double rollWidthMm = 914.4,
  double marginMm = 15.0,
  double gapMm = 12.0,
  bool allowRotateStraight = false,
  bool expandQuantities = true,
}) {
  final usableW = math.max(100.0, rollWidthMm - 2 * marginMm);
  final candidates = <_NestCandidate>[];

  for (final piece in document.pieces) {
    final box = piece.boundingBox();
    final halfArea = piece.cutContour.signedArea().abs();
    if (!expandQuantities) {
      candidates.add(
        _NestCandidate(
          piece: piece,
          widthMm: box.width,
          heightMm: box.height,
          polygonAreaMm2: halfArea,
          copyIndex: 1,
          totalCopies: 1,
          isMirroredCopy: false,
          isUnfoldedOnFold: false,
        ),
      );
      continue;
    }

    if (piece.isCutOnFold) {
      final fold = piece.foldEdges.firstOrNull;
      final isHorizontalFold =
          fold != null &&
          (fold.end.x - fold.start.x).abs() > (fold.end.y - fold.start.y).abs();
      final unfoldedW = isHorizontalFold ? box.width : box.width * 2.0;
      final unfoldedH = isHorizontalFold ? box.height * 2.0 : box.height;
      final qty = math.max(1, piece.cutQuantity);
      for (var i = 1; i <= qty; i++) {
        candidates.add(
          _NestCandidate(
            piece: piece,
            widthMm: unfoldedW,
            heightMm: unfoldedH,
            polygonAreaMm2: halfArea * 2.0,
            copyIndex: i,
            totalCopies: qty,
            isMirroredCopy: false,
            isUnfoldedOnFold: true,
          ),
        );
      }
    } else {
      final qty = math.max(1, piece.cutQuantity);
      for (var i = 1; i <= qty; i++) {
        candidates.add(
          _NestCandidate(
            piece: piece,
            widthMm: box.width,
            heightMm: box.height,
            polygonAreaMm2: halfArea,
            copyIndex: i,
            totalCopies: qty,
            isMirroredCopy: piece.isMirroredPair && i.isEven,
            isUnfoldedOnFold: false,
          ),
        );
      }
    }
  }

  // Sort tallest first for tighter shelf efficiency.
  candidates.sort((a, b) {
    final bh = b.heightMm.compareTo(a.heightMm);
    if (bh != 0) return bh;
    final bw = b.widthMm.compareTo(a.widthMm);
    if (bw != 0) return bw;
    return a.piece.id.compareTo(b.piece.id);
  });

  final placed = <PlacedPiece>[];
  final overflowingIds = <String>{};
  var cursorX = marginMm;
  var cursorY = marginMm;
  var shelfH = 0.0;
  var pieceAreaSum = 0.0;

  for (final cand in candidates) {
    var w = cand.widthMm;
    var h = cand.heightMm;
    var rotated = false;

    final canRotate =
        allowRotateStraight && cand.piece.grainType == GrainType.straight;
    if (w > usableW && canRotate && h <= usableW) {
      final tmp = w;
      w = h;
      h = tmp;
      rotated = true;
    }

    final overflows = w > usableW + 0.01;
    if (overflows) {
      overflowingIds.add(cand.piece.id);
    }

    if (cursorX + w > marginMm + usableW && cursorX > marginMm) {
      // Advance to next shelf
      cursorX = marginMm;
      cursorY += shelfH + gapMm;
      shelfH = 0.0;
    }

    placed.add(
      PlacedPiece(
        piece: cand.piece,
        positionMm: Vec2(cursorX, cursorY),
        widthMm: w,
        heightMm: h,
        rotated90: rotated,
        copyIndex: cand.copyIndex,
        totalCopies: cand.totalCopies,
        isMirroredCopy: cand.isMirroredCopy,
        isUnfoldedOnFold: cand.isUnfoldedOnFold,
        overflowsRoll: overflows,
      ),
    );
    cursorX += w + gapMm;
    if (h > shelfH) shelfH = h;
    pieceAreaSum += cand.polygonAreaMm2;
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
    overflowingPieceIds: List.unmodifiable(overflowingIds),
  );
}
