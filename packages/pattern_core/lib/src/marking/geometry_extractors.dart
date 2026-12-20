import 'dart:math' as math;

import '../ir/contour_path.dart';
import '../ir/pattern_piece.dart';
import '../math/vec2.dart';

/// Geometrically extracted anatomy of a bodice-style pattern piece (`back` /
/// `front` / `princess` / `katori`) directly from its `cutContour`.
class BodiceCutAnatomy {
  const BodiceCutAnatomy({
    required this.centerBottom,
    required this.centerNeckBottom,
    required this.neckTop,
    required this.shoulderTip,
    required this.armholeEnd,
    required this.underarmCorner,
    required this.waistSideCorner,
    required this.neckSegments,
    required this.armholeSegments,
    required this.lowerWaistSegments,
  });

  final Vec2 centerBottom;
  final Vec2 centerNeckBottom;
  final Vec2 neckTop;
  final Vec2 shoulderTip;
  final Vec2 armholeEnd;
  final Vec2 underarmCorner;
  final Vec2 waistSideCorner;
  final List<PathSegment> neckSegments;
  final List<PathSegment> armholeSegments;
  final List<PathSegment> lowerWaistSegments;

  double get neckWidthMm => (neckTop.x - centerNeckBottom.x).abs();
  double get neckDepthMm => (neckTop.y - centerNeckBottom.y).abs();
  double get shoulderWidthMm => (shoulderTip.x - neckTop.x).abs();
  double get shoulderSlopeMm => (neckTop.y - shoulderTip.y).abs();
  double get armholeDropMm => (shoulderTip.y - armholeEnd.y).abs();
  double get centerEdgeHeightMm => (centerNeckBottom.y - centerBottom.y).abs();
  double get sideSeamLengthMm => underarmCorner.distanceTo(waistSideCorner);
}

/// Extracts exact neck, shoulder, armhole, center edge, and lower waist
/// geometry from a `back` or `front` `PatternPiece.cutContour` (safe for ALL
/// 14 neck styles with variable segment counts!).
BodiceCutAnatomy extractBodiceAnatomy(PatternPiece piece) {
  final box = piece.boundingBox();
  final segs = piece.cutContour.segments;
  if (segs.isEmpty) {
    final fallback = Vec2(box.minX, box.minY);
    return BodiceCutAnatomy(
      centerBottom: fallback,
      centerNeckBottom: fallback,
      neckTop: fallback,
      shoulderTip: fallback,
      armholeEnd: fallback,
      underarmCorner: fallback,
      waistSideCorner: fallback,
      neckSegments: const [],
      armholeSegments: const [],
      lowerWaistSegments: const [],
    );
  }

  // First segment is always the left vertical center edge:
  // `(minX, centerBottomY) → (minX, neckBottomY)`.
  final first = segs.first;
  final centerBottom = first.start;
  final centerNeckBottom = first.end;

  // Locate shoulder top segment: straight line near `box.maxY` going rightward
  // from `neckTop` to `shoulderTip`.
  var shoulderIdx = -1;
  for (var i = 1; i < segs.length; i++) {
    final s = segs[i];
    if (s is LineSegment &&
        s.end.x - s.start.x > 12.0 &&
        s.start.y >= box.maxY - 4.0 &&
        s.end.y >= box.maxY - 40.0) {
      shoulderIdx = i;
      break;
    }
  }

  // Fallback if no wide shoulder line found.
  if (shoulderIdx < 1) {
    shoulderIdx = math.min(segs.length - 1, 2);
  }

  final neckSegments = segs.sublist(1, shoulderIdx);
  final shoulderSeg = segs[shoulderIdx];
  final neckTop = shoulderSeg.start;
  final shoulderTip = shoulderSeg.end;

  // Armhole is the CubicSegment immediately following the shoulder line.
  final armholeSegments = <PathSegment>[];
  var afterArmIdx = shoulderIdx + 1;
  if (afterArmIdx < segs.length && segs[afterArmIdx] is CubicSegment) {
    armholeSegments.add(segs[afterArmIdx]);
    afterArmIdx++;
  }
  final armholeEnd = armholeSegments.isNotEmpty
      ? armholeSegments.last.end
      : shoulderTip;

  // Underarm step (optional horizontal segment) then descending side seam.
  var underarmCorner = armholeEnd;
  var sideIdx = afterArmIdx;
  if (sideIdx < segs.length) {
    final cand = segs[sideIdx];
    if (cand is LineSegment &&
        (cand.end.y - cand.start.y).abs() < 2.0 &&
        cand.end.x >= cand.start.x - 1.0) {
      underarmCorner = cand.end;
      sideIdx++;
    }
  }

  var waistSideCorner = Vec2(box.maxX, box.minY);
  var lowerStartIdx = sideIdx;
  if (sideIdx < segs.length && segs[sideIdx] is LineSegment) {
    waistSideCorner = segs[sideIdx].end;
    lowerStartIdx = sideIdx + 1;
  }

  // Remaining segments form the bottom / waist edge (reversed into L → R order).
  final lowerRaw = lowerStartIdx < segs.length
      ? segs.sublist(lowerStartIdx)
      : const <PathSegment>[];
  final lowerWaistSegments = [
    for (final s in lowerRaw.reversed) _reverseSegment(s),
  ];

  return BodiceCutAnatomy(
    centerBottom: centerBottom,
    centerNeckBottom: centerNeckBottom,
    neckTop: neckTop,
    shoulderTip: shoulderTip,
    armholeEnd: armholeEnd,
    underarmCorner: underarmCorner,
    waistSideCorner: waistSideCorner,
    neckSegments: neckSegments,
    armholeSegments: armholeSegments,
    lowerWaistSegments: lowerWaistSegments,
  );
}

/// Geometrically extracted anatomy of any of the 10 sleeve styles.
class SleeveCutAnatomy {
  const SleeveCutAnatomy({
    required this.hemLeft,
    required this.hemRight,
    required this.bicepLeft,
    required this.bicepRight,
    required this.capLeftJoin,
    required this.capRightJoin,
    required this.crown,
    required this.frontCapSegments,
    required this.backCapSegments,
    required this.isFlaredHem,
  });

  final Vec2 hemLeft;
  final Vec2 hemRight;
  final Vec2 bicepLeft;
  final Vec2 bicepRight;
  final Vec2 capLeftJoin;
  final Vec2 capRightJoin;
  final Vec2 crown;
  final List<PathSegment> frontCapSegments;
  final List<PathSegment> backCapSegments;
  final bool isFlaredHem;

  double get hemWidthMm => (hemRight.x - hemLeft.x).abs();
  double get bicepWidthMm => (bicepRight.x - bicepLeft.x).abs();
  double get capHeightMm => (crown.y - bicepLeft.y).abs();
  double get sleeveTotalHeightMm => (crown.y - hemLeft.y).abs();
  double get centerX => crown.x;
}

SleeveCutAnatomy extractSleeveAnatomy(PatternPiece piece) {
  final box = piece.boundingBox();
  final segs = piece.cutContour.segments;
  final hemLeft = segs.isNotEmpty ? segs.first.start : Vec2(box.minX, box.minY);
  final hemRight = segs.isNotEmpty ? segs.first.end : Vec2(box.maxX, box.minY);

  // Locate the two CubicSegments forming the back & front sleeve cap.
  final cubics = <PathSegment>[];
  var firstCubicIdx = -1;
  var lastCubicIdx = -1;
  for (var i = 0; i < segs.length; i++) {
    if (segs[i] is CubicSegment) {
      if (firstCubicIdx < 0) firstCubicIdx = i;
      lastCubicIdx = i;
      cubics.add(segs[i]);
    }
  }

  // In `sleeve_base.dart`: `cubics[0]` = backCap reversed (right→crown),
  // `cubics[1]` = frontCap reversed (crown→left).
  final backSegs = cubics.isNotEmpty
      ? [_reverseSegment(cubics.first)]
      : <PathSegment>[];
  final frontSegs = cubics.length >= 2
      ? [_reverseSegment(cubics[1])]
      : <PathSegment>[];

  final crown = backSegs.isNotEmpty
      ? backSegs.first.start
      : Vec2(box.center.x, box.maxY);
  final capRightJoin = backSegs.isNotEmpty
      ? backSegs.last.end
      : Vec2(box.maxX, box.center.y);
  final capLeftJoin = frontSegs.isNotEmpty
      ? frontSegs.first.start
      : Vec2(box.minX, box.center.y);

  // Bicep outer corners sit on the straight segments adjacent to the cap.
  final bicepRight =
      (firstCubicIdx >= 1 && segs[firstCubicIdx - 1] is LineSegment)
      ? segs[firstCubicIdx - 1].start
      : capRightJoin;
  final bicepLeft =
      (lastCubicIdx >= 0 &&
          lastCubicIdx + 1 < segs.length &&
          segs[lastCubicIdx + 1] is LineSegment)
      ? segs[lastCubicIdx + 1].end
      : capLeftJoin;

  final isFlaredHem =
      (hemRight.x - hemLeft.x).abs() > (bicepRight.x - bicepLeft.x).abs() + 4.0;

  return SleeveCutAnatomy(
    hemLeft: hemLeft,
    hemRight: hemRight,
    bicepLeft: bicepLeft,
    bicepRight: bicepRight,
    capLeftJoin: capLeftJoin,
    capRightJoin: capRightJoin,
    crown: crown,
    frontCapSegments: frontSegs,
    backCapSegments: backSegs,
    isFlaredHem: isFlaredHem,
  );
}

/// Extracts curved seam segments belonging to a specific edge of a panel
/// (e.g. rotated Cross Patti curve, Princess seam, or Katori cradle seam).
List<PathSegment> extractAllCubicSegments(PatternPiece piece) =>
    piece.cutContour.segments.whereType<CubicSegment>().toList();

/// Finds the curved seam along the RIGHT edge (highest average X) of a panel
/// — used for `princess_center`, `sabya_center`, and `katori_cup`.
List<PathSegment> extractRightEdgeCurves(PatternPiece piece) {
  final box = piece.boundingBox();
  final midX = box.minX + box.width * 0.5;
  final out = <PathSegment>[];
  for (final s in piece.cutContour.segments) {
    if (s is CubicSegment) {
      final avgX = 0.5 * (s.start.x + s.end.x);
      if (avgX >= midX - 8.0) {
        // Only treat vertical-ish curves (dy >= dx * 0.6) as side seam curves.
        final dy = (s.end.y - s.start.y).abs();
        final dx = (s.end.x - s.start.x).abs();
        if (dy > dx * 0.55) {
          out.add(s);
        }
      }
    }
  }
  return out;
}

/// Finds the curved neckline segments on the UPPER-LEFT region of a panel
/// (`princess_center`, `sabya_center`, `katori_cup`).
List<PathSegment> extractPanelNeckSegments(PatternPiece piece) {
  final segs = piece.cutContour.segments;
  if (segs.isEmpty) return const [];
  final box = piece.boundingBox();
  final out = <PathSegment>[];
  for (var i = 1; i < segs.length; i++) {
    final s = segs[i];
    // Stop once we reach the horizontal step or right-side vertical seam drop.
    final isTopEdge =
        s is LineSegment &&
        s.start.y >= box.maxY - 2.0 &&
        s.end.y >= box.maxY - 2.0 &&
        s.end.x >= s.start.x;
    final isRightDrop =
        s.end.y < s.start.y - 40.0 && s.start.x >= box.minX + box.width * 0.45;
    if (isTopEdge || isRightDrop) break;
    out.add(s);
  }
  return out;
}

/// Finds the curved inner seam along the LEFT edge of a side panel
/// (`princess_side`, `sabya_side`, `katori_side`).
List<PathSegment> extractLeftEdgeCurves(PatternPiece piece) {
  final box = piece.boundingBox();
  final midX = box.minX + box.width * 0.5;
  final out = <PathSegment>[];
  for (final s in piece.cutContour.segments) {
    if (s is CubicSegment) {
      final avgX = 0.5 * (s.start.x + s.end.x);
      if (avgX < midX) {
        final dy = (s.end.y - s.start.y).abs();
        final dx = (s.end.x - s.start.x).abs();
        if (dy > dx * 0.55) {
          out.add(s);
        }
      }
    }
  }
  return out;
}

/// Finds the front armhole CubicSegment on the RIGHT upper edge of a side panel.
List<PathSegment> extractPanelArmholeSegments(PatternPiece piece) {
  final box = piece.boundingBox();
  final midX = box.minX + box.width * 0.5;
  final out = <PathSegment>[];
  for (final s in piece.cutContour.segments) {
    if (s is CubicSegment) {
      final avgX = 0.5 * (s.start.x + s.end.x);
      final avgY = 0.5 * (s.start.y + s.end.y);
      if (avgX >= midX - 8.0 && avgY >= box.minY + box.height * 0.25) {
        out.add(s);
      }
    }
  }
  return out;
}

/// Computes the exact horizontal offset (left/right) of the straight base edge
/// of a rotated Cross Patti / Sabya Belt (`cross_patti`, `sabya_belt`).
({
  Vec2 bottomBaseStart,
  Vec2 bottomBaseEnd,
  Vec2 topRight,
  Vec2 bottomRight,
  List<PathSegment> curvedEdgeSegments,
})
extractCrossPattiAnatomy(PatternPiece piece) {
  final box = piece.boundingBox();
  final cubics = piece.cutContour.segments.whereType<CubicSegment>().toList();
  // Cross patti is rotated 90° CCW so the straight base is the RIGHT vertical
  // edge (x == box.maxX) and the contoured upper curve sits on the LEFT!
  final normalizedCurve = cubics.isNotEmpty
      ? () {
          final c = cubics.first;
          return c.start.y <= c.end.y ? c : _reverseSegment(c);
        }()
      : null;

  return (
    bottomBaseStart: Vec2(box.maxX, box.minY),
    bottomBaseEnd: Vec2(box.maxX, box.maxY),
    topRight: Vec2(box.maxX, box.maxY),
    bottomRight: Vec2(box.maxX, box.minY),
    curvedEdgeSegments: [if (normalizedCurve != null) normalizedCurve],
  );
}

PathSegment _reverseSegment(PathSegment seg) {
  switch (seg) {
    case LineSegment():
      return LineSegment(seg.end, seg.start);
    case CubicSegment():
      return CubicSegment(seg.curve.reversed());
  }
}
