/// Exact physical unit conversions used across TailorMaster.
///
/// Internal geometry is ALWAYS stored in millimeters ([double]) to prevent
/// rounding drift across inches, centimeters, PDF points, and HPGL plotter
/// coordinates.
library;

/// Exact millimeters per international inch.
const double kMmPerInch = 25.4;

/// Exact millimeters per centimeter.
const double kMmPerCm = 10.0;

/// Exact PostScript / PDF points per inch.
const double kPtPerInch = 72.0;

/// Exact PDF points per millimeter.
const double kPtPerMm = kPtPerInch / kMmPerInch;

/// Standard HPGL plotter units per millimeter (1016 units per inch).
const double kHpglUnitsPerMm = 40.0;

/// Display unit preference for tailoring inputs, rulers, and callouts.
enum DisplayUnit { inches, centimeters }

/// Converts [value] in inches to millimeters.
double inchToMm(double value) => value * kMmPerInch;

/// Converts [value] in millimeters to inches.
double mmToInch(double value) => value / kMmPerInch;

/// Converts [value] in centimeters to millimeters.
double cmToMm(double value) => value * kMmPerCm;

/// Converts [value] in millimeters to centimeters.
double mmToCm(double value) => value / kMmPerCm;

/// Converts [value] in millimeters to PDF points.
double mmToPt(double value) => value * kPtPerMm;

/// Converts [value] in millimeters to integer HPGL plotter units.
int mmToHpgl(double value) {
  if (!value.isFinite) {
    throw ArgumentError.value(
      value,
      'value',
      'Expected finite millimeter value.',
    );
  }
  return (value * kHpglUnitsPerMm).round();
}

/// Converts a value expressed in [unit] into millimeters.
double toMm(double value, DisplayUnit unit) => switch (unit) {
  DisplayUnit.inches => inchToMm(value),
  DisplayUnit.centimeters => cmToMm(value),
};

/// Converts millimeters into the requested [unit].
double fromMm(double mm, DisplayUnit unit) => switch (unit) {
  DisplayUnit.inches => mmToInch(mm),
  DisplayUnit.centimeters => mmToCm(mm),
};

/// Formats a millimeter measurement cleanly in [unit] without clipping.
String formatMeasurement(
  double mm,
  DisplayUnit unit, {
  int fractionDigits = 2,
}) {
  final converted = fromMm(mm, unit);
  final suffix = unit == DisplayUnit.inches ? 'in' : 'cm';
  return '${converted.toStringAsFixed(fractionDigits)} $suffix';
}
