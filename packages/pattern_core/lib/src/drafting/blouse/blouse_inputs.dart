import 'package:meta/meta.dart';

import '../../data/fit_presets.dart';
import '../../data/standard_blouse_sizes.dart';
import '../../ir/annotations.dart';
import '../../math/units.dart';

/// Blouse construction family supported by the parametric drafting engine.
enum BlouseFamily {
  threeDart(label: '3-Dart Basic'),
  fourDart(label: '4-Dart Fitted'),
  princess(label: 'Princess Cut'),
  katori(label: 'Katori'),
  sabyasachi(label: 'Sabyasachi');

  const BlouseFamily({required this.label});
  final String label;
}

/// Placket opening placement (`FO` = Front Open, `BO` = Back Open).
enum BlouseOpening {
  frontOpen(code: 'FO', label: 'Front Open'),
  backOpen(code: 'BO', label: 'Back Open');

  const BlouseOpening({required this.code, required this.label});
  final String code;
  final String label;
}

/// Shoulder seam slope preset.
enum ShoulderShape {
  straight(label: 'Straight', slopeIn: 0.0),
  slopedHalf(label: 'Sloped 0.5"', slopeIn: 0.5),
  slopedThreeQuarter(label: 'Sloped 0.75"', slopeIn: 0.75);

  const ShoulderShape({required this.label, required this.slopeIn});
  final String label;
  final double slopeIn;

  double get slopeMm => inchToMm(slopeIn);
}

/// Sleeve length & model styles supported by the parametric sleeve engine.
enum BasicSleeveStyle {
  cap(label: 'Cap Sleeve', defaultLengthIn: 3.5),
  short(label: 'Short Sleeve', defaultLengthIn: 5.0),
  basic(label: 'Basic Sleeve', defaultLengthIn: null),
  elbow(label: 'Elbow Sleeve', defaultLengthIn: 10.5),
  threeQuarter(label: '3/4th Sleeve', defaultLengthIn: 16.0),
  full(label: 'Full Sleeve', defaultLengthIn: 21.5),
  puff(label: 'Puff Sleeve', defaultLengthIn: 7.5),
  bell(label: 'Bell Sleeve', defaultLengthIn: 11.5),
  bishop(label: 'Bishop Sleeve', defaultLengthIn: 19.5),
  angel(label: 'Angel Sleeve', defaultLengthIn: 6.5);

  const BasicSleeveStyle({required this.label, required this.defaultLengthIn});
  final String label;
  final double? defaultLengthIn;
}

/// Front/back neckline shapes supported by the parametric neck generator.
enum BasicNeckStyle {
  round(label: 'Round Neck'),
  uDeep(label: 'Deep U Neck'),
  vNeck(label: 'V Neck'),
  curvedV(label: 'Curved V Neck'),
  square(label: 'Square Neck'),
  roundSquare(label: 'Round Square'),
  boat(label: 'Boat Neck'),
  close(label: 'Close Neck'),
  sweetheart(label: 'Sweetheart'),
  matka(label: 'Matka / Pot'),
  pan(label: 'Pan / Leaf'),
  pentagon(label: 'Pentagon'),
  glass(label: 'Glass Neck'),
  keyhole(label: 'Keyhole');

  const BasicNeckStyle({required this.label});
  final String label;
}

/// All fine-tuning customization parameters (matching & upgrading the Gen 1
/// 16-field Customization Form with unclipped names and clear toggles).
@immutable
class BlouseCustomization {
  const BlouseCustomization({
    this.frontDartDistanceMm,
    this.middleDartHeightMm,
    this.middleDartHalfWidthMm,
    this.frontNeckBroadMm,
    this.backNeckBroadMm,
    this.frontHookSideHeightMm,
    this.pattiHookSideHeightMm,
    this.pattiStitchSideHeightMm,
    this.sideSeamMm,
    this.hookSeamMm,
    this.topMarginMm,
    this.bottomMarginMm,
    this.armStitchHeightMm,
    this.shoulderShape = ShoulderShape.straight,
    this.includeFrontSeamAllowance = true,
    this.includeBackSeamAllowance = true,
    this.paddedCups = false,
    this.cutGrain = GrainType.straight,
  });

  final double? frontDartDistanceMm;
  final double? middleDartHeightMm;
  final double? middleDartHalfWidthMm;
  final double? frontNeckBroadMm;
  final double? backNeckBroadMm;
  final double? frontHookSideHeightMm;
  final double? pattiHookSideHeightMm;
  final double? pattiStitchSideHeightMm;
  final double? sideSeamMm;
  final double? hookSeamMm;
  final double? topMarginMm;
  final double? bottomMarginMm;
  final double? armStitchHeightMm;
  final ShoulderShape shoulderShape;
  final bool includeFrontSeamAllowance;
  final bool includeBackSeamAllowance;
  final bool paddedCups;
  final GrainType cutGrain;

  BlouseCustomization copyWith({
    double? frontDartDistanceMm,
    double? middleDartHeightMm,
    double? middleDartHalfWidthMm,
    double? frontNeckBroadMm,
    double? backNeckBroadMm,
    double? frontHookSideHeightMm,
    double? pattiHookSideHeightMm,
    double? pattiStitchSideHeightMm,
    double? sideSeamMm,
    double? hookSeamMm,
    double? topMarginMm,
    double? bottomMarginMm,
    double? armStitchHeightMm,
    ShoulderShape? shoulderShape,
    bool? includeFrontSeamAllowance,
    bool? includeBackSeamAllowance,
    bool? paddedCups,
    GrainType? cutGrain,
  }) => BlouseCustomization(
    frontDartDistanceMm: frontDartDistanceMm ?? this.frontDartDistanceMm,
    middleDartHeightMm: middleDartHeightMm ?? this.middleDartHeightMm,
    middleDartHalfWidthMm: middleDartHalfWidthMm ?? this.middleDartHalfWidthMm,
    frontNeckBroadMm: frontNeckBroadMm ?? this.frontNeckBroadMm,
    backNeckBroadMm: backNeckBroadMm ?? this.backNeckBroadMm,
    frontHookSideHeightMm: frontHookSideHeightMm ?? this.frontHookSideHeightMm,
    pattiHookSideHeightMm: pattiHookSideHeightMm ?? this.pattiHookSideHeightMm,
    pattiStitchSideHeightMm:
        pattiStitchSideHeightMm ?? this.pattiStitchSideHeightMm,
    sideSeamMm: sideSeamMm ?? this.sideSeamMm,
    hookSeamMm: hookSeamMm ?? this.hookSeamMm,
    topMarginMm: topMarginMm ?? this.topMarginMm,
    bottomMarginMm: bottomMarginMm ?? this.bottomMarginMm,
    armStitchHeightMm: armStitchHeightMm ?? this.armStitchHeightMm,
    shoulderShape: shoulderShape ?? this.shoulderShape,
    includeFrontSeamAllowance:
        includeFrontSeamAllowance ?? this.includeFrontSeamAllowance,
    includeBackSeamAllowance:
        includeBackSeamAllowance ?? this.includeBackSeamAllowance,
    paddedCups: paddedCups ?? this.paddedCups,
    cutGrain: cutGrain ?? this.cutGrain,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BlouseCustomization &&
          frontDartDistanceMm == other.frontDartDistanceMm &&
          middleDartHeightMm == other.middleDartHeightMm &&
          middleDartHalfWidthMm == other.middleDartHalfWidthMm &&
          frontNeckBroadMm == other.frontNeckBroadMm &&
          backNeckBroadMm == other.backNeckBroadMm &&
          frontHookSideHeightMm == other.frontHookSideHeightMm &&
          pattiHookSideHeightMm == other.pattiHookSideHeightMm &&
          pattiStitchSideHeightMm == other.pattiStitchSideHeightMm &&
          sideSeamMm == other.sideSeamMm &&
          hookSeamMm == other.hookSeamMm &&
          topMarginMm == other.topMarginMm &&
          bottomMarginMm == other.bottomMarginMm &&
          armStitchHeightMm == other.armStitchHeightMm &&
          shoulderShape == other.shoulderShape &&
          includeFrontSeamAllowance == other.includeFrontSeamAllowance &&
          includeBackSeamAllowance == other.includeBackSeamAllowance &&
          paddedCups == other.paddedCups &&
          cutGrain == other.cutGrain;

  @override
  int get hashCode => Object.hashAll([
    frontDartDistanceMm,
    middleDartHeightMm,
    middleDartHalfWidthMm,
    frontNeckBroadMm,
    backNeckBroadMm,
    frontHookSideHeightMm,
    pattiHookSideHeightMm,
    pattiStitchSideHeightMm,
    sideSeamMm,
    hookSeamMm,
    topMarginMm,
    bottomMarginMm,
    armStitchHeightMm,
    shoulderShape,
    includeFrontSeamAllowance,
    includeBackSeamAllowance,
    paddedCups,
    cutGrain,
  ]);
}

/// Complete input specification handed to the drafting engine.
@immutable
class BlouseDraftRequest {
  const BlouseDraftRequest({
    required this.id,
    required this.measurements,
    this.title,
    this.family = BlouseFamily.threeDart,
    this.opening = BlouseOpening.backOpen,
    this.hasPatti = true,
    this.sleeveStyle = BasicSleeveStyle.basic,
    this.frontNeckStyle = BasicNeckStyle.round,
    this.backNeckStyle = BasicNeckStyle.uDeep,
    this.customization = const BlouseCustomization(),
    this.fitPreset = FitPreset.standardBalanced,
  });

  final String id;
  final String? title;
  final BlouseMeasurements measurements;
  final BlouseFamily family;
  final BlouseOpening opening;
  final bool hasPatti;
  final BasicSleeveStyle sleeveStyle;
  final BasicNeckStyle frontNeckStyle;
  final BasicNeckStyle backNeckStyle;
  final BlouseCustomization customization;
  final FitPreset fitPreset;

  String get templateId {
    final patti = hasPatti ? 'wp' : 'wop';
    return 'blouse.${family.name}.${opening.code.toLowerCase()}.$patti';
  }

  String get displayTitle {
    if (title != null && title!.trim().isNotEmpty) return title!;
    final familyLabel = switch (family) {
      BlouseFamily.threeDart => '3-Dart Basic Blouse',
      BlouseFamily.fourDart => '4-Dart Blouse',
      BlouseFamily.princess => 'Princess Cut Blouse',
      BlouseFamily.katori => 'Katori Blouse',
      BlouseFamily.sabyasachi => 'Sabyasachi Blouse',
    };
    final pattiLabel = hasPatti ? 'With Patti' : 'Without Patti';
    return '$familyLabel · ${opening.label} · $pattiLabel';
  }
}
