import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:tailormaster/data/db/app_database.dart';
import 'package:tailormaster/data/repositories/tailor_repository.dart';

void main() {
  group('Sprint D P2/P3 regressions', () {
    test('BlouseCustomization implements value equality & hashCode', () {
      const a = BlouseCustomization(sideSeamMm: 38.1, paddedCups: true);
      const b = BlouseCustomization(sideSeamMm: 38.1, paddedCups: true);
      const c = BlouseCustomization(sideSeamMm: 50.8, paddedCups: true);
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(c)));
    });

    test('Marking guide reports 4 darts on 4-Dart blouse', () {
      const engine = DraftingEngine();
      final doc = engine.draftBlouse(
        BlouseDraftRequest(
          id: 'd4',
          family: BlouseFamily.fourDart,
          measurements: standardBlouseMeasurementsForSize(38),
        ),
      );
      final steps = generateMarkingSteps(doc);
      final frontDartStep = steps.firstWhere(
        (s) => s.pieceId == 'front' && s.stepNumber == 4,
      );
      expect(frontDartStep.title, contains('4 Front Darts'));
      expect(frontDartStep.instruction, contains('Side-Seam dart'));
    });

    test('mmToHpgl & solveMonotonicBisection reject non-finite inputs', () {
      expect(() => mmToHpgl(double.nan), throwsArgumentError);
      expect(() => mmToHpgl(double.infinity), throwsArgumentError);
      expect(
        () => solveMonotonicBisection(
          min: double.nan,
          max: 10,
          target: 5,
          evaluate: (x) => x,
        ),
        throwsArgumentError,
      );
    });

    test('cutInstruction never emits "CUT 2 ON FOLD"', () {
      final pc = PatternPiece(
        id: 'fold-2',
        name: 'Fold',
        cutQuantity: 2,
        isCutOnFold: true,
        cutContour: ContourPath.fromPoints(const [
          Vec2(0, 0),
          Vec2(10, 0),
          Vec2(10, 10),
          Vec2(0, 10),
        ], isClosed: true),
      );
      expect(pc.cutInstruction, 'CUT 2 (ON FOLD)');
    });

    test('duplicateDraft avoids chaining "(Copy) (Copy)"', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = TailorRepository(db);
      final orig = await repo.upsertDraft(
        id: 'orig-1',
        title: 'Bridal Blouse',
        request: BlouseDraftRequest(
          id: 'orig-1',
          measurements: standardBlouseMeasurementsForSize(36),
        ),
      );
      final copy1 = await repo.duplicateDraft(orig);
      final copy2 = await repo.duplicateDraft(copy1);
      expect(copy1.title, 'Bridal Blouse (Copy)');
      expect(copy2.title, 'Bridal Blouse (Copy)');
    });

    test('AndroidManifest sets TailorMaster label and allowBackup=false', () {
      final local = File('android/app/src/main/AndroidManifest.xml');
      final file = local.existsSync()
          ? local
          : File('apps/tailormaster/android/app/src/main/AndroidManifest.xml');
      final xml = file.readAsStringSync();
      expect(xml, contains('android:label="TailorMaster"'));
      expect(xml, contains('android:allowBackup="false"'));
    });
  });
}
