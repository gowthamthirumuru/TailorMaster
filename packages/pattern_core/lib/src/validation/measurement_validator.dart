import '../math/units.dart';
import 'diagnostics.dart';

/// Indicates whether measurements were taken directly from the customer's body
/// (requires wearing ease) or copied from a stitched well-fitting garment
/// (already includes ease — zero extra ease added!).
enum MeasureSource { body, stitchedGarment }

/// Validates raw blouse measurements (all values in millimeters).
///
/// Returns blocking [DiagnosticSeverity.error] diagnostics for impossible
/// geometry, [DiagnosticSeverity.warning] for unusual fit ratios, and
/// [DiagnosticSeverity.info] for tailoring best-practice reminders.
List<PatternDiagnostic> validateBlouseMeasurements({
  required double lengthMm,
  required double upperChestMm,
  required double centerChestMm,
  required double waistMm,
  required double fullShoulderMm,
  required double strapWidthMm,
  required double frontNeckDepthMm,
  required double backNeckDepthMm,
  required double frontDartPointMm,
  required double armholeRoundMm,
  required double sleeveLengthMm,
  required double sleeveRoundMm,
  required double middleHandRoundMm,
  MeasureSource source = MeasureSource.body,
}) {
  final out = <PatternDiagnostic>[];

  void checkPositive(
    String field,
    double value, {
    double? minIn,
    double? maxIn,
  }) {
    if (!value.isFinite || value <= 0) {
      out.add(
        PatternDiagnostic(
          code: 'MEAS_NON_POSITIVE',
          severity: DiagnosticSeverity.error,
          field: field,
          message: '$field must be a positive number.',
        ),
      );
      return;
    }
    final inches = mmToInch(value);
    if (minIn != null && inches < minIn) {
      out.add(
        PatternDiagnostic(
          code: 'MEAS_OUT_OF_RANGE_LOW',
          severity: DiagnosticSeverity.warning,
          field: field,
          message: '$field (${inches.toStringAsFixed(2)}") is unusually small.',
          suggestion:
              'Double-check tape reading (typical ≥ ${minIn.toStringAsFixed(1)}").',
        ),
      );
    }
    if (maxIn != null && inches > maxIn) {
      out.add(
        PatternDiagnostic(
          code: 'MEAS_OUT_OF_RANGE_HIGH',
          severity: DiagnosticSeverity.warning,
          field: field,
          message: '$field (${inches.toStringAsFixed(2)}") is unusually large.',
          suggestion:
              'Double-check tape reading (typical ≤ ${maxIn.toStringAsFixed(1)}").',
        ),
      );
    }
  }

  checkPositive('length', lengthMm, minIn: 9.0, maxIn: 24.0);
  checkPositive('upperChest', upperChestMm, minIn: 24.0, maxIn: 60.0);
  checkPositive('centerChest', centerChestMm, minIn: 24.0, maxIn: 64.0);
  checkPositive('waist', waistMm, minIn: 18.0, maxIn: 58.0);
  checkPositive('fullShoulder', fullShoulderMm, minIn: 11.0, maxIn: 22.0);
  checkPositive('strapWidth', strapWidthMm, minIn: 1.0, maxIn: 5.5);
  checkPositive('frontNeckDepth', frontNeckDepthMm, minIn: 2.0, maxIn: 12.0);
  checkPositive('backNeckDepth', backNeckDepthMm, minIn: 0.5, maxIn: 14.0);
  checkPositive('frontDartPoint', frontDartPointMm, minIn: 6.5, maxIn: 15.0);
  checkPositive('armholeRound', armholeRoundMm, minIn: 11.0, maxIn: 26.0);
  checkPositive('sleeveLength', sleeveLengthMm, minIn: 1.0, maxIn: 28.0);
  checkPositive('sleeveRound', sleeveRoundMm, minIn: 6.0, maxIn: 22.0);
  checkPositive('middleHandRound', middleHandRoundMm, minIn: 7.0, maxIn: 24.0);

  if (lengthMm.isFinite && lengthMm > 0) {
    if (backNeckDepthMm >= lengthMm) {
      out.add(
        const PatternDiagnostic(
          code: 'BACK_NECK_EXCEEDS_LENGTH',
          severity: DiagnosticSeverity.error,
          field: 'backNeckDepth',
          message: 'Back neck depth must be smaller than blouse length.',
        ),
      );
    }
    if (frontNeckDepthMm >= lengthMm) {
      out.add(
        const PatternDiagnostic(
          code: 'FRONT_NECK_EXCEEDS_LENGTH',
          severity: DiagnosticSeverity.error,
          field: 'frontNeckDepth',
          message: 'Front neck depth must be smaller than blouse length.',
        ),
      );
    }
    if (frontDartPointMm >= lengthMm) {
      out.add(
        const PatternDiagnostic(
          code: 'APEX_EXCEEDS_LENGTH',
          severity: DiagnosticSeverity.error,
          field: 'frontDartPoint',
          message: 'Front dart point (apex) must be less than blouse length.',
        ),
      );
    }
  }

  if (fullShoulderMm.isFinite &&
      fullShoulderMm > 0 &&
      strapWidthMm >= fullShoulderMm / 2) {
    out.add(
      const PatternDiagnostic(
        code: 'STRAP_EXCEEDS_HALF_SHOULDER',
        severity: DiagnosticSeverity.error,
        field: 'strapWidth',
        message: 'Strap width must be smaller than half of full shoulder.',
      ),
    );
  }

  if (waistMm.isFinite && centerChestMm.isFinite && waistMm > centerChestMm) {
    out.add(
      const PatternDiagnostic(
        code: 'WAIST_GREATER_THAN_CHEST',
        severity: DiagnosticSeverity.warning,
        field: 'waist',
        message: 'Waist round exceeds center chest measurement.',
        suggestion:
            'Verify both values; intentional for some custom body types.',
      ),
    );
  }

  final cupDeltaIn = mmToInch(centerChestMm - upperChestMm);
  if (cupDeltaIn >= 3.0) {
    out.add(
      PatternDiagnostic(
        code: 'HEAVY_BUST_CUP_DELTA',
        severity: DiagnosticSeverity.info,
        field: 'centerChest',
        message:
            'Cup delta is ${cupDeltaIn.toStringAsFixed(1)}" (full bust vs upper chest).',
        suggestion:
            'Double Katori or Princess Cut provides smoother bust shaping than 3-Dart.',
      ),
    );
  }

  if (mmToInch(backNeckDepthMm) > 9.5) {
    out.add(
      const PatternDiagnostic(
        code: 'DEEP_BACK_HARDWARE_TIP',
        severity: DiagnosticSeverity.info,
        field: 'backNeckDepth',
        message: 'Deep back neck (> 9.5") detected.',
        suggestion:
            'Shoulder reduction applied. Consider a back dori tie or hidden bra-strap loops.',
      ),
    );
  }

  if (source == MeasureSource.stitchedGarment) {
    out.add(
      const PatternDiagnostic(
        code: 'STITCHED_SOURCE_NO_EASE',
        severity: DiagnosticSeverity.info,
        message:
            'Using stitched-blouse measurements (zero extra wearing ease added).',
      ),
    );
  }

  return out;
}
