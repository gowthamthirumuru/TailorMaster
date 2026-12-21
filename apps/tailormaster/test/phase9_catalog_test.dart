import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tailormaster/core/theme/studio_themes.dart';
import 'package:tailormaster/features/studio/state/studio_session_provider.dart';
import 'package:tailormaster/features/studio/step1_style_builder/style_builder_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'StyleBuilder unlocks all 5 blouse families and drafts Princess & Katori',
    (tester) async {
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

      expect(find.text('4-Dart Fitted'), findsOneWidget);
      expect(find.text('Princess Cut'), findsOneWidget);
      expect(find.text('Katori'), findsWidgets);
      expect(find.text('Phase 9'), findsNothing);

      final katoriCard = find.descendant(
        of: find.byType(GridView),
        matching: find.text('Katori'),
      );
      await tester.ensureVisible(katoriCard);
      await tester.pumpAndSettle();
      await tester.tap(katoriCard);
      await tester.pumpAndSettle();

      expect(container.read(studioSessionProvider).family, BlouseFamily.katori);
      final doc = container.read(computedPatternProvider);
      expect(doc.pieceById('katori_cup'), isNotNull);
      expect(doc.hasErrors, isFalse);

      await tester.ensureVisible(find.text('Sabyasachi'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sabyasachi'));
      await tester.pumpAndSettle();
      expect(
        container.read(studioSessionProvider).family,
        BlouseFamily.sabyasachi,
      );
      expect(
        container.read(computedPatternProvider).pieceById('sabya_belt'),
        isNotNull,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
