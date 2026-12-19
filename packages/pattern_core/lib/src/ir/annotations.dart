import 'package:meta/meta.dart';

import '../math/vec2.dart';

/// Named geometric anchor published by a pattern block so modular components
/// (sleeves, necks, collars, backdrops) splice cleanly onto exact seams.
@immutable
class AnchorPoint {
  const AnchorPoint({required this.name, required this.position, this.tangent});

  final String name;
  final Vec2 position;
  final Vec2? tangent;

  AnchorPoint translated(Vec2 delta) =>
      AnchorPoint(name: name, position: position + delta, tangent: tangent);

  AnchorPoint rotated(double radians, {Vec2 pivot = Vec2.zero}) => AnchorPoint(
    name: name,
    position: position.rotateAround(pivot, radians),
    tangent: tangent?.rotate(radians),
  );
}

/// Grain orientation for cutting & nesting.
enum GrainType {
  /// Parallel to selvage (0°/90° rigid woven grain).
  straight,

  /// True 45° diagonal bias (*ureb / tirchi rekha*) — e.g. Katori & Churidar!
  crossBias45,
}

/// Alignment notch style on a cutting edge.
enum NotchStyle {
  /// Single V-notch / tick (standard for **Front** piece identification).
  single,

  /// Double V-notch / ticks (standard for **Back** piece identification).
  double,

  /// Center/crown T-tick (e.g., sleeve shoulder peak).
  centerTick,
}

@immutable
class NotchMark {
  const NotchMark({
    required this.position,
    required this.inwardNormal,
    this.style = NotchStyle.single,
    this.depthMm = 4.0,
    this.label,
  });

  final Vec2 position;
  final Vec2 inwardNormal;
  final NotchStyle style;
  final double depthMm;
  final String? label;

  NotchMark translated(Vec2 delta) => NotchMark(
    position: position + delta,
    inwardNormal: inwardNormal,
    style: style,
    depthMm: depthMm,
    label: label,
  );

  NotchMark rotated(double radians, {Vec2 pivot = Vec2.zero}) => NotchMark(
    position: position.rotateAround(pivot, radians),
    inwardNormal: inwardNormal.rotate(radians),
    style: style,
    depthMm: depthMm,
    label: label,
  );
}

@immutable
class DartAnnotation {
  const DartAnnotation({
    required this.id,
    required this.apex,
    required this.legStart,
    required this.legEnd,
    this.stitchStopPoint,
    this.intakeMm = 0.0,
    this.label,
  });

  final String id;

  /// True anatomical apex / bust point (punch dot).
  final Vec2 apex;

  /// First dart leg intersection on seam line.
  final Vec2 legStart;

  /// Second dart leg intersection on seam line.
  final Vec2 legEnd;

  /// Recommended stitch endpoint (`0.75"–1.25"` back from apex to avoid cone tip).
  final Vec2? stitchStopPoint;

  final double intakeMm;
  final String? label;

  Vec2 get centerBase => legStart.lerp(legEnd, 0.5);

  DartAnnotation translated(Vec2 delta) => DartAnnotation(
    id: id,
    apex: apex + delta,
    legStart: legStart + delta,
    legEnd: legEnd + delta,
    stitchStopPoint: stitchStopPoint == null ? null : stitchStopPoint! + delta,
    intakeMm: intakeMm,
    label: label,
  );

  DartAnnotation rotated(double radians, {Vec2 pivot = Vec2.zero}) =>
      DartAnnotation(
        id: id,
        apex: apex.rotateAround(pivot, radians),
        legStart: legStart.rotateAround(pivot, radians),
        legEnd: legEnd.rotateAround(pivot, radians),
        stitchStopPoint: stitchStopPoint?.rotateAround(pivot, radians),
        intakeMm: intakeMm,
        label: label,
      );
}

@immutable
class Grainline {
  const Grainline({
    required this.start,
    required this.end,
    this.grainType = GrainType.straight,
    this.label,
  });

  final Vec2 start;
  final Vec2 end;
  final GrainType grainType;
  final String? label;

  Grainline translated(Vec2 delta) => Grainline(
    start: start + delta,
    end: end + delta,
    grainType: grainType,
    label: label,
  );

  Grainline rotated(double radians, {Vec2 pivot = Vec2.zero}) => Grainline(
    start: start.rotateAround(pivot, radians),
    end: end.rotateAround(pivot, radians),
    grainType: grainType,
    label: label,
  );
}

@immutable
class FoldEdge {
  const FoldEdge({
    required this.start,
    required this.end,
    this.label = 'FOLD — DO NOT CUT',
  });

  final Vec2 start;
  final Vec2 end;
  final String label;

  FoldEdge translated(Vec2 delta) =>
      FoldEdge(start: start + delta, end: end + delta, label: label);

  FoldEdge rotated(double radians, {Vec2 pivot = Vec2.zero}) => FoldEdge(
    start: start.rotateAround(pivot, radians),
    end: end.rotateAround(pivot, radians),
    label: label,
  );
}

@immutable
class DimensionCallout {
  const DimensionCallout({
    required this.from,
    required this.to,
    required this.valueMm,
    this.label,
    this.offsetMm = 12.0,
  });

  final Vec2 from;
  final Vec2 to;
  final double valueMm;
  final String? label;
  final double offsetMm;

  DimensionCallout translated(Vec2 delta) => DimensionCallout(
    from: from + delta,
    to: to + delta,
    valueMm: valueMm,
    label: label,
    offsetMm: offsetMm,
  );

  DimensionCallout rotated(double radians, {Vec2 pivot = Vec2.zero}) =>
      DimensionCallout(
        from: from.rotateAround(pivot, radians),
        to: to.rotateAround(pivot, radians),
        valueMm: valueMm,
        label: label,
        offsetMm: offsetMm,
      );
}
