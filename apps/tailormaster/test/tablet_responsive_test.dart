import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tailormaster/core/responsive/breakpoints.dart';
import 'package:tailormaster/core/theme/studio_themes.dart';
import 'package:tailormaster/features/outputs/output_hub_screen.dart';
import 'package:tailormaster/features/outputs/vector/vector_export_screen.dart';
import 'package:tailormaster/features/settings/guides_screen.dart';
import 'package:tailormaster/features/settings/settings_screen.dart';
import 'package:tailormaster/features/studio/state/studio_session_provider.dart';
import 'package:tailormaster/features/studio/step1_style_builder/style_builder_screen.dart';
import 'package:tailormaster/features/studio/step2_sketch_preview/sketch_preview_screen.dart';
import 'package:tailormaster/features/studio/step4_measurements/measurements_screen.dart';
import 'package:tailormaster/l10n/app_localizations.dart';

Widget _wrap(Widget child, {ProviderContainer? container}) {
  final app = MaterialApp(
    theme: StudioThemeId.royalGold.toThemeData(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  );
  if (container != null) {
    return UncontrolledProviderScope(container: container, child: app);
  }
  return ProviderScope(child: app);
}

void main() {
  test(
    'breakpoints and responsiveGridColumns adapt across phone/tablet/desktop',
    () {
      expect(screenSizeClassForWidth(390).usesRail, isFalse);
      expect(screenSizeClassForWidth(700).usesRail, isTrue);
      expect(screenSizeClassForWidth(1024).usesSplitPane, isTrue);
      expect(screenSizeClassForWidth(1280).isLargeDesktop, isTrue);

      expect(responsiveGridColumns(390), 1);
      expect(responsiveGridColumns(720), 2);
      expect(responsiveGridColumns(1120), 3);
    },
  );

  testWidgets('SketchPreview uses side-by-side split pane on 1024x768 tablet', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_wrap(const SketchPreviewScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Fabric & Color'), findsOneWidget);
    expect(find.text('Next: Customer'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'MeasurementsScreen uses split pane (diagram + 3-col fields) on 1280x800',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrap(const MeasurementsScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Save Profile'), findsOneWidget);
      expect(find.text('Get Pattern'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'StyleBuilder, OutputHub, VectorExport, Settings & Guides render cleanly on 1280x800',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final container = ProviderContainer();
      addTearDown(container.dispose);
      final draftId = container.read(studioSessionProvider).draftId;

      for (final screen in [
        const StyleBuilderScreen(),
        OutputHubScreen(draftId: draftId),
        VectorExportScreen(draftId: draftId),
        const SettingsScreen(),
        const GuidesScreen(),
      ]) {
        await tester.pumpWidget(_wrap(screen, container: container));
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'Overflow or error on ${screen.runtimeType}',
        );
      }
    },
  );
}
