import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tailormaster/core/theme/studio_themes.dart';
import 'package:tailormaster/core/widgets/tm_button.dart';
import 'package:tailormaster/data/db/app_database.dart';
import 'package:tailormaster/data/repositories/database_providers.dart';
import 'package:tailormaster/data/repositories/tailor_repository.dart';
import 'package:tailormaster/features/outputs/output_hub_screen.dart';
import 'package:tailormaster/features/outputs/projector/projector_screen.dart';
import 'package:tailormaster/features/outputs/tiled_pdf/tiled_pdf_renderer.dart';
import 'package:tailormaster/features/studio/state/studio_session_provider.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Sprint A P0 regressions (tailormaster)', () {
    test(
      'P0-07: calibration ruler PDF renders individually positioned labels',
      () async {
        final bytes = await generateCalibrationRulerPdf();
        final ascii = latin1.decode(bytes);
        expect(ascii.startsWith('%PDF-'), isTrue);
        // Old space-padded Courier drift string must be gone.
        expect(ascii, isNot(contains('0 cm               3 cm')));
        expect(ascii, isNot(contains('0"         1"         2"')));
      },
    );

    testWidgets(
      'P0-08/09/10: Projector draws calibration squares, aligns handles & rotates 90° safely',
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

        await tester.tap(find.text('Calibrate'));
        await tester.pumpAndSettle();
        expect(find.text('TL'), findsWidgets);

        // Rotate 90° twice without layout/constraint exceptions (no RotatedBox bug)
        await tester.ensureVisible(find.byTooltip('Rotate 90°'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Rotate 90°'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Rotate 90°'));
        await tester.pumpAndSettle();

        // Lock Scale disables Reset Calibration button
        await tester.tap(find.byTooltip('Lock Scale'));
        await tester.pumpAndSettle();
        final resetBtn = tester.widget<IconButton>(
          find.widgetWithIcon(IconButton, Icons.restart_alt_rounded),
        );
        expect(resetBtn.onPressed, isNull);

        // Open new Measurements verification sheet and confirm key metrics & pieces
        await tester.tap(find.byTooltip('View Measurements'));
        await tester.pumpAndSettle();
        expect(find.text('Pattern Measurements'), findsOneWidget);
        expect(find.text('Key Fit Metrics'), findsOneWidget);
        expect(find.text('Pieces & Side Lengths'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'P0-11: OutputDraftGate shows not-found on missing draftId and loads exact saved draft',
      (tester) async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        final repo = TailorRepository(db);

        // Save a Katori draft with a distinct ID
        await repo.upsertDraft(
          id: 'saved-katori-123',
          title: 'Saved Katori 40',
          request: BlouseDraftRequest(
            id: 'saved-katori-123',
            title: 'Saved Katori 40',
            family: BlouseFamily.katori,
            measurements: standardBlouseMeasurementsForSize(40),
          ),
        );

        // 1. Missing ID -> explicit not-found state (never silently shows Size 36!)
        final missingContainer = ProviderContainer(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
        );
        addTearDown(missingContainer.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: missingContainer,
            child: MaterialApp(
              theme: StudioThemeId.royalGold.toThemeData(),
              home: const OutputHubScreen(draftId: 'does-not-exist'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Pattern draft not found'), findsOneWidget);

        // 2. Saved ID -> hydrates and renders the exact Katori draft
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: missingContainer,
            child: MaterialApp(
              theme: StudioThemeId.royalGold.toThemeData(),
              home: const OutputHubScreen(draftId: 'saved-katori-123'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Saved Katori 40'), findsOneWidget);
        expect(
          missingContainer.read(studioSessionProvider).family,
          BlouseFamily.katori,
        );
      },
    );

    testWidgets('P0-13: TmButton loading state keeps high-contrast background', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: StudioThemeId.royalGold.toThemeData(),
          home: Scaffold(
            body: TmButton(label: 'Saving', isLoading: true, onPressed: () {}),
          ),
        ),
      );
      await tester.pump();
      final mat = tester.widget<Material>(
        find.descendant(
          of: find.byType(TmButton),
          matching: find.byType(Material),
        ),
      );
      // Must NOT fall back to light surfaceMuted (#EFECE5) under white spinner!
      expect(
        mat.color,
        isNot(StudioThemeId.royalGold.toTmColors().surfaceMuted),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    test(
      'P0-14: restoreDraft nulls dangling FKs and restores ExportHistory',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        final repo = TailorRepository(db);

        final customer = await repo.createCustomer(name: 'Meera');
        final profile = await repo.saveMeasurementProfile(
          customerId: customer.id,
          label: 'Base',
          measurements: standardBlouseMeasurementsForSize(36),
        );
        final draft = await repo.upsertDraft(
          id: 'undo-draft',
          title: 'Meera Bridal',
          customerId: customer.id,
          measurementProfileId: profile.id,
          request: BlouseDraftRequest(
            id: 'undo-draft',
            measurements: standardBlouseMeasurementsForSize(36),
          ),
        );
        await repo.logExport(
          draftId: draft.id,
          format: 'pdf_tiled_a4',
          settings: {'sheets': 4},
        );

        final savedExports = await repo.getExportHistoryForDraft(draft.id);
        expect(savedExports, hasLength(1));

        // Delete draft AND delete its parent customer/profile before Undo fires!
        await repo.deleteDraft(draft.id);
        await (db.delete(
          db.measurementProfiles,
        )..where((t) => t.id.equals(profile.id))).go();
        await repo.deleteCustomer(customer.id);

        // Must NOT throw FK constraint error, and must restore export log!
        await repo.restoreDraft(draft, exports: savedExports);
        final restored = await repo.getDraft(draft.id);
        expect(restored, isNotNull);
        expect(restored!.customerId, isNull);
        expect(restored.measurementProfileId, isNull);
        final restoredExports = await repo.getExportHistoryForDraft(draft.id);
        expect(restoredExports, hasLength(1));
      },
    );

    test(
      'P0-15: iOS Info.plist declares camera and photo usage descriptions',
      () {
        final localFile = File('ios/Runner/Info.plist');
        final file = localFile.existsSync()
            ? localFile
            : File('apps/tailormaster/ios/Runner/Info.plist');
        final plist = file.readAsStringSync();
        expect(plist, contains('NSCameraUsageDescription'));
        expect(plist, contains('NSPhotoLibraryUsageDescription'));
        expect(plist, contains('<string>TailorMaster</string>'));
      },
    );
  });
}
