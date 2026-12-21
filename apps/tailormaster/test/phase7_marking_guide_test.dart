import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tailormaster/core/theme/studio_themes.dart';
import 'package:tailormaster/features/outputs/marking_guide/marking_guide_screen.dart';
import 'package:tailormaster/features/outputs/output_hub_screen.dart';
import 'package:tailormaster/features/studio/state/studio_session_provider.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('OutputHubScreen lists all 5 sequential outputs on 390x844', (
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
          home: OutputHubScreen(draftId: draftId),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Step-by-Step Marking Guide'), findsOneWidget);
    expect(find.text('READY'), findsWidgets);
    expect(find.text('PHASE 8'), findsNothing);
    expect(find.text('PHASE 10'), findsNothing);
    expect(find.text('Tiled A4 / A3 PDF (100% Scale)'), findsOneWidget);
    expect(find.text('A0 / 24" Roll Wide-Format PDF'), findsOneWidget);
    expect(find.text('Projector Cutting Mode'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Plotter & Laser Exports (.plt, .dxf, .svg)'),
      200,
    );
    expect(
      find.text('Plotter & Laser Exports (.plt, .dxf, .svg)'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'MarkingGuideScreen navigates steps, marks done, toggles units, and opens stitching order',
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
            home: MarkingGuideScreen(draftId: draftId),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Starts at Step 1 of Back piece
      expect(find.text('Marking Guide'), findsOneWidget);
      expect(find.textContaining('0 / '), findsOneWidget);
      expect(find.text('Step 1 of 6'), findsOneWidget);

      // Mark Step 1 done -> counter updates to 1 / N and advances to Step 2
      await tester.ensureVisible(find.text('Mark Done & Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mark Done & Next'));
      await tester.pumpAndSettle();
      expect(find.textContaining('1 / '), findsOneWidget);
      expect(find.text('Step 2 of 6'), findsOneWidget);
      expect(find.textContaining(' in'), findsWidgets);

      // Toggle unit cycle: in -> tailor fractions (⅛") -> cm
      await tester.tap(find.text('in'));
      await tester.pumpAndSettle();
      expect(find.text('⅛"'), findsOneWidget);
      await tester.tap(find.text('⅛"'));
      await tester.pumpAndSettle();
      expect(find.text('cm'), findsOneWidget);
      expect(find.textContaining(' cm'), findsWidgets);

      // Navigate Prev -> back to Step 1 (shows Marked Done)
      await tester.tap(find.text('Prev'));
      await tester.pumpAndSettle();
      expect(find.text('Step 1 of 6'), findsOneWidget);
      expect(find.text('Marked Done'), findsOneWidget);

      // Open Easy Stitching Order sheet
      await tester.tap(find.byTooltip('Stitching Order'));
      await tester.pumpAndSettle();
      expect(find.text('Easy Stitching Order'), findsOneWidget);
      expect(find.text('1. Staystitch curves'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('MarkingGuideScreen renders cleanly on tablet 1024x768', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 768);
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
          home: MarkingGuideScreen(draftId: draftId),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Step 1 of 6'), findsOneWidget);
    expect(find.text('View 9-Step Easy Stitching Order'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'MarkingGuideScreen fits compact 360x640 screen without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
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
            home: MarkingGuideScreen(draftId: draftId),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Step 1 of 6'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
