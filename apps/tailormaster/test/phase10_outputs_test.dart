import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tailormaster/core/theme/studio_themes.dart';
import 'package:tailormaster/features/outputs/projector/projector_screen.dart';
import 'package:tailormaster/features/outputs/roll_pdf/roll_pdf_renderer.dart';
import 'package:tailormaster/features/outputs/roll_pdf/roll_pdf_screen.dart';
import 'package:tailormaster/features/outputs/vector/vector_export_screen.dart';
import 'package:tailormaster/features/studio/state/studio_session_provider.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'generateRollPatternPdf outputs valid single-page true-scale A0 PDF',
    () async {
      const engine = DraftingEngine();
      final doc = engine.draftBlouse(
        BlouseDraftRequest(
          id: 'roll-40',
          title: 'Size 40 Roll',
          measurements: standardBlouseMeasurementsForSize(40),
        ),
      );
      final layout = nestPatternForRoll(
        doc,
        rollWidthMm: FabricRollWidth.a0.widthMm,
      );
      final bytes = await generateRollPatternPdf(document: doc, layout: layout);
      final ascii = latin1.decode(bytes);

      expect(ascii.startsWith('%PDF-'), isTrue);
      expect(RegExp(r'/Type\s*/Page\b').allMatches(ascii).length, 1);

      final match = RegExp(
        r'/MediaBox\s*\[\s*0\s+0\s+([\d.]+)\s+([\d.]+)\s*\]',
      ).firstMatch(ascii)!;
      final widthPt = double.parse(match.group(1)!);
      expect(widthPt, closeTo(mmToPt(FabricRollWidth.a0.widthMm), 1.0));
    },
  );

  testWidgets('RollPdfScreen switches roll widths cleanly on 390x844', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    final draftId = container.read(studioSessionProvider).draftId;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: StudioThemeId.royalGold.toThemeData(),
          home: RollPdfScreen(draftId: draftId),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Roll PDF & Yardage'), findsOneWidget);
    expect(find.text('Est. Main Cloth'), findsOneWidget);

    await tester.ensureVisible(find.text('A0 (841 mm)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('A0 (841 mm)'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'ProjectorScreen toggles calibrate handles, palette & help sheet',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final container = ProviderContainer();
      addTearDown(container.dispose);
      final draftId = container.read(studioSessionProvider).draftId;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: StudioThemeId.royalGold.toThemeData(),
            home: ProjectorScreen(draftId: draftId),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Projector Mode'), findsOneWidget);
      await tester.tap(find.text('Calibrate'));
      await tester.pumpAndSettle();
      expect(find.text('TL'), findsWidgets);
      expect(find.text('BR'), findsOneWidget);

      await tester.ensureVisible(find.text('Neon'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Neon'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Setup Help'));
      await tester.pumpAndSettle();
      expect(find.text('Projector Setup & Latency Tips'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('VectorExportScreen switches between .dxf, .svg, and .plt', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    final draftId = container.read(studioSessionProvider).draftId;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: StudioThemeId.royalGold.toThemeData(),
          home: VectorExportScreen(draftId: draftId),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final listScroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Export & Share .DXF'),
      200,
      scrollable: listScroll,
    );
    expect(find.text('Export & Share .DXF'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('.svg'),
      -200,
      scrollable: listScroll,
    );
    await tester.ensureVisible(find.text('.svg'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('.svg'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Export & Share .SVG'),
      200,
      scrollable: listScroll,
    );
    expect(find.text('Export & Share .SVG'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('.plt'),
      -200,
      scrollable: listScroll,
    );
    await tester.ensureVisible(find.text('.plt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('.plt'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Export & Share .PLT'),
      200,
      scrollable: listScroll,
    );
    expect(find.text('Export & Share .PLT'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
