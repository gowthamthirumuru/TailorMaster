import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:uuid/uuid.dart';

import '../db/app_database.dart';
import 'serialization.dart';

/// Offline-first repository wrapping Drift streams and atomic transactions
/// for Customers, Measurement Profiles, and Pattern Drafts.
class TailorRepository {
  TailorRepository(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  // ---------------------------------------------------------------------------
  // Customers
  // ---------------------------------------------------------------------------

  Stream<List<Customer>> watchCustomers({String query = ''}) {
    final q = query.trim().toLowerCase();
    final stmt = _db.select(_db.customers)
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return stmt.watch().map((rows) {
      if (q.isEmpty) return rows;
      return rows
          .where(
            (c) =>
                c.name.toLowerCase().contains(q) ||
                c.customerCode.toLowerCase().contains(q) ||
                (c.phone?.toLowerCase().contains(q) ?? false),
          )
          .toList();
    });
  }

  Future<Customer?> getCustomer(String id) {
    return (_db.select(
      _db.customers,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<Customer> createCustomer({
    required String name,
    String? phone,
    String? notes,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Customer name cannot be empty.');
    }
    final now = DateTime.now();
    final id = _uuid.v4();
    final cleanPhone = phone?.trim().isEmpty == true ? null : phone?.trim();
    final cleanNotes = notes?.trim().isEmpty == true ? null : notes?.trim();

    return _db.transaction(() async {
      final existingCount = await _db.customers.count().getSingle();
      var suffix = existingCount + 1;
      var finalCode = 'TM-${suffix.toString().padLeft(4, '0')}';
      while (await (_db.select(_db.customers)
                ..where((t) => t.customerCode.equals(finalCode)))
              .getSingleOrNull() !=
          null) {
        suffix++;
        finalCode = 'TM-${suffix.toString().padLeft(4, '0')}';
      }

      await _db
          .into(_db.customers)
          .insert(
            CustomersCompanion.insert(
              id: id,
              customerCode: finalCode,
              name: trimmedName,
              phone: Value(cleanPhone),
              notes: Value(cleanNotes),
              createdAt: now,
              updatedAt: now,
            ),
          );
      return (_db.select(
        _db.customers,
      )..where((t) => t.id.equals(id))).getSingle();
    });
  }

  Future<void> deleteCustomer(String id) async {
    await (_db.delete(_db.customers)..where((t) => t.id.equals(id))).go();
  }

  // ---------------------------------------------------------------------------
  // Measurement Profiles (supports Regular / Trial 1 / Final Fit versions)
  // ---------------------------------------------------------------------------

  Stream<List<MeasurementProfile>> watchProfilesForCustomer(String customerId) {
    return (_db.select(_db.measurementProfiles)
          ..where((t) => t.customerId.equals(customerId))
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .watch();
  }

  Future<MeasurementProfile> saveMeasurementProfile({
    String? existingId,
    String? customerId,
    required String label,
    required BlouseMeasurements measurements,
    String? presetSize,
    String? notes,
  }) async {
    final now = DateTime.now();
    final id = existingId ?? _uuid.v4();
    final json = encodeBlouseMeasurements(measurements);
    final cleanLabel = label.trim().isEmpty ? 'Saved Fit' : label.trim();
    final cleanNotes = notes?.trim().isEmpty == true ? null : notes?.trim();

    return _db.transaction(() async {
      final exists = existingId == null
          ? null
          : await (_db.select(
              _db.measurementProfiles,
            )..where((t) => t.id.equals(existingId))).getSingleOrNull();
      if (exists == null) {
        await _db
            .into(_db.measurementProfiles)
            .insert(
              MeasurementProfilesCompanion.insert(
                id: id,
                customerId: Value(customerId),
                label: cleanLabel,
                presetSize: Value(presetSize),
                source: Value(measurements.source.name),
                measurementsJson: json,
                notes: Value(cleanNotes),
                createdAt: now,
                updatedAt: now,
              ),
            );
      } else {
        await (_db.update(
          _db.measurementProfiles,
        )..where((t) => t.id.equals(id))).write(
          MeasurementProfilesCompanion(
            customerId: customerId == null
                ? const Value.absent()
                : Value(customerId),
            label: Value(cleanLabel),
            presetSize: Value(presetSize),
            source: Value(measurements.source.name),
            measurementsJson: Value(json),
            notes: Value(cleanNotes),
            updatedAt: Value(now),
          ),
        );
      }
      return (_db.select(
        _db.measurementProfiles,
      )..where((t) => t.id.equals(id))).getSingle();
    });
  }

  // ---------------------------------------------------------------------------
  // Pattern Drafts (immutable measurement snapshots!)
  // ---------------------------------------------------------------------------

  Stream<List<PatternDraft>> watchDrafts({String query = '', int? limit}) {
    final q = query.trim().toLowerCase();
    final stmt = _db.select(_db.patternDrafts)
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    return stmt.watch().map((rows) {
      var filtered = rows;
      if (q.isNotEmpty) {
        filtered = rows
            .where(
              (d) =>
                  d.title.toLowerCase().contains(q) ||
                  d.templateId.toLowerCase().contains(q),
            )
            .toList();
      }
      if (limit != null && filtered.length > limit) {
        return filtered.sublist(0, limit);
      }
      return filtered;
    });
  }

  Stream<List<PatternDraft>> watchDraftsForCustomer(String customerId) {
    return (_db.select(_db.patternDrafts)
          ..where((t) => t.customerId.equals(customerId))
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .watch();
  }

  Future<PatternDraft?> getDraft(String id) {
    return (_db.select(
      _db.patternDrafts,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<PatternDraft> upsertDraft({
    required String id,
    required String title,
    required BlouseDraftRequest request,
    String? customerId,
    String? measurementProfileId,
    String? presetSize,
    String? previewConfigJson,
    String? markingProgressJson,
    String formulaVersion = '1.1.0',
  }) async {
    final now = DateTime.now();
    final selectedJson = encodeSelectedComponents(
      family: request.family,
      opening: request.opening,
      hasPatti: request.hasPatti,
      sleeveStyle: request.sleeveStyle,
      frontNeckStyle: request.frontNeckStyle,
      backNeckStyle: request.backNeckStyle,
      collarStyle: request.collarStyle,
      backDropStyle: request.backDropStyle,
      patchStyle: request.patchStyle,
      fitPresetId: request.fitPreset.id,
      presetSize: presetSize,
    );

    // Immutable snapshot copy captured inside the draft row itself!
    final snapshotJson = encodeBlouseMeasurements(request.measurements);
    final overridesJson = encodeBlouseCustomization(request.customization);

    return _db.transaction(() async {
      final existing = await getDraft(id);
      if (existing == null) {
        await _db
            .into(_db.patternDrafts)
            .insert(
              PatternDraftsCompanion.insert(
                id: id,
                title: title.trim().isEmpty
                    ? request.displayTitle
                    : title.trim(),
                customerId: Value(customerId),
                measurementProfileId: Value(measurementProfileId),
                templateId: request.templateId,
                formulaVersion: formulaVersion,
                selectedComponentsJson: selectedJson,
                measurementsSnapshotJson: snapshotJson,
                overridesJson: overridesJson,
                previewConfigJson: previewConfigJson ?? '{}',
                markingProgressJson: markingProgressJson ?? '[]',
                createdAt: now,
                updatedAt: now,
              ),
            );
      } else {
        await (_db.update(
          _db.patternDrafts,
        )..where((t) => t.id.equals(id))).write(
          PatternDraftsCompanion(
            title: Value(title.trim().isEmpty ? existing.title : title.trim()),
            customerId: Value(customerId),
            measurementProfileId: Value(measurementProfileId),
            templateId: Value(request.templateId),
            formulaVersion: Value(formulaVersion),
            selectedComponentsJson: Value(selectedJson),
            measurementsSnapshotJson: Value(snapshotJson),
            overridesJson: Value(overridesJson),
            previewConfigJson: previewConfigJson == null
                ? const Value.absent()
                : Value(previewConfigJson),
            markingProgressJson: markingProgressJson == null
                ? const Value.absent()
                : Value(markingProgressJson),
            updatedAt: Value(now),
          ),
        );
      }
      return (_db.select(
        _db.patternDrafts,
      )..where((t) => t.id.equals(id))).getSingle();
    });
  }

  Future<PatternDraft> duplicateDraft(PatternDraft source) async {
    final now = DateTime.now();
    final newId = _uuid.v4();
    final baseTitle = source.title.replaceFirst(RegExp(r'\s*\(Copy\)$'), '');
    return _db.transaction(() async {
      final safeCustomerId =
          source.customerId != null &&
              (await getCustomer(source.customerId!)) != null
          ? source.customerId
          : null;
      final safeProfileId =
          source.measurementProfileId != null &&
              (await (_db.select(_db.measurementProfiles)..where(
                        (t) => t.id.equals(source.measurementProfileId!),
                      ))
                      .getSingleOrNull()) !=
                  null
          ? source.measurementProfileId
          : null;
      await _db
          .into(_db.patternDrafts)
          .insert(
            PatternDraftsCompanion.insert(
              id: newId,
              title: '$baseTitle (Copy)',
              customerId: Value(safeCustomerId),
              measurementProfileId: Value(safeProfileId),
              garmentCategory: Value(source.garmentCategory),
              templateId: source.templateId,
              formulaVersion: source.formulaVersion,
              selectedComponentsJson: source.selectedComponentsJson,
              measurementsSnapshotJson: source.measurementsSnapshotJson,
              overridesJson: source.overridesJson,
              previewConfigJson: source.previewConfigJson,
              markingProgressJson: '[]',
              thumbnailSvg: Value(source.thumbnailSvg),
              createdAt: now,
              updatedAt: now,
            ),
          );
      return (_db.select(
        _db.patternDrafts,
      )..where((t) => t.id.equals(newId))).getSingle();
    });
  }

  /// Duplicates [source] and proportionally grades all primary blouse girths
  /// by [sizeDeltaInches] (typically `+2` for one size up or `-2` for down).
  Future<PatternDraft> duplicateAndGradeDraft(
    PatternDraft source,
    int sizeDeltaInches,
  ) async {
    final now = DateTime.now();
    final newId = _uuid.v4();
    final decoded = decodeBlouseMeasurements(source.measurementsSnapshotJson);
    final step = sizeDeltaInches.toDouble();
    final graded = decoded.copyWith(
      centerChestMm: (decoded.centerChestMm + inchToMm(step)).clamp(
        inchToMm(26),
        inchToMm(54),
      ),
      upperChestMm: (decoded.upperChestMm + inchToMm(step)).clamp(
        inchToMm(25),
        inchToMm(52),
      ),
      waistMm: (decoded.waistMm + inchToMm(step)).clamp(
        inchToMm(22),
        inchToMm(48),
      ),
      armholeRoundMm: (decoded.armholeRoundMm + inchToMm(step * 0.35)).clamp(
        inchToMm(12),
        inchToMm(24),
      ),
      fullShoulderMm: (decoded.fullShoulderMm + inchToMm(step * 0.15)).clamp(
        inchToMm(11),
        inchToMm(20),
      ),
      sleeveRoundMm: (decoded.sleeveRoundMm + inchToMm(step * 0.25)).clamp(
        inchToMm(8),
        inchToMm(20),
      ),
      middleHandRoundMm:
          (decoded.middleHandRoundMm + inchToMm(step * 0.25)).clamp(
            inchToMm(9),
            inchToMm(22),
          ),
      frontDartPointMm: (decoded.frontDartPointMm + inchToMm(step * 0.12))
          .clamp(inchToMm(7.5), inchToMm(13.5)),
    );
    final sign = sizeDeltaInches >= 0 ? '+$sizeDeltaInches"' : '$sizeDeltaInches"';
    final baseTitle = source.title.replaceFirst(RegExp(r'\s*\(Copy\)$'), '');
    return _db.transaction(() async {
      await _db
          .into(_db.patternDrafts)
          .insert(
            PatternDraftsCompanion.insert(
              id: newId,
              title: '$baseTitle (Graded $sign)',
              customerId: Value(source.customerId),
              measurementProfileId: Value(source.measurementProfileId),
              garmentCategory: Value(source.garmentCategory),
              templateId: source.templateId,
              formulaVersion: source.formulaVersion,
              selectedComponentsJson: source.selectedComponentsJson,
              measurementsSnapshotJson: encodeBlouseMeasurements(graded),
              overridesJson: source.overridesJson,
              previewConfigJson: source.previewConfigJson,
              markingProgressJson: '[]',
              thumbnailSvg: Value(source.thumbnailSvg),
              createdAt: now,
              updatedAt: now,
            ),
          );
      return (_db.select(
        _db.patternDrafts,
      )..where((t) => t.id.equals(newId))).getSingle();
    });
  }

  Future<void> updateMarkingProgress(
    String id,
    Iterable<String> completedStepKeys,
  ) async {
    final existing = await getDraft(id);
    if (existing == null) return;
    await (_db.update(_db.patternDrafts)..where((t) => t.id.equals(id))).write(
      PatternDraftsCompanion(
        markingProgressJson: Value(jsonEncode(completedStepKeys.toList())),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> renameDraft(String id, String newTitle) async {
    await (_db.update(_db.patternDrafts)..where((t) => t.id.equals(id))).write(
      PatternDraftsCompanion(
        title: Value(newTitle.trim()),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteDraft(String id) async {
    await (_db.delete(_db.patternDrafts)..where((t) => t.id.equals(id))).go();
  }

  /// Captures associated export logs before deleting so Undo restores both
  /// the draft and its export history losslessly.
  Future<List<ExportHistoryData>> getExportHistoryForDraft(String draftId) {
    return (_db.select(
      _db.exportHistory,
    )..where((t) => t.draftId.equals(draftId))).get();
  }

  /// Restores a deleted draft atomically, nulling any dangling `customerId` or
  /// `measurementProfileId` foreign keys if those parents were removed meanwhile.
  Future<void> restoreDraft(
    PatternDraft draft, {
    List<ExportHistoryData> exports = const [],
  }) async {
    await _db.transaction(() async {
      String? safeCustomerId = draft.customerId;
      if (safeCustomerId != null) {
        final exists = await getCustomer(safeCustomerId);
        if (exists == null) safeCustomerId = null;
      }

      String? safeProfileId = draft.measurementProfileId;
      if (safeProfileId != null) {
        final exists = await (_db.select(
          _db.measurementProfiles,
        )..where((t) => t.id.equals(safeProfileId!))).getSingleOrNull();
        if (exists == null) safeProfileId = null;
      }

      final safeDraft = draft.copyWith(
        customerId: Value(safeCustomerId),
        measurementProfileId: Value(safeProfileId),
      );
      await _db.into(_db.patternDrafts).insertOnConflictUpdate(safeDraft);

      if (exports.isNotEmpty) {
        await _db.batch((b) {
          b.insertAllOnConflictUpdate(_db.exportHistory, exports);
        });
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Projector Calibrations (P1-E)
  // ---------------------------------------------------------------------------

  Future<ProjectorCalibration?> getLatestProjectorCalibration() {
    return (_db.select(_db.projectorCalibrations)
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<void> saveProjectorCalibration({
    String id = 'default',
    String name = 'Primary Cutting Mat',
    required double refWidthMm,
    required double refHeightMm,
    required String cornersJson,
    required String palette,
  }) async {
    await _db
        .into(_db.projectorCalibrations)
        .insertOnConflictUpdate(
          ProjectorCalibrationsCompanion.insert(
            id: id,
            name: name,
            refWidthMm: refWidthMm,
            refHeightMm: refHeightMm,
            cornersJson: cornersJson,
            palette: Value(palette),
            updatedAt: DateTime.now().toUtc(),
          ),
        );
  }

  // ---------------------------------------------------------------------------
  // Export History
  // ---------------------------------------------------------------------------

  Future<void> logExport({
    required String draftId,
    required String format,
    required Map<String, Object?> settings,
    String? filePath,
  }) async {
    final existing = await getDraft(draftId);
    if (existing == null) return;
    await _db
        .into(_db.exportHistory)
        .insert(
          ExportHistoryCompanion.insert(
            id: _uuid.v4(),
            draftId: draftId,
            format: format,
            settingsJson: jsonEncode(settings),
            filePath: Value(filePath),
            createdAt: DateTime.now(),
          ),
        );
  }
}
