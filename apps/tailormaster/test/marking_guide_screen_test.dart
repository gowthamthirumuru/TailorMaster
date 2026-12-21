import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tailormaster/core/theme/studio_themes.dart';
import 'package:tailormaster/features/outputs/marking_guide/marking_guide_screen.dart';
import 'package:tailormaster/features/studio/state/studio_session_provider.dart';

void main() {
  testWidgets(
    'MarkingGuide v2 shows progressive curve dots, precision toggle, fullscreen & Mark Done & Next',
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

      // Starts on Back Part Step 1 of 6 (with exact measureRows & optimal step count)
      expect(find.text('Step 1 of 6'), findsOneWidget);
      expect(find.text('Box Width (A → D)'), findsOneWidget);
      expect(find.text('Mark Done & Next'), findsOneWidget);

      // Mark Done & Next advances straight to Neck Curve Step 2 with 45° diagonal & dot table!
      await tester.ensureVisible(find.text('Mark Done & Next'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mark Done & Next'));
      await tester.pumpAndSettle();

      expect(find.text('Step 2 of 6'), findsOneWidget);
      expect(find.text('Mark Back Neck Curve'), findsOneWidget);
      expect(find.textContaining('45° Diagonal'), findsOneWidget);
      expect(find.text('1'), findsWidgets);

      // Toggle Precision Std -> Hi cleanly without losing completed step
      expect(find.text('Std'), findsOneWidget);
      await tester.tap(find.text('Std'));
      await tester.pumpAndSettle();
      expect(find.text('Hi'), findsOneWidget);
      expect(
        container
            .read(studioSessionProvider)
            .completedMarkingSteps
            .contains('back:v2:setup_box'),
        isTrue,
      );

      // Switch inches -> tailor fractions (⅛") -> cm live without losing progress
      await tester.tap(find.text('in'));
      await tester.pumpAndSettle();
      expect(find.text('⅛"'), findsOneWidget);
      await tester.tap(find.text('⅛"'));
      await tester.pumpAndSettle();
      expect(find.text('cm'), findsOneWidget);

      // Scroll back up to diagram toolbar and verify Full Screen hides AppBar & restores cleanly
      await tester.drag(find.byType(ListView).first, const Offset(0, 800));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Full Screen'));
      await tester.pumpAndSettle();
      expect(find.byType(AppBar), findsNothing);
      await tester.tap(find.byTooltip('Exit Full Screen'));
      await tester.pumpAndSettle();
      expect(find.byType(AppBar), findsOneWidget);

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('MarkingGuide v2 renders cleanly on narrow 360x640 phone', (
    tester,
  ) async {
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

    expect(find.text('Marking Guide'), findsOneWidget);
    expect(find.text('Step 1 of 6'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
