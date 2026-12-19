import 'package:pattern_core/pattern_core.dart';
import 'package:test/test.dart';

void main() {
  group('units', () {
    test('round-trips inches and millimeters accurately', () {
      expect(mmToInch(inchToMm(15.5)), closeTo(15.5, 1e-9));
      expect(inchToMm(1.0), 25.4);
    });

    test('round-trips centimeters and millimeters accurately', () {
      expect(mmToCm(cmToMm(102.5)), closeTo(102.5, 1e-9));
      expect(cmToMm(5.0), 50.0);
    });

    test('converts millimeters to PDF points and HPGL units', () {
      expect(mmToPt(kMmPerInch), closeTo(72.0, 1e-9));
      expect(mmToHpgl(kMmPerInch), 1016);
      expect(mmToHpgl(1.0), 40);
    });

    test('formats measurements with unit suffix', () {
      expect(formatMeasurement(inchToMm(40.0), DisplayUnit.inches), '40.00 in');
      expect(
        formatMeasurement(cmToMm(5.0), DisplayUnit.centimeters),
        '5.00 cm',
      );
    });
  });
}
