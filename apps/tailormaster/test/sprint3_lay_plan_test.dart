import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:tailormaster/core/theme/studio_themes.dart';
import 'package:tailormaster/features/outputs/lay_plan/cloth_lay_plan_screen.dart';
import 'package:tailormaster/features/outputs/lay_plan/lay_plan_pdf_renderer.dart';
import 'package:tailormaster/features/studio/state/studio_session_provider.dart';

void main() {
  testWidgets('ClothLayPlanScreen renders meterage, cloth width chips & safety', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container
        .read(studioSessionProvider.notifier)
        .updateStyle(family: BlouseFamily.oneShoulderAsymmetric);
    final draftId = container.read(studioSessionProvider).draftId;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: StudioThemeId.royalGold.toThemeData(),
          home: ClothLayPlanScreen(draftId: draftId),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cloth Lay-Plan & Safety'), findsOneWidget);
    expect(find.text('Main Fabric'), findsOneWidget);
    expect(find.text('Lining (Asthar)'), findsOneWidget);
    expect(find.text('36" Cotton'), findsOneWidget);
    expect(find.text('44" Saree / Silk'), findsOneWidget);
    await tester.tap(find.text('44" Saree / Silk'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.textContaining('Asymmetric Cut'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('generateClothLayPlanPdf builds valid non-empty A4 PDF bytes', () async {
    final doc = const DraftingEngine().draftBlouse(
      BlouseDraftRequest(
        id: 'lay_pdf_test',
        family: BlouseFamily.doubleKatori,
        measurements: standardBlouseMeasurementsForSize(36),
      ),
    );
    final layout = nestPatternForRoll(
      doc,
      rollWidthMm: FabricRollWidth.cloth36In.widthMm,
    );
    final checks = runPreCutSanityChecks(doc);
    final bytes = await generateClothLayPlanPdf(
      document: doc,
      layout: layout,
      rollWidth: FabricRollWidth.cloth36In,
      safetyChecks: checks,
    );
    expect(bytes.length, greaterThan(1000));
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}
