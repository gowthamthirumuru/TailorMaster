import 'package:meta/meta.dart';

import '../math/units.dart';

/// Regional / boutique fit preset controlling wearing ease, seam margins,
/// and armhole curve fullness. Isolated here so Phase 11 muslin testing can
/// tune fit constants cleanly without touching formula logic.
@immutable
class FitPreset {
  const FitPreset({
    required this.id,
    required this.label,
    required this.description,
    required this.bustEaseIn,
    required this.upperChestEaseIn,
    required this.waistEaseIn,
    required this.sleeveCapEaseIn,
    required this.defaultSideSeamIn,
    required this.defaultHookSeamIn,
    required this.topMarginIn,
    required this.bottomMarginIn,
    required this.armholeBackBellyFactor,
    required this.armholeFrontBellyFactor,
    required this.frontArmholeScoopIn,
  });

  final String id;
  final String label;
  final String description;

  /// Ease added ONLY when `MeasureSource == MeasureSource.body`.
  final double bustEaseIn;
  final double upperChestEaseIn;
  final double waistEaseIn;

  /// Extra arc length distributed along sleeve cap crown vs bodice armhole.
  final double sleeveCapEaseIn;

  final double defaultSideSeamIn;
  final double defaultHookSeamIn;
  final double topMarginIn;
  final double bottomMarginIn;

  /// Cubic Bézier vertical belly weight shaping back/front armhole roundness.
  final double armholeBackBellyFactor;
  final double armholeFrontBellyFactor;

  /// Extra inward scoop on front armhole preventing armpit bunching.
  final double frontArmholeScoopIn;

  double get bustEaseMm => inchToMm(bustEaseIn);
  double get upperChestEaseMm => inchToMm(upperChestEaseIn);
  double get waistEaseMm => inchToMm(waistEaseIn);
  double get sleeveCapEaseMm => inchToMm(sleeveCapEaseIn);

  static const FitPreset standardBalanced = FitPreset(
    id: 'standard_balanced',
    label: 'Standard Balanced',
    description: 'Clean fitted Indian blouse with balanced comfort ease.',
    bustEaseIn: 0.0,
    upperChestEaseIn: 0.0,
    waistEaseIn: 0.0,
    sleeveCapEaseIn: 0.6,
    defaultSideSeamIn: 2.0,
    defaultHookSeamIn: 0.5,
    topMarginIn: 0.5,
    bottomMarginIn: 0.5,
    armholeBackBellyFactor: 0.40,
    armholeFrontBellyFactor: 0.38,
    frontArmholeScoopIn: 0.50,
  );

  static const FitPreset bodyMeasurementsFitted = FitPreset(
    id: 'body_fitted',
    label: 'Fitted Body Ease',
    description: 'Adds classic saree-blouse wearing ease to raw body measures.',
    bustEaseIn: 1.5,
    upperChestEaseIn: 0.5,
    waistEaseIn: 0.5,
    sleeveCapEaseIn: 0.6,
    defaultSideSeamIn: 2.0,
    defaultHookSeamIn: 0.5,
    topMarginIn: 0.5,
    bottomMarginIn: 0.5,
    armholeBackBellyFactor: 0.40,
    armholeFrontBellyFactor: 0.38,
    frontArmholeScoopIn: 0.55,
  );

  static const FitPreset southIndianSnug = FitPreset(
    id: 'south_snug',
    label: 'South Indian Snug',
    description: 'High-support structured fit suited for heavy silk sarees.',
    bustEaseIn: 1.0,
    upperChestEaseIn: 0.25,
    waistEaseIn: 0.25,
    sleeveCapEaseIn: 0.5,
    defaultSideSeamIn: 2.0,
    defaultHookSeamIn: 0.5,
    topMarginIn: 0.5,
    bottomMarginIn: 0.5,
    armholeBackBellyFactor: 0.38,
    armholeFrontBellyFactor: 0.36,
    frontArmholeScoopIn: 0.60,
  );

  static const FitPreset comfortEase = FitPreset(
    id: 'comfort',
    label: 'Comfort Relaxed',
    description: 'Extra breathing room for daily cotton blouses.',
    bustEaseIn: 2.0,
    upperChestEaseIn: 0.75,
    waistEaseIn: 1.0,
    sleeveCapEaseIn: 0.75,
    defaultSideSeamIn: 1.5,
    defaultHookSeamIn: 0.5,
    topMarginIn: 0.5,
    bottomMarginIn: 0.5,
    armholeBackBellyFactor: 0.42,
    armholeFrontBellyFactor: 0.40,
    frontArmholeScoopIn: 0.50,
  );

  static const List<FitPreset> all = [
    standardBalanced,
    bodyMeasurementsFitted,
    southIndianSnug,
    comfortEase,
  ];
}
