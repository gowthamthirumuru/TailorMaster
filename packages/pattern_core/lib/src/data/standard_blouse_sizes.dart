import 'package:meta/meta.dart';

import '../math/units.dart';
import '../validation/measurement_validator.dart';

/// Core 13 blouse measurements stored strictly in millimeters.
@immutable
class BlouseMeasurements {
  const BlouseMeasurements({
    required this.lengthMm,
    required this.upperChestMm,
    required this.centerChestMm,
    required this.waistMm,
    required this.fullShoulderMm,
    required this.strapWidthMm,
    required this.frontNeckDepthMm,
    required this.backNeckDepthMm,
    required this.frontDartPointMm,
    required this.armholeRoundMm,
    required this.sleeveLengthMm,
    required this.sleeveRoundMm,
    required this.middleHandRoundMm,
    this.source = MeasureSource.body,
  });

  /// Convenience factory accepting human-friendly **inches**.
  factory BlouseMeasurements.fromInches({
    required double length,
    required double upperChest,
    required double centerChest,
    required double waist,
    required double fullShoulder,
    required double strapWidth,
    required double frontNeckDepth,
    required double backNeckDepth,
    required double frontDartPoint,
    required double armholeRound,
    required double sleeveLength,
    required double sleeveRound,
    required double middleHandRound,
    MeasureSource source = MeasureSource.body,
  }) => BlouseMeasurements(
    lengthMm: inchToMm(length),
    upperChestMm: inchToMm(upperChest),
    centerChestMm: inchToMm(centerChest),
    waistMm: inchToMm(waist),
    fullShoulderMm: inchToMm(fullShoulder),
    strapWidthMm: inchToMm(strapWidth),
    frontNeckDepthMm: inchToMm(frontNeckDepth),
    backNeckDepthMm: inchToMm(backNeckDepth),
    frontDartPointMm: inchToMm(frontDartPoint),
    armholeRoundMm: inchToMm(armholeRound),
    sleeveLengthMm: inchToMm(sleeveLength),
    sleeveRoundMm: inchToMm(sleeveRound),
    middleHandRoundMm: inchToMm(middleHandRound),
    source: source,
  );

  final double lengthMm;
  final double upperChestMm;
  final double centerChestMm;
  final double waistMm;
  final double fullShoulderMm;
  final double strapWidthMm;
  final double frontNeckDepthMm;
  final double backNeckDepthMm;
  final double frontDartPointMm;
  final double armholeRoundMm;
  final double sleeveLengthMm;
  final double sleeveRoundMm;
  final double middleHandRoundMm;
  final MeasureSource source;

  BlouseMeasurements copyWith({
    double? lengthMm,
    double? upperChestMm,
    double? centerChestMm,
    double? waistMm,
    double? fullShoulderMm,
    double? strapWidthMm,
    double? frontNeckDepthMm,
    double? backNeckDepthMm,
    double? frontDartPointMm,
    double? armholeRoundMm,
    double? sleeveLengthMm,
    double? sleeveRoundMm,
    double? middleHandRoundMm,
    MeasureSource? source,
  }) => BlouseMeasurements(
    lengthMm: lengthMm ?? this.lengthMm,
    upperChestMm: upperChestMm ?? this.upperChestMm,
    centerChestMm: centerChestMm ?? this.centerChestMm,
    waistMm: waistMm ?? this.waistMm,
    fullShoulderMm: fullShoulderMm ?? this.fullShoulderMm,
    strapWidthMm: strapWidthMm ?? this.strapWidthMm,
    frontNeckDepthMm: frontNeckDepthMm ?? this.frontNeckDepthMm,
    backNeckDepthMm: backNeckDepthMm ?? this.backNeckDepthMm,
    frontDartPointMm: frontDartPointMm ?? this.frontDartPointMm,
    armholeRoundMm: armholeRoundMm ?? this.armholeRoundMm,
    sleeveLengthMm: sleeveLengthMm ?? this.sleeveLengthMm,
    sleeveRoundMm: sleeveRoundMm ?? this.sleeveRoundMm,
    middleHandRoundMm: middleHandRoundMm ?? this.middleHandRoundMm,
    source: source ?? this.source,
  );

  BlouseMeasurements lerp(BlouseMeasurements other, double t) {
    double l(double a, double b) => a + (b - a) * t;
    return BlouseMeasurements(
      lengthMm: l(lengthMm, other.lengthMm),
      upperChestMm: l(upperChestMm, other.upperChestMm),
      centerChestMm: l(centerChestMm, other.centerChestMm),
      waistMm: l(waistMm, other.waistMm),
      fullShoulderMm: l(fullShoulderMm, other.fullShoulderMm),
      strapWidthMm: l(strapWidthMm, other.strapWidthMm),
      frontNeckDepthMm: l(frontNeckDepthMm, other.frontNeckDepthMm),
      backNeckDepthMm: l(backNeckDepthMm, other.backNeckDepthMm),
      frontDartPointMm: l(frontDartPointMm, other.frontDartPointMm),
      armholeRoundMm: l(armholeRoundMm, other.armholeRoundMm),
      sleeveLengthMm: l(sleeveLengthMm, other.sleeveLengthMm),
      sleeveRoundMm: l(sleeveRoundMm, other.sleeveRoundMm),
      middleHandRoundMm: l(middleHandRoundMm, other.middleHandRoundMm),
      source: source,
    );
  }

  Map<String, double> toMapMm() => {
    'lengthMm': lengthMm,
    'upperChestMm': upperChestMm,
    'centerChestMm': centerChestMm,
    'waistMm': waistMm,
    'fullShoulderMm': fullShoulderMm,
    'strapWidthMm': strapWidthMm,
    'frontNeckDepthMm': frontNeckDepthMm,
    'backNeckDepthMm': backNeckDepthMm,
    'frontDartPointMm': frontDartPointMm,
    'armholeRoundMm': armholeRoundMm,
    'sleeveLengthMm': sleeveLengthMm,
    'sleeveRoundMm': sleeveRoundMm,
    'middleHandRoundMm': middleHandRoundMm,
  };
}

/// Supported standard Indian blouse preset sizes (`28` through `46`, step 1").
const List<int> kStandardBlouseSizes = [
  28,
  29,
  30,
  31,
  32,
  33,
  34,
  35,
  36,
  37,
  38,
  39,
  40,
  41,
  42,
  43,
  44,
  45,
  46,
];

/// Even baseline rows grounded in standard Indian blouse charts and verified
/// against the Size 38 & Size 40 reference frames.
final Map<int, BlouseMeasurements> _evenBlouseChart = {
  28: BlouseMeasurements.fromInches(
    length: 12.5,
    upperChest: 28,
    centerChest: 28,
    waist: 23,
    fullShoulder: 13.0,
    strapWidth: 2.25,
    frontNeckDepth: 6.0,
    backNeckDepth: 8.5,
    frontDartPoint: 8.5,
    armholeRound: 14.5,
    sleeveLength: 6.0,
    sleeveRound: 10.0,
    middleHandRound: 10.5,
  ),
  30: BlouseMeasurements.fromInches(
    length: 13.0,
    upperChest: 30,
    centerChest: 30,
    waist: 25,
    fullShoulder: 13.5,
    strapWidth: 2.25,
    frontNeckDepth: 6.25,
    backNeckDepth: 9.0,
    frontDartPoint: 8.75,
    armholeRound: 15.0,
    sleeveLength: 6.0,
    sleeveRound: 10.5,
    middleHandRound: 11.0,
  ),
  32: BlouseMeasurements.fromInches(
    length: 13.5,
    upperChest: 32,
    centerChest: 32,
    waist: 26,
    fullShoulder: 14.0,
    strapWidth: 2.25,
    frontNeckDepth: 6.5,
    backNeckDepth: 9.0,
    frontDartPoint: 9.0,
    armholeRound: 15.5,
    sleeveLength: 6.5,
    sleeveRound: 11.0,
    middleHandRound: 11.5,
  ),
  34: BlouseMeasurements.fromInches(
    length: 13.5,
    upperChest: 34,
    centerChest: 34,
    waist: 28,
    fullShoulder: 14.25,
    strapWidth: 2.5,
    frontNeckDepth: 6.75,
    backNeckDepth: 9.5,
    frontDartPoint: 9.25,
    armholeRound: 16.0,
    sleeveLength: 6.5,
    sleeveRound: 11.5,
    middleHandRound: 12.0,
  ),
  36: BlouseMeasurements.fromInches(
    length: 14.0,
    upperChest: 36,
    centerChest: 36,
    waist: 30,
    fullShoulder: 14.5,
    strapWidth: 2.5,
    frontNeckDepth: 7.0,
    backNeckDepth: 9.5,
    frontDartPoint: 9.5,
    armholeRound: 16.5,
    sleeveLength: 7.0,
    sleeveRound: 12.0,
    middleHandRound: 12.5,
  ),
  38: BlouseMeasurements.fromInches(
    length: 14.0,
    upperChest: 38,
    centerChest: 38,
    waist: 32,
    fullShoulder: 15.0,
    strapWidth: 2.5,
    frontNeckDepth: 7.0,
    backNeckDepth: 10.0,
    frontDartPoint: 9.5,
    armholeRound: 17.0,
    sleeveLength: 7.0,
    sleeveRound: 12.5,
    middleHandRound: 13.0,
  ),
  40: BlouseMeasurements.fromInches(
    length: 15.0,
    upperChest: 40,
    centerChest: 40,
    waist: 34,
    fullShoulder: 15.5,
    strapWidth: 2.5,
    frontNeckDepth: 7.0,
    backNeckDepth: 10.0,
    frontDartPoint: 10.0,
    armholeRound: 18.0,
    sleeveLength: 7.0,
    sleeveRound: 12.5,
    middleHandRound: 13.5,
  ),
  42: BlouseMeasurements.fromInches(
    length: 15.5,
    upperChest: 42,
    centerChest: 42,
    waist: 36,
    fullShoulder: 16.0,
    strapWidth: 2.75,
    frontNeckDepth: 7.25,
    backNeckDepth: 10.5,
    frontDartPoint: 10.5,
    armholeRound: 18.5,
    sleeveLength: 7.5,
    sleeveRound: 13.0,
    middleHandRound: 14.0,
  ),
  44: BlouseMeasurements.fromInches(
    length: 16.0,
    upperChest: 44,
    centerChest: 44,
    waist: 38,
    fullShoulder: 16.5,
    strapWidth: 2.75,
    frontNeckDepth: 7.5,
    backNeckDepth: 10.5,
    frontDartPoint: 10.75,
    armholeRound: 19.25,
    sleeveLength: 7.5,
    sleeveRound: 13.5,
    middleHandRound: 14.5,
  ),
  46: BlouseMeasurements.fromInches(
    length: 16.5,
    upperChest: 46,
    centerChest: 46,
    waist: 40,
    fullShoulder: 17.0,
    strapWidth: 3.0,
    frontNeckDepth: 7.75,
    backNeckDepth: 11.0,
    frontDartPoint: 11.0,
    armholeRound: 20.0,
    sleeveLength: 8.0,
    sleeveRound: 14.0,
    middleHandRound: 15.0,
  ),
};

/// Returns standard blouse preset measurements for any size `28–46`.
/// Odd sizes linearly interpolate between the adjacent even sizes.
BlouseMeasurements standardBlouseMeasurementsForSize(int size) {
  final clamped = size.clamp(28, 46);
  final exact = _evenBlouseChart[clamped];
  if (exact != null) return exact;

  final lower = _evenBlouseChart[clamped - 1]!;
  final upper = _evenBlouseChart[clamped + 1]!;
  return lower.lerp(upper, 0.5);
}
