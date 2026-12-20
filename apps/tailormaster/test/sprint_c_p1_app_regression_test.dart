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
import 'package:tailormaster/core/state/app_settings_provider.dart';
import 'package:tailormaster/core/theme/studio_themes.dart';
import 'package:tailormaster/core/utils/export_helpers.dart';
import 'package:tailormaster/core/widgets/tm_measurement_field.dart';
import 'package:tailormaster/data/db/app_database.dart';
import 'package:tailormaster/data/repositories/backup_service.dart';
import 'package:tailormaster/data/repositories/database_providers.dart';
import 'package:tailormaster/data/repositories/serialization.dart';
import 'package:tailormaster/data/repositories/tailor_repository.dart';
import 'package:tailormaster/features/outputs/roll_pdf/roll_pdf_renderer.dart';
import 'package:tailormaster/features/outputs/tiled_pdf/tiled_pdf_renderer.dart';
import 'package:tailormaster/features/studio/state/studio_session_provider.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Sprint C P1 regressions (tailormaster)', () {
    test(
      'P1-14: BackupService rejects duplicate zip entries, count mismatches, and broken FKs',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        final backup = BackupService(db);

        // 1. Archive with extra/duplicate entries
        final dup = Archive()
          ..addFile(ArchiveFile('manifest.json', 2, utf8.encode('{}')))
          ..addFile(ArchiveFile('manifest.json', 2, utf8.encode('{}')))
          ..addFile(ArchiveFile('data.json', 2, utf8.encode('{}')));
        await expectLater(
          () => backup.restoreFromZip(
            Uint8List.fromList(ZipEncoder().encode(dup)),
          ),
          throwsA(isA<BackupException>()),
        );

        // 2. Valid CRC32 but broken manifest count mismatch
        final payload = utf8.encode(
          jsonEncode({
            'customers': <Object>[],
            'measurementProfiles': <Object>[],
            'patternDrafts': <Object>[],
            'projectorCalibrations': <Object>[],
            'exportHistory': <Object>[],
          }),
        );
        final manifest = utf8.encode(
          jsonEncode({
            'app': 'TailorMaster',
            'formatVersion': 1,
            'schemaVersion': 1,
            'payloadCrc32': getCrc32(payload),
            'counts': {'customers': 99},
          }),
        );
        final badCountZip = Archive()
          ..addFile(ArchiveFile('manifest.json', manifest.length, manifest))
          ..addFile(ArchiveFile('data.json', payload.length, payload));
        await expectLater(
          () => backup.restoreFromZip(
            Uint8List.fromList(ZipEncoder().encode(badCountZip)),
          ),
          throwsA(isA<BackupException>()),
        );

        // 3. Valid CRC32 & counts, but dangling exportHistory draft FK
        final badFkPayload = utf8.encode(
          jsonEncode({
            'customers': <Object>[],
            'measurementProfiles': <Object>[],
            'patternDrafts': <Object>[],
            'projectorCalibrations': <Object>[],
            'exportHistory': [
              {
                'id': 'exp-1',
                'draftId': 'missing-draft',
                'format': 'pdf',
                'settingsJson': '{}',
                'createdAt': '2026-12-20T00:00:00Z',
              },
            ],
          }),
        );
        final badFkManifest = utf8.encode(
          jsonEncode({
            'app': 'TailorMaster',
            'formatVersion': 1,
            'schemaVersion': 1,
            'payloadCrc32': getCrc32(badFkPayload),
            'counts': {'exportHistory': 1},
          }),
        );
        final badFkZip = Archive()
          ..addFile(
            ArchiveFile('manifest.json', badFkManifest.length, badFkManifest),
          )
          ..addFile(
            ArchiveFile('data.json', badFkPayload.length, badFkPayload),
          );
        await expectLater(
          () => backup.restoreFromZip(
            Uint8List.fromList(ZipEncoder().encode(badFkZip)),
          ),
          throwsA(isA<BackupException>()),
        );
      },
    );

    test(
      'P1-15/16/E: TailorRepository rejects empty names, preserves previewConfigJson & persists calibration',
      () async {
        driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);
        final repo = TailorRepository(db);

        // Empty customer name rejected
        await expectLater(
          () => repo.createCustomer(name: '   '),
          throwsArgumentError,
        );

        // upsertDraft with null previewConfigJson preserves existing preview config
        final req = BlouseDraftRequest(
          id: 'd-keep',
          measurements: standardBlouseMeasurementsForSize(38),
        );
        await repo.upsertDraft(
          id: 'd-keep',
          title: 'Initial',
          request: req,
          previewConfigJson: '{"colorValue":4281234567}',
        );
        final updated = await repo.upsertDraft(
          id: 'd-keep',
          title: 'Renamed',
          request: req,
        );
        expect(updated.previewConfigJson, '{"colorValue":4281234567}');
        expect(updated.formulaVersion, '1.1.0');

        // ProjectorCalibrations CRUD works end-to-end
        await repo.saveProjectorCalibration(
          refWidthMm: 50.8,
          refHeightMm: 50.8,
          cornersJson: '[{"x":0.01,"y":0.02}]',
          palette: 'neon',
        );
        final cal = await repo.getLatestProjectorCalibration();
        expect(cal, isNotNull);
        expect(cal!.palette, 'neon');
      },
    );

    test(
      'P1-17/18/19/20: StudioSession clears profileId on customer switch, wires defaultSideSeamIn, formats title & resets steps',
      () async {
        SharedPreferences.setMockInitialValues({
          'tm_default_side_seam_in': 1.5,
        });
        final prefs = await SharedPreferences.getInstance();
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(db.close);

        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            appDatabaseProvider.overrideWithValue(db),
          ],
        );
        addTearDown(container.dispose);

        final notifier = container.read(studioSessionProvider.notifier);
        // Wires defaultSideSeamIn (1.5") from AppSettings!
        expect(
          container.read(studioSessionProvider).customization.sideSeamMm,
          closeTo(inchToMm(1.5), 0.01),
        );

        // Customer switch clears stale measurementProfileId
        notifier.startNew(
          customerId: 'c1',
          customerName: 'Asha',
          profileId: 'p1',
        );
        expect(
          container.read(studioSessionProvider).measurementProfileId,
          'p1',
        );
        notifier.setCustomer(customerId: 'c2', customerName: 'Bala');
        expect(
          container.read(studioSessionProvider).measurementProfileId,
          isNull,
        );

        // Marking step cleared on style change, friendly title (never raw 'fourDart')
        await notifier.toggleMarkingStep('back:1');
        expect(
          container.read(studioSessionProvider).completedMarkingSteps,
          isNotEmpty,
        );
        notifier.updateStyle(family: BlouseFamily.fourDart);
        expect(
          container.read(studioSessionProvider).completedMarkingSteps,
          isEmpty,
        );
        notifier.applyPresetSize(40);
        expect(container.read(studioSessionProvider).title, contains('4-Dart'));
        expect(
          container.read(studioSessionProvider).title,
          isNot(contains('fourDart')),
        );
      },
    );

    test(
      'P1-28: serialization safely decodes valid enums & handles non-object JSON',
      () {
        final raw = encodeBlouseCustomization(
          const BlouseCustomization(cutGrain: GrainType.crossBias45),
        );
        expect(decodeBlouseCustomization(raw).cutGrain, GrainType.crossBias45);
        expect(decodeJsonMap('not-json'), isEmpty);
        expect(decodeJsonMap('[1,2,3]'), isEmpty);
      },
    );

    test('P1-31: sanitizeExportFilename guards empty & non-ASCII titles', () {
      expect(sanitizeExportFilename('   '), 'TailorMaster_Pattern');
      expect(sanitizeExportFilename('బ్రౌజ్'), 'TailorMaster_Pattern');
      expect(
        sanitizeExportFilename("Bridal's Blouse 40!"),
        'Bridal_s_Blouse_40',
      );
    });

    testWidgets(
      'P1-26: TmMeasurementField scales long decimals without clipping at 360dp @ 1.3x',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            theme: StudioThemeId.royalGold.toThemeData(),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!,
            ),
            home: const Scaffold(
              body: SizedBox(
                width: 140,
                child: TmMeasurementField(
                  label: 'Blouse Length',
                  valueText: '15.75',
                  unitLabel: 'in',
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('15.75'), findsOneWidget);
        expect(find.byType(FittedBox), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    test(
      'P1-A/B: Tiled PDF empty doc produces 1 safe page & Roll PDF guards >14,400pt height',
      () async {
        final emptyDoc = PatternDocument(
          id: 'empty-doc',
          title: 'Empty',
          garmentCategory: 'blouse',
          templateId: 'test',
          formulaVersion: '1.1.0',
          pieces: const [],
        );
        final plan = planPdfTiles(emptyDoc);
        final bytes = await generateTiledPatternPdf(
          document: emptyDoc,
          plan: plan,
          includeAssemblyCover: false,
        );
        expect(latin1.decode(bytes).startsWith('%PDF-'), isTrue);

        // Over-limit roll height (> 5080 mm = 14,400 pt) throws StateError cleanly.
        const hugeLayout = NestedLayout(
          rollWidthMm: 610,
          marginMm: 15,
          gapMm: 12,
          usedLengthMm: 6000,
          efficiencyPercent: 50,
          placed: [],
        );
        await expectLater(
          () => generateRollPatternPdf(document: emptyDoc, layout: hugeLayout),
          throwsStateError,
        );
      },
    );
  });
}
