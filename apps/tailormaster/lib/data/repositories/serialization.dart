import 'dart:convert';

import 'package:pattern_core/pattern_core.dart';

/// Encodes [BlouseMeasurements] strictly in millimeters as JSON.
String encodeBlouseMeasurements(BlouseMeasurements m) {
  final map = <String, Object?>{...m.toMapMm(), 'source': m.source.name};
  return jsonEncode(map);
}

/// Decodes [BlouseMeasurements] from JSON stored in SQLite.
BlouseMeasurements decodeBlouseMeasurements(String raw) {
  final map = jsonDecode(raw) as Map<String, Object?>;
  double numAt(String key, double fallback) =>
      ((map[key] as num?) ?? fallback).toDouble();

  final sourceName = map['source'] as String?;
  final source = MeasureSource.values.firstWhere(
    (s) => s.name == sourceName,
    orElse: () => MeasureSource.body,
  );

  return BlouseMeasurements(
    lengthMm: numAt('lengthMm', inchToMm(14)),
    upperChestMm: numAt('upperChestMm', inchToMm(36)),
    centerChestMm: numAt('centerChestMm', inchToMm(36)),
    waistMm: numAt('waistMm', inchToMm(30)),
    fullShoulderMm: numAt('fullShoulderMm', inchToMm(14.5)),
    strapWidthMm: numAt('strapWidthMm', inchToMm(2.5)),
    frontNeckDepthMm: numAt('frontNeckDepthMm', inchToMm(7)),
    backNeckDepthMm: numAt('backNeckDepthMm', inchToMm(9.5)),
    frontDartPointMm: numAt('frontDartPointMm', inchToMm(9.5)),
    armholeRoundMm: numAt('armholeRoundMm', inchToMm(16.5)),
    sleeveLengthMm: numAt('sleeveLengthMm', inchToMm(7)),
    sleeveRoundMm: numAt('sleeveRoundMm', inchToMm(12)),
    middleHandRoundMm: numAt('middleHandRoundMm', inchToMm(12.5)),
    source: source,
  );
}

/// Encodes [BlouseCustomization] overrides as JSON.
String encodeBlouseCustomization(BlouseCustomization c) => jsonEncode({
  'frontDartDistanceMm': c.frontDartDistanceMm,
  'middleDartHeightMm': c.middleDartHeightMm,
  'middleDartHalfWidthMm': c.middleDartHalfWidthMm,
  'frontNeckBroadMm': c.frontNeckBroadMm,
  'backNeckBroadMm': c.backNeckBroadMm,
  'frontHookSideHeightMm': c.frontHookSideHeightMm,
  'pattiHookSideHeightMm': c.pattiHookSideHeightMm,
  'pattiStitchSideHeightMm': c.pattiStitchSideHeightMm,
  'sideSeamMm': c.sideSeamMm,
  'hookSeamMm': c.hookSeamMm,
  'topMarginMm': c.topMarginMm,
  'bottomMarginMm': c.bottomMarginMm,
  'armStitchHeightMm': c.armStitchHeightMm,
  'shoulderShape': c.shoulderShape.name,
  'includeFrontSeamAllowance': c.includeFrontSeamAllowance,
  'includeBackSeamAllowance': c.includeBackSeamAllowance,
  'paddedCups': c.paddedCups,
  'cutGrain': c.cutGrain.name,
});

/// Decodes [BlouseCustomization] overrides from JSON.
BlouseCustomization decodeBlouseCustomization(String raw) {
  final map = jsonDecode(raw) as Map<String, Object?>;
  double? opt(String key) => (map[key] as num?)?.toDouble();

  return BlouseCustomization(
    frontDartDistanceMm: opt('frontDartDistanceMm'),
    middleDartHeightMm: opt('middleDartHeightMm'),
    middleDartHalfWidthMm: opt('middleDartHalfWidthMm'),
    frontNeckBroadMm: opt('frontNeckBroadMm'),
    backNeckBroadMm: opt('backNeckBroadMm'),
    frontHookSideHeightMm: opt('frontHookSideHeightMm'),
    pattiHookSideHeightMm: opt('pattiHookSideHeightMm'),
    pattiStitchSideHeightMm: opt('pattiStitchSideHeightMm'),
    sideSeamMm: opt('sideSeamMm'),
    hookSeamMm: opt('hookSeamMm'),
    topMarginMm: opt('topMarginMm'),
    bottomMarginMm: opt('bottomMarginMm'),
    armStitchHeightMm: opt('armStitchHeightMm'),
    shoulderShape: ShoulderShape.values.firstWhere(
      (s) => s.name == map['shoulderShape'],
      orElse: () => ShoulderShape.straight,
    ),
    includeFrontSeamAllowance:
        (map['includeFrontSeamAllowance'] as bool?) ?? true,
    includeBackSeamAllowance:
        (map['includeBackSeamAllowance'] as bool?) ?? true,
    paddedCups: (map['paddedCups'] as bool?) ?? false,
    cutGrain: GrainType.values.firstWhere(
      (g) => g.name == map['cutGrain'],
      orElse: () => GrainType.straight,
    ),
  );
}

/// Encodes selected modular blouse components as JSON.
String encodeSelectedComponents({
  required BlouseFamily family,
  required BlouseOpening opening,
  required bool hasPatti,
  required BasicSleeveStyle sleeveStyle,
  required BasicNeckStyle frontNeckStyle,
  required BasicNeckStyle backNeckStyle,
  required String fitPresetId,
  String? presetSize,
}) => jsonEncode({
  'family': family.name,
  'opening': opening.name,
  'hasPatti': hasPatti,
  'sleeveStyle': sleeveStyle.name,
  'frontNeckStyle': frontNeckStyle.name,
  'backNeckStyle': backNeckStyle.name,
  'fitPresetId': fitPresetId,
  'presetSize': presetSize,
});

Map<String, Object?> decodeJsonMap(String raw) {
  if (raw.trim().isEmpty) return const {};
  return jsonDecode(raw) as Map<String, Object?>;
}
