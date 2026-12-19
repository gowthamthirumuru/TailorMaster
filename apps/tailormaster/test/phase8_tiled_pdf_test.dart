import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tailormaster/core/theme/studio_themes.dart';
import 'package:tailormaster/features/outputs/tiled_pdf/tiled_pdf_renderer.dart';
import 'package:tailormaster/features/outputs/tiled_pdf/tiled_pdf_screen.dart';
import 'package:tailormaster/features/settings/settings_screen.dart';
import 'package:tailormaster/features/studio/state/studio_session_provider.dart';
import 'package:tailormaster/l10n/app_localizations.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('tiled_pdf_renderer', () {
    const engine = DraftingEngine();

    test(
      'generates valid true-scale A4 PDF bytes with exact MediaBox & page count',
      () async {
        final doc = engine.draftBlouse(
          BlouseDraftRequest(
            id: 'pdf-40',
            title: 'Size 40 BO WP',
            measurements: standardBlouseMeasurementsForSize(40),
          ),
        );
        final plan = planPdfTiles(
          doc,
          config: const PdfTilePlanConfig(
            paperSize: PdfPaperSize.a4,
            orientation: PdfOrientation.portrait,
          ),
        );

        final bytes = await generateTiledPatternPdf(
          document: doc,
          plan: plan,
          includeAssemblyCover: true,
        );

        expect(bytes.length, greaterThan(2000));
        final ascii = latin1.decode(bytes);
        expect(ascii.startsWith('%PDF-'), isTrue);

        // Verify exact A4 MediaBox (595.28 x 841.89 pt) is present.
        final mediaBoxMatches = RegExp(
          r'/MediaBox\s*\[\s*0\s+0\s+([\d.]+)\s+([\d.]+)\s*\]',
        ).allMatches(ascii).toList();
        expect(mediaBoxMatches.length, plan.printedTiles.length + 1);
        final w = double.parse(mediaBoxMatches.first.group(1)!);
        final h = double.parse(mediaBoxMatches.first.group(2)!);
        expect(w, closeTo(595.28, 0.5));
        expect(h, closeTo(841.89, 0.5));
      },
    );

    test('generates valid 1-page standalone calibration ruler PDF', () async {
      final bytes = await generateCalibrationRulerPdf(
        paperSize: PdfPaperSize.a4,
      );
      expect(bytes.length, greaterThan(1000));
      final ascii = latin1.decode(bytes);
      expect(ascii.startsWith('%PDF-'), isTrue);
      final pages = RegExp(r'/Type\s*/Page\b').allMatches(ascii).length;
      expect(pages, 1);
    });
  });

  testWidgets(
    'TiledPdfScreen renders controls and switches paper size on phone',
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
            home: TiledPdfScreen(draftId: draftId),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tiled A4 / A3 PDF'), findsOneWidget);
      expect(find.text('Print at 100% / Actual Size'), findsOneWidget);

      await tester.ensureVisible(find.text('A3'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('A3'));
      await tester.pumpAndSettle();

      // Scroll back to the top so the preview header is visible.
      await tester.drag(find.byType(ListView), const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(find.textContaining('A3 ·'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('TiledPdfScreen fits compact 360x640 and tablet 1024x768', (
    tester,
  ) async {
    for (final size in const [Size(360, 640), Size(1024, 768)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final draftId = container.read(studioSessionProvider).draftId;

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: StudioThemeId.royalGold.toThemeData(),
            home: TiledPdfScreen(draftId: draftId),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Tiled A4 / A3 PDF'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
    tester.view.reset();
  });

  testWidgets(
    'SettingsScreen includes standalone calibration ruler print action',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: StudioThemeId.royalGold.toThemeData(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Print Calibration Ruler Only'),
        200,
      );
      expect(find.text('Print Calibration Ruler Only'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
