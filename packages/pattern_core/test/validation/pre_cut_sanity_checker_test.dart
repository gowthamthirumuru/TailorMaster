import 'package:pattern_core/pattern_core.dart';
import 'package:test/test.dart';

void main() {
  const engine = DraftingEngine();
  final size36 = standardBlouseMeasurementsForSize(36);

  test('asymmetric one-shoulder emits SINGLE_LAYER_CUT_WARNING', () {
    final doc = engine.draftBlouse(
      BlouseDraftRequest(
        id: 'pc_onesh',
        family: BlouseFamily.oneShoulderAsymmetric,
        measurements: size36,
      ),
    );
    final checks = runPreCutSanityChecks(doc);
    expect(checks.any((c) => c.code == 'SINGLE_LAYER_CUT_WARNING'), isTrue);
    expect(checks.any((c) => c.isBlocking), isFalse);
  });

  test('corset bustier emits boning support note and zero blocking errors', () {
    final doc = engine.draftBlouse(
      BlouseDraftRequest(
        id: 'pc_corset',
        family: BlouseFamily.corsetBustier,
        measurements: size36,
      ),
    );
    final checks = runPreCutSanityChecks(doc);
    expect(checks.any((c) => c.code == 'STRAPLESS_BONING_NOTE'), isTrue);
    expect(checks.any((c) => c.isBlocking), isFalse);
  });

  test('standard 3-dart blouse passes with zero blocking errors', () {
    final doc = engine.draftBlouse(
      BlouseDraftRequest(
        id: 'pc_3d',
        family: BlouseFamily.threeDart,
        measurements: size36,
      ),
    );
    final checks = runPreCutSanityChecks(doc);
    expect(checks.any((c) => c.isBlocking), isFalse);
  });
}
