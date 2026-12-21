import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tailormaster/core/state/app_settings_provider.dart';
import 'package:tailormaster/core/theme/studio_themes.dart';
import 'package:tailormaster/core/widgets/widgets.dart';
import 'package:tailormaster/data/db/app_database.dart';
import 'package:tailormaster/data/repositories/database_providers.dart';
import 'package:tailormaster/data/repositories/serialization.dart';
import 'package:tailormaster/data/repositories/tailor_repository.dart';
import 'package:tailormaster/features/studio/state/studio_session_provider.dart';
import 'package:tailormaster/features/studio/step4_measurements/measurements_screen.dart';

void main() {
  group('TailorRepository (Drift in-memory)', () {
    late AppDatabase db;
    late TailorRepository repo;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      repo = TailorRepository(db);
    });

    tearDown(() async => db.close());

    test('auto-generates sequential customer codes TM-0001, TM-0002', () async {
      final c1 = await repo.createCustomer(name: 'Priya', phone: '9876543210');
      final c2 = await repo.createCustomer(name: 'Ananya');
      expect(c1.customerCode, 'TM-0001');
      expect(c2.customerCode, 'TM-0002');
    });

    test(
      'editing customer profile NEVER mutates archived draft snapshot',
      () async {
        final cust = await repo.createCustomer(name: 'Meera');
        final m36 = standardBlouseMeasurementsForSize(36);
        final profile = await repo.saveMeasurementProfile(
          customerId: cust.id,
          label: 'Regular',
          measurements: m36,
          presetSize: '36',
        );

        final draft = await repo.upsertDraft(
          id: 'draft_1',
          title: 'Meera 3-Dart 36',
          customerId: cust.id,
          measurementProfileId: profile.id,
          presetSize: '36',
          request: BlouseDraftRequest(id: 'draft_1', measurements: m36),
        );

        // Update customer profile later to Size 40.
        final m40 = standardBlouseMeasurementsForSize(40);
        await repo.saveMeasurementProfile(
          existingId: profile.id,
          customerId: cust.id,
          label: 'Trial 2 (40)',
          measurements: m40,
          presetSize: '40',
        );

        // Draft snapshot must STILL be 36"!
        final reloaded = (await repo.getDraft(draft.id))!;
        final snap = decodeBlouseMeasurements(
          reloaded.measurementsSnapshotJson,
        );
        expect(mmToInch(snap.centerChestMm), closeTo(36.0, 1e-6));
      },
    );

    test(
      'supports duplicate, rename, delete and undo restore for drafts',
      () async {
        final draft = await repo.upsertDraft(
          id: 'd_orig',
          title: 'Original',
          request: BlouseDraftRequest(
            id: 'd_orig',
            measurements: standardBlouseMeasurementsForSize(38),
          ),
        );
        final copy = await repo.duplicateDraft(draft);
        expect(copy.title, 'Original (Copy)');

        await repo.renameDraft(copy.id, 'Bridal Backup');
        expect((await repo.getDraft(copy.id))!.title, 'Bridal Backup');

        await repo.deleteDraft(copy.id);
        expect(await repo.getDraft(copy.id), isNull);

        await repo.restoreDraft(
          (await repo.getDraft(draft.id))!.copyWith(id: copy.id),
        );
        expect(await repo.getDraft(copy.id), isNotNull);
      },
    );
  });

  group('MeasurementsScreen widget', () {
    testWidgets('edits measurement via docked Tailor Keypad and toggles source', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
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

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: StudioThemeId.royalGold.toThemeData(),
            home: const MeasurementsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Switch MeasureSource to Old Blouse (zero extra ease).
      await tester.tap(find.text('Old Blouse'));
      await tester.pumpAndSettle();
      expect(
        container.read(studioSessionProvider).measurements.source,
        MeasureSource.stitchedGarment,
      );

      // Tap Length field to open docked Tailor Keypad, apply .50 quick fraction.
      await tester.tap(
        find.descendant(
          of: find.byType(TmMeasurementField),
          matching: find.text('Length'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('.50'));
      await tester.pumpAndSettle();

      expect(
        mmToInch(container.read(studioSessionProvider).measurements.lengthMm),
        closeTo(14.5, 0.01),
      );
      await tester.drag(find.byType(ListView).first, const Offset(0, -180));
      await tester.pumpAndSettle();
      expect(find.text('14.50'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
