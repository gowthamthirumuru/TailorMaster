import 'units.dart';

/// User-selectable display format for tailoring measurements, guides, and rulers.
enum MeasurementDisplayFormat {
  /// Decimal inches (e.g. `10.25 in`).
  inchesDecimal(
    label: 'Inches (Decimal)',
    shortLabel: 'in',
    displayUnit: DisplayUnit.inches,
    useFractions: false,
  ),

  /// Tailor measuring-tape fractions rounded to nearest `1/8"`
  /// (e.g. `10¼"`, `5⅜"`, `3½"`).
  inchesFraction(
    label: 'Inches (Fractions ⅛")',
    shortLabel: '⅛"',
    displayUnit: DisplayUnit.inches,
    useFractions: true,
  ),

  /// Metric centimeters (e.g. `26.0 cm`).
  centimeters(
    label: 'Centimeters (cm)',
    shortLabel: 'cm',
    displayUnit: DisplayUnit.centimeters,
    useFractions: false,
  );

  const MeasurementDisplayFormat({
    required this.label,
    required this.shortLabel,
    required this.displayUnit,
    required this.useFractions,
  });

  final String label;
  final String shortLabel;
  final DisplayUnit displayUnit;
  final bool useFractions;
}

const List<String> _eighthGlyphs = [
  '',
  '⅛',
  '¼',
  '⅜',
  '½',
  '⅝',
  '¾',
  '⅞',
];

/// Formats [mm] into crisp **tailor measuring-tape inch fractions** rounded to
/// the nearest `1/8"` (`⅛`, `¼`, `⅜`, `½`, `⅝`, `¾`, `⅞`).
///
/// Maximum rounding error is `1/16" = 1.5875 mm` — matching physical Indian
/// tailoring tape ticks exactly.
String formatTailorFractionInches(double mm) {
  if (!mm.isFinite) return '0"';
  final negative = mm < 0;
  final totalEighths = (mmToInch(mm.abs()) * 8.0).round();
  if (totalEighths == 0) return '0"';

  final whole = totalEighths ~/ 8;
  final rem = totalEighths % 8;
  final sign = negative ? '-' : '';
  if (whole == 0) {
    return '$sign${_eighthGlyphs[rem]}"';
  }
  if (rem == 0) {
    return '$sign$whole"';
  }
  return '$sign$whole${_eighthGlyphs[rem]}"';
}

/// Formats [mm] according to [unit] and optional [useFractions].
String formatDisplayMeasurement(
  double mm,
  DisplayUnit unit, {
  bool useFractions = false,
  int fractionDigits = 2,
}) {
  if (unit == DisplayUnit.inches && useFractions) {
    return formatTailorFractionInches(mm);
  }
  return formatMeasurement(mm, unit, fractionDigits: fractionDigits);
}

/// Formats [mm] using a user-selected [MeasurementDisplayFormat].
String formatWithDisplayFormat(
  double mm,
  MeasurementDisplayFormat format, {
  int fractionDigits = 2,
}) {
  return formatDisplayMeasurement(
    mm,
    format.displayUnit,
    useFractions: format.useFractions,
    fractionDigits: fractionDigits,
  );
}
