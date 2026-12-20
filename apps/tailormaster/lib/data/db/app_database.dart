import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Customers,
    MeasurementProfiles,
    PatternDrafts,
    ProjectorCalibrations,
    ExportHistory,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// In-memory constructor for fast deterministic tests.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_drafts_updated ON pattern_drafts(updated_at DESC)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_drafts_customer ON pattern_drafts(customer_id)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_profiles_customer ON measurement_profiles(customer_id)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_export_draft ON export_history(draft_id)',
      );
    },
    onUpgrade: (m, from, to) async {
      // Ready for schema v2+ migrations; currently on schema v1.
      if (from < 2) {
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_export_draft ON export_history(draft_id)',
        );
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'tailormaster.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
