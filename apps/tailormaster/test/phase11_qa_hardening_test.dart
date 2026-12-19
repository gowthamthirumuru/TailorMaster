import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tailormaster/core/theme/studio_themes.dart';
import 'package:tailormaster/data/db/app_database.dart';
import 'package:tailormaster/data/repositories/backup_service.dart';
import 'package:tailormaster/data/repositories/tailor_repository.dart';
import 'package:tailormaster/features/outputs/output_hub_screen.dart';
import 'package:tailormaster/features/outputs/projector/projector_screen.dart';
import 'package:tailormaster/features/outputs/roll_pdf/roll_pdf_screen.dart';
import 'package:tailormaster/features/outputs/vector/vector_export_screen.dart';
import 'package:tailormaster/features/settings/guides_screen.dart';
import 'package:tailormaster/features/settings/settings_screen.dart';
import 'package:tailormaster/features/studio/state/studio_session_provider.dart';
import 'package:tailormaster/l10n/app_localizations.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('BackupService (.zip backup & atomic restore)', () {
    late AppDatabase db;
    late TailorRepository repo;
    late BackupService backup;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      repo = TailorRepository(db);
      backup = BackupService(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('round-trips all 5 SQLite tables losslessly through .zip', () async {
      final customer = await repo.createCustomer(
        name: 'Ananya Rao',
        phone: '9876543210',
        notes: 'Prefers deep U back',
      );
      final profile = await repo.saveMeasurementProfile(
        customerId: customer.id,
        label: 'Trial 1',
        measurements: standardBlouseMeasurementsForSize(38),
        presetSize: '38',
      );
      final draft = await repo.upsertDraft(
        id: 'draft-1',
        title: 'Ananya Katori Bridal',
        customerId: customer.id,
        measurementProfileId: profile.id,
        presetSize: '38',
        request: BlouseDraftRequest(
          id: 'draft-1',
          family: BlouseFamily.katori,
          measurements: standardBlouseMeasurementsForSize(38),
        ),
        markingProgressJson: '["back:1","back:2"]',
      );
      await repo.logExport(
        draftId: draft.id,
        format: 'pdf_tiled_a4',
        settings: {'sheets': 6},
      );
      await db
          .into(db.projectorCalibrations)
          .insert(
            ProjectorCalibrationsCompanion.insert(
              id: 'cal-1',
              name: 'Shop Mat',
              refWidthMm: 500,
              refHeightMm: 350,
              cornersJson: '[]',
              updatedAt: DateTime.utc(2026, 12, 19),
            ),
          );

      final exported = await backup.exportZip();
      expect(exported.summary.customers, 1);
      expect(exported.summary.profiles, 1);
      expect(exported.summary.drafts, 1);
      expect(exported.summary.calibrations, 1);
      expect(exported.summary.exports, 1);

      // Wipe database into a clean second in-memory DB and restore.
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      final freshDb = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(freshDb.close);
      final freshBackup = BackupService(freshDb);
      final restored = await freshBackup.restoreFromZip(exported.bytes);
      expect(restored.totalRecords, 5);

      final restoredCustomers = await freshDb.select(freshDb.customers).get();
      final restoredDrafts = await freshDb.select(freshDb.patternDrafts).get();
      expect(restoredCustomers.single.name, 'Ananya Rao');
      expect(restoredDrafts.single.title, 'Ananya Katori Bridal');
      expect(restoredDrafts.single.markingProgressJson, '["back:1","back:2"]');
    });

    test(
      'rejects corrupted, missing-manifest, and tampered backups without altering DB',
      () async {
        await repo.createCustomer(name: 'Kept Safe');

        // 1. Random garbage bytes
        await expectLater(
          () => backup.restoreFromZip(Uint8List.fromList([1, 2, 3, 4, 5])),
          throwsA(isA<BackupException>()),
        );

        // 2. Empty bytes
        await expectLater(
          () => backup.restoreFromZip(Uint8List(0)),
          throwsA(isA<BackupException>()),
        );

        // 3. Valid ZIP missing manifest.json
        final incomplete = Archive()
          ..addFile(ArchiveFile('other.txt', 2, utf8.encode('hi')));
        await expectLater(
          () => backup.restoreFromZip(
            Uint8List.fromList(ZipEncoder().encode(incomplete)),
          ),
          throwsA(isA<BackupException>()),
        );

        // 4. Tampered data.json failing CRC32 check
        final exported = await backup.exportZip();
        final decoded = ZipDecoder().decodeBytes(exported.bytes);
        final manifestBytes = decoded.findFile('manifest.json')!.readBytes()!;
        final tamperedData = utf8.encode('{"customers":[]}');
        final tamperedZip = Archive()
          ..addFile(
            ArchiveFile('manifest.json', manifestBytes.length, manifestBytes),
          )
          ..addFile(
            ArchiveFile('data.json', tamperedData.length, tamperedData),
          );
        await expectLater(
          () => backup.restoreFromZip(
            Uint8List.fromList(ZipEncoder().encode(tamperedZip)),
          ),
          throwsA(isA<BackupException>()),
        );

        // Original record MUST remain intact after every failed restore!
        final remaining = await db.select(db.customers).get();
        expect(remaining, hasLength(1));
        expect(remaining.single.name, 'Kept Safe');
      },
    );
  });

  testWidgets(
    'GuidesScreen switches tabs and persists muslin validation checklist',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          theme: StudioThemeId.royalGold.toThemeData(),
          home: const GuidesScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Body vs Stitched Blouse Mode'), findsOneWidget);

      await tester.tap(find.text('Tape PDF'));
      await tester.pumpAndSettle();
      expect(find.text('Always Print at 100% / Actual Size'), findsOneWidget);

      await tester.tap(find.text('Muslin QA'));
      await tester.pumpAndSettle();
      expect(find.text('0 / 12'), findsOneWidget);

      await tester.tap(find.text('Size 30'));
      await tester.pumpAndSettle();
      expect(find.text('1 / 12'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Compact 360x640 at 1.3x text scale renders Phase 10/11 screens cleanly',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final container = ProviderContainer();
      addTearDown(container.dispose);
      final draftId = container.read(studioSessionProvider).draftId;

      final screens = <Widget>[
        const SettingsScreen(),
        const GuidesScreen(),
        OutputHubScreen(draftId: draftId),
        RollPdfScreen(draftId: draftId),
        VectorExportScreen(draftId: draftId),
        ProjectorScreen(draftId: draftId),
      ];

      for (final screen in screens) {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: StudioThemeId.royalGold.toThemeData(),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(1.3)),
                child: child!,
              ),
              home: screen,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'Layout/runtime exception on ${screen.runtimeType} @ 1.3x',
        );
      }
    },
  );

  testWidgets('All 7 StudioThemeId palettes render SettingsScreen cleanly', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    for (final theme in StudioThemeId.values) {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: theme.toThemeData(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.takeException(),
        isNull,
        reason: 'Exception under theme ${theme.label}',
      );
    }
  });
}
