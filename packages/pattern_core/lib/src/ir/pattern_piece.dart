import 'package:meta/meta.dart';

import '../math/polygon_ops.dart';
import '../math/vec2.dart';
import 'annotations.dart';
import 'contour_path.dart';

/// Complete cuttable garment component (e.g., Back, Front, Cross Patti, Sleeve).
@immutable
class PatternPiece {
  const PatternPiece({
    required this.id,
    required this.name,
    required this.cutContour,
    this.stitchContour,
    this.cutQuantity = 1,
    this.isCutOnFold = false,
    this.isMirroredPair = false,
    this.grainType = GrainType.straight,
    this.internalCutouts = const [],
    this.internalLines = const [],
    this.foldEdges = const [],
    this.darts = const [],
    this.notches = const [],
    this.drillHoles = const [],
    this.grainline,
    this.anchors = const {},
    this.dimensions = const [],
    this.labelPosition,
  });

  final String id;
  final String name;

  /// Outer closed perimeter including seam allowances (ASTM Layer 1).
  final ContourPath cutContour;

  /// Inner net finished stitching line (ASTM Layer 14).
  final ContourPath? stitchContour;

  final int cutQuantity;
  final bool isCutOnFold;
  final bool isMirroredPair;
  final GrainType grainType;

  /// Closed internal holes such as pot-neck cutouts or backdrops (ASTM Layer 11).
  final List<ContourPath> internalCutouts;

  /// Non-cut guide lines such as pleat/alteration lines (ASTM Layer 8).
  final List<ContourPath> internalLines;

  final List<FoldEdge> foldEdges;
  final List<DartAnnotation> darts;
  final List<NotchMark> notches;

  /// Bust apex / punch drill holes (ASTM Layer 13).
  final List<Vec2> drillHoles;

  final Grainline? grainline;
  final Map<String, AnchorPoint> anchors;
  final List<DimensionCallout> dimensions;
  final Vec2? labelPosition;

  String get cutInstruction {
    if (isCutOnFold) {
      return cutQuantity == 1 ? 'CUT 1 ON FOLD' : 'CUT $cutQuantity (ON FOLD)';
    }
    if (isMirroredPair) return 'CUT $cutQuantity (MIRROR PAIR)';
    return 'CUT $cutQuantity';
  }

  BoundingBox boundingBox() => cutContour.boundingBox();

  PatternPiece translated(Vec2 delta) => PatternPiece(
    id: id,
    name: name,
    cutContour: cutContour.translated(delta),
    stitchContour: stitchContour?.translated(delta),
    cutQuantity: cutQuantity,
    isCutOnFold: isCutOnFold,
    isMirroredPair: isMirroredPair,
    grainType: grainType,
    internalCutouts: internalCutouts.map((c) => c.translated(delta)).toList(),
    internalLines: internalLines.map((c) => c.translated(delta)).toList(),
    foldEdges: foldEdges.map((f) => f.translated(delta)).toList(),
    darts: darts.map((d) => d.translated(delta)).toList(),
    notches: notches.map((n) => n.translated(delta)).toList(),
    drillHoles: drillHoles.map((p) => p + delta).toList(),
    grainline: grainline?.translated(delta),
    anchors: anchors.map((k, v) => MapEntry(k, v.translated(delta))),
    dimensions: dimensions.map((d) => d.translated(delta)).toList(),
    labelPosition: labelPosition == null ? null : labelPosition! + delta,
  );

  PatternPiece rotated(
    double radians, {
    Vec2 pivot = Vec2.zero,
  }) => PatternPiece(
    id: id,
    name: name,
    cutContour: cutContour.rotated(radians, pivot: pivot),
    stitchContour: stitchContour?.rotated(radians, pivot: pivot),
    cutQuantity: cutQuantity,
    isCutOnFold: isCutOnFold,
    isMirroredPair: isMirroredPair,
    grainType: grainType,
    internalCutouts: internalCutouts
        .map((c) => c.rotated(radians, pivot: pivot))
        .toList(),
    internalLines: internalLines
        .map((c) => c.rotated(radians, pivot: pivot))
        .toList(),
    foldEdges: foldEdges.map((f) => f.rotated(radians, pivot: pivot)).toList(),
    darts: darts.map((d) => d.rotated(radians, pivot: pivot)).toList(),
    notches: notches.map((n) => n.rotated(radians, pivot: pivot)).toList(),
    drillHoles: drillHoles.map((p) => p.rotateAround(pivot, radians)).toList(),
    grainline: grainline?.rotated(radians, pivot: pivot),
    anchors: anchors.map(
      (k, v) => MapEntry(k, v.rotated(radians, pivot: pivot)),
    ),
    dimensions: dimensions
        .map((d) => d.rotated(radians, pivot: pivot))
        .toList(),
    labelPosition: labelPosition?.rotateAround(pivot, radians),
  );
}
