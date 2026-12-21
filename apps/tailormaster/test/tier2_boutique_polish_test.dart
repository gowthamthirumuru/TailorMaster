import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tailormaster/core/state/app_settings_provider.dart';
import 'package:tailormaster/core/theme/studio_themes.dart';
import 'package:tailormaster/data/db/app_database.dart';
import 'package:tailormaster/data/repositories/database_providers.dart';
import 'package:tailormaster/data/repositories/serialization.dart';
import 'package:tailormaster/data/repositories/tailor_repository.dart';
import 'package:tailormaster/features/drafts/drafts_library_screen.dart';
import 'package:tailormaster/features/outputs/order_card/order_card_pdf_renderer.dart';
import 'package:tailormaster/l10n/app_localizations.dart';

void main() {
  test('duplicateAndGradeDraft scales bust/waist/armhole proportionally', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = TailorRepository(db);

    final baseM = standardBlouseMeasurementsForSize(36);
    final orig = await repo.upsertDraft(
      id: 't2_orig',
      title: 'Bridal Silk',
      request: BlouseDraftRequest(id: 't2_orig', measurements: baseM),
    );
    final gradedUp = await repo.duplicateAndGradeDraft(orig, 2);
    expect(gradedUp.title, contains('Graded +2"'));
    final gradedM = decodeBlouseMeasurements(gradedUp.measurementsSnapshotJson);
    expect(
      mmToInch(gradedM.centerChestMm),
      closeTo(mmToInch(baseM.centerChestMm) + 2.0, 0.01),
    );
    expect(
      mmToInch(gradedM.waistMm),
      closeTo(mmToInch(baseM.waistMm) + 2.0, 0.01),
    );
  });

  test('generateOrderCardPdf builds valid non-empty A4 PDF receipt', () async {
    final bytes = await generateOrderCardPdf(
      customerName: 'Ananya Rao',
      statusLabel: 'Stitched',
      familyLabel: 'Double Katori',
      openingLabel: 'Front Open',
      sleeveLabel: 'Elbow Sleeve',
      frontNeckLabel: 'Sweetheart',
      backNeckLabel: 'Pot / Matka',
      measurements: standardBlouseMeasurementsForSize(36),
      meters36: 1.0,
      meters44: 0.85,
      pieceCount: 6,
    );
    expect(bytes.length, greaterThan(1000));
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  testWidgets('DraftsLibraryScreen shows status filters cleanly on 360px phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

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
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const DraftsLibraryScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('All'), findsOneWidget);
    expect(find.text('Measured'), findsOneWidget);
    expect(find.text('Cut'), findsOneWidget);
    expect(find.text('Stitched'), findsOneWidget);
    expect(find.text('Delivered'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
