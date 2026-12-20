import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/app_database.dart';
import 'backup_service.dart';
import 'tailor_repository.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final tailorRepositoryProvider = Provider<TailorRepository>(
  (ref) => TailorRepository(ref.watch(appDatabaseProvider)),
);

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(ref.watch(appDatabaseProvider)),
);

final customersStreamProvider = StreamProvider.autoDispose
    .family<List<Customer>, String>(
      (ref, query) =>
          ref.watch(tailorRepositoryProvider).watchCustomers(query: query),
    );

final draftsStreamProvider = StreamProvider.autoDispose
    .family<List<PatternDraft>, String>(
      (ref, query) =>
          ref.watch(tailorRepositoryProvider).watchDrafts(query: query),
    );

final recentDraftsProvider = StreamProvider.autoDispose<List<PatternDraft>>(
  (ref) => ref.watch(tailorRepositoryProvider).watchDrafts(limit: 5),
);

final customerProfilesProvider = StreamProvider.autoDispose
    .family<List<MeasurementProfile>, String>(
      (ref, customerId) => ref
          .watch(tailorRepositoryProvider)
          .watchProfilesForCustomer(customerId),
    );

final customerDraftsProvider = StreamProvider.autoDispose
    .family<List<PatternDraft>, String>(
      (ref, customerId) => ref
          .watch(tailorRepositoryProvider)
          .watchDraftsForCustomer(customerId),
    );
