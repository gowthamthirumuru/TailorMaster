import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:tailormaster/core/theme/studio_themes.dart';
import 'package:tailormaster/features/studio/state/studio_session_provider.dart';
import 'package:tailormaster/features/studio/step5_pattern_canvas/pattern_canvas_screen.dart';

void main() {
  testWidgets(
    'PatternCanvas renders on phone 390x844 with fit badge and legend',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: StudioThemeId.royalGold.toThemeData(),
            home: const PatternCanvasScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Armhole'), findsOneWidget);
      expect(find.text('Cut'), findsOneWidget);
      expect(find.text('Stitch'), findsOneWidget);
      expect(find.text('Customize Drafting'), findsOneWidget);

      await tester.tap(find.byTooltip('Layers'));
      await tester.pumpAndSettle();
      expect(find.text('Pattern Layers'), findsOneWidget);
      await tester.tap(find.text('Construction Grid'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Tablet 1024x768 supports live Side Seam edit, Undo and Redo', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: StudioThemeId.royalGold.toThemeData(),
          home: const PatternCanvasScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Side Seam Allowance'), findsOneWidget);
    await tester.tap(find.byTooltip('Decrease Side Seam Allowance'));
    await tester.pumpAndSettle();
    expect(
      mmToInch(container.read(studioSessionProvider).customization.sideSeamMm!),
      closeTo(1.75, 0.01),
    );

    // Undo restores previous AppSettings default (2.0")
    await tester.tap(find.byTooltip('Undo'));
    await tester.pumpAndSettle();
    expect(
      mmToInch(container.read(studioSessionProvider).customization.sideSeamMm!),
      closeTo(2.0, 0.01),
    );

    // Redo reapplies 1.75"
    await tester.tap(find.byTooltip('Redo'));
    await tester.pumpAndSettle();
    expect(
      mmToInch(container.read(studioSessionProvider).customization.sideSeamMm!),
      closeTo(1.75, 0.01),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Full Screen hides chrome and Exit Full Screen restores it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: StudioThemeId.royalGold.toThemeData(),
          home: const PatternCanvasScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Full Screen'), findsOneWidget);
    expect(find.text('Marking Guide'), findsOneWidget);
    expect(find.text('Customize Drafting'), findsOneWidget);

    await tester.tap(find.byTooltip('Full Screen'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Exit Full Screen'), findsOneWidget);
    expect(find.text('Marking Guide'), findsNothing);
    expect(find.text('Customize Drafting'), findsNothing);
    expect(find.byType(AppBar), findsNothing);

    await tester.tap(find.byTooltip('Exit Full Screen'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Full Screen'), findsOneWidget);
    expect(find.text('Marking Guide'), findsOneWidget);
    expect(find.text('Customize Drafting'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
