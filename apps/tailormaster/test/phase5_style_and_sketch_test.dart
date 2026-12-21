import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:tailormaster/core/theme/studio_themes.dart';
import 'package:tailormaster/features/studio/state/studio_session_provider.dart';
import 'package:tailormaster/features/studio/step1_style_builder/style_builder_screen.dart';
import 'package:tailormaster/features/studio/step2_sketch_preview/fabric_swatches.dart';
import 'package:tailormaster/features/studio/step2_sketch_preview/sketch_preview_screen.dart';

void main() {
  testWidgets('StyleBuilder switches FO/BO, WP/WOP, Sleeve and Front Neck', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: StudioThemeId.royalGold.toThemeData(),
          home: const StyleBuilderScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Front Open (FO)'));
    await tester.pumpAndSettle();
    expect(
      container.read(studioSessionProvider).opening,
      BlouseOpening.frontOpen,
    );

    await tester.tap(find.text('45° Cross Cut'));
    await tester.pumpAndSettle();
    expect(
      container.read(studioSessionProvider).customization.cutGrain,
      GrainType.crossBias45,
    );

    await tester.tap(find.text('Sleeve (${BasicSleeveStyle.values.length})'));
    await tester.pumpAndSettle();
    final elbow = find.text('Elbow Sleeve');
    await tester.scrollUntilVisible(
      elbow,
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(elbow);
    await tester.pumpAndSettle();
    await tester.tap(elbow);
    await tester.pumpAndSettle();
    expect(
      container.read(studioSessionProvider).sleeveStyle,
      BasicSleeveStyle.elbow,
    );

    await tester.ensureVisible(find.text('Front Neck'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Front Neck'));
    await tester.pumpAndSettle();
    final boat = find.text('Boat Neck');
    await tester.scrollUntilVisible(
      boat,
      120,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.ensureVisible(boat);
    await tester.pumpAndSettle();
    await tester.tap(boat);
    await tester.pumpAndSettle();
    expect(
      container.read(studioSessionProvider).frontNeckStyle,
      BasicNeckStyle.boat,
    );
    // Boat neck front + deep U back surfaces compatibility tip!
    expect(find.textContaining('Boat neck front pairs best'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('StyleBuilder tablet 1024x768 shows live split-pane sketch', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: StudioThemeId.royalGold.toThemeData(),
          home: const StyleBuilderScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('LIVE BLOUSE'), findsOneWidget);
    expect(find.text('FRONT'), findsOneWidget);
    expect(find.text('BACK'), findsOneWidget);
    final err = tester.takeException();
    expect(err, isNull, reason: err?.toString());
  });

  testWidgets('SketchPreview toggles Both/Front/Back and applies swatch', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: StudioThemeId.royalGold.toThemeData(),
          home: const SketchPreviewScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('FRONT'), findsOneWidget);
    expect(find.text('BACK'), findsOneWidget);

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('FRONT VIEW'), findsNothing);
    expect(find.text('BACK'), findsOneWidget);

    // Apply first procedural swatch (Zari Check)
    container
        .read(studioSessionProvider.notifier)
        .setPreviewSwatch(FabricSwatchId.kanjeevaramCheck.name);
    await tester.pumpAndSettle();
    expect(
      container.read(studioSessionProvider).previewSwatchId,
      FabricSwatchId.kanjeevaramCheck.name,
    );

    await tester.tap(find.text('Clear'));
    await tester.pumpAndSettle();
    expect(container.read(studioSessionProvider).previewSwatchId, isNull);
    expect(tester.takeException(), isNull);
  });
}
