import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:pattern_core/pattern_core.dart';

/// Encodes [BlouseMeasurements] strictly in millimeters as JSON.
String encodeBlouseMeasurements(BlouseMeasurements m) {
  final map = <String, Object?>{...m.toMapMm(), 'source': m.source.name};
  return jsonEncode(map);
}

T _parseEnum<T extends Enum>(
  List<T> values,
  Object? raw,
  T fallback,
  String fieldName,
) {
  if (raw == null) return fallback;
  final name = raw.toString();
  for (final v in values) {
    if (v.name == name) return v;
  }
  debugPrint(
    'TailorMaster serialization: unknown $fieldName "$name", falling back to ${fallback.name}',
  );
  return fallback;
}

/// Decodes [BlouseMeasurements] from JSON stored in SQLite.
BlouseMeasurements decodeBlouseMeasurements(String raw) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map) {
    throw const FormatException('BlouseMeasurements JSON is not an object.');
  }
  final map = decoded.cast<String, Object?>();
  double numAt(String key, double fallback) {
    final v = map[key];
    return (v is num && v.isFinite) ? v.toDouble() : fallback;
  }

  final source = _parseEnum(
    MeasureSource.values,
    map['source'],
    MeasureSource.body,
    'MeasureSource',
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
  final decoded = jsonDecode(raw);
  if (decoded is! Map) {
    throw const FormatException('BlouseCustomization JSON is not an object.');
  }
  final map = decoded.cast<String, Object?>();
  double? opt(String key) {
    final v = map[key];
    return (v is num && v.isFinite) ? v.toDouble() : null;
  }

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
    shoulderShape: _parseEnum(
      ShoulderShape.values,
      map['shoulderShape'],
      ShoulderShape.straight,
      'ShoulderShape',
    ),
    includeFrontSeamAllowance:
        (map['includeFrontSeamAllowance'] as bool?) ?? true,
    includeBackSeamAllowance:
        (map['includeBackSeamAllowance'] as bool?) ?? true,
    paddedCups: (map['paddedCups'] as bool?) ?? false,
    cutGrain: _parseEnum(
      GrainType.values,
      map['cutGrain'],
      GrainType.straight,
      'GrainType',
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
  CollarStyle collarStyle = CollarStyle.none,
  BackDropStyle backDropStyle = BackDropStyle.none,
  PatchStyle patchStyle = PatchStyle.none,
  required String fitPresetId,
  String? presetSize,
}) => jsonEncode({
  'family': family.name,
  'opening': opening.name,
  'hasPatti': hasPatti,
  'sleeveStyle': sleeveStyle.name,
  'frontNeckStyle': frontNeckStyle.name,
  'backNeckStyle': backNeckStyle.name,
  'collarStyle': collarStyle.name,
  'backDropStyle': backDropStyle.name,
  'patchStyle': patchStyle.name,
  'fitPresetId': fitPresetId,
  'presetSize': presetSize,
});

Map<String, Object?> decodeJsonMap(String raw) {
  if (raw.trim().isEmpty) return const {};
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map) return decoded.cast<String, Object?>();
  } catch (e) {
    debugPrint('TailorMaster serialization: malformed JSON map: $e');
  }
  return const {};
}
