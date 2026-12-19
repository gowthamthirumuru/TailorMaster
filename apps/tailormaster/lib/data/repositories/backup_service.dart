import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';

import '../db/app_database.dart';

/// Typed error thrown when restoring a corrupted, incompatible, or tampered backup.
class BackupException implements Exception {
  const BackupException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Summary returned after a successful backup export or atomic restore.
class BackupSummary {
  const BackupSummary({
    required this.customers,
    required this.profiles,
    required this.drafts,
    required this.calibrations,
    required this.exports,
  });

  final int customers;
  final int profiles;
  final int drafts;
  final int calibrations;
  final int exports;

  int get totalRecords =>
      customers + profiles + drafts + calibrations + exports;
}

/// Versioned local `.zip` backup and atomic SQLite restore service.
///
/// Guarantees:
/// - Contains `manifest.json` (app identifier, schema version, CRC32 checksum, counts)
///   and `data.json` (all 5 Drift tables with full immutable draft snapshots).
/// - Validates archive integrity, manifest metadata, CRC32 checksum, and every
///   single record BEFORE mutating the database.
/// - Executes delete + insert inside a single SQLite `transaction(...)` so any
///   failure rolls back atomically with zero data loss.
class BackupService {
  const BackupService(this._db);

  static const String _appTag = 'TailorMaster';
  static const int _supportedSchemaVersion = 1;
  static const String _manifestName = 'manifest.json';
  static const String _dataName = 'data.json';

  final AppDatabase _db;

  Future<({Uint8List bytes, BackupSummary summary})> exportZip() async {
    final customers = await _db.select(_db.customers).get();
    final profiles = await _db.select(_db.measurementProfiles).get();
    final drafts = await _db.select(_db.patternDrafts).get();
    final calibrations = await _db.select(_db.projectorCalibrations).get();
    final exports = await _db.select(_db.exportHistory).get();

    final payloadMap = {
      'customers': [
        for (final c in customers)
          {
            'id': c.id,
            'customerCode': c.customerCode,
            'name': c.name,
            'phone': c.phone,
            'notes': c.notes,
            'createdAt': c.createdAt.toIso8601String(),
            'updatedAt': c.updatedAt.toIso8601String(),
          },
      ],
      'measurementProfiles': [
        for (final p in profiles)
          {
            'id': p.id,
            'customerId': p.customerId,
            'garmentCategory': p.garmentCategory,
            'label': p.label,
            'presetSize': p.presetSize,
            'source': p.source,
            'measurementsJson': p.measurementsJson,
            'notes': p.notes,
            'createdAt': p.createdAt.toIso8601String(),
            'updatedAt': p.updatedAt.toIso8601String(),
          },
      ],
      'patternDrafts': [
        for (final d in drafts)
          {
            'id': d.id,
            'title': d.title,
            'customerId': d.customerId,
            'measurementProfileId': d.measurementProfileId,
            'garmentCategory': d.garmentCategory,
            'templateId': d.templateId,
            'formulaVersion': d.formulaVersion,
            'selectedComponentsJson': d.selectedComponentsJson,
            'measurementsSnapshotJson': d.measurementsSnapshotJson,
            'overridesJson': d.overridesJson,
            'previewConfigJson': d.previewConfigJson,
            'markingProgressJson': d.markingProgressJson,
            'thumbnailSvg': d.thumbnailSvg,
            'createdAt': d.createdAt.toIso8601String(),
            'updatedAt': d.updatedAt.toIso8601String(),
          },
      ],
      'projectorCalibrations': [
        for (final k in calibrations)
          {
            'id': k.id,
            'name': k.name,
            'refWidthMm': k.refWidthMm,
            'refHeightMm': k.refHeightMm,
            'cornersJson': k.cornersJson,
            'palette': k.palette,
            'updatedAt': k.updatedAt.toIso8601String(),
          },
      ],
      'exportHistory': [
        for (final e in exports)
          {
            'id': e.id,
            'draftId': e.draftId,
            'format': e.format,
            'settingsJson': e.settingsJson,
            'filePath': e.filePath,
            'createdAt': e.createdAt.toIso8601String(),
          },
      ],
    };

    final dataBytes = Uint8List.fromList(utf8.encode(jsonEncode(payloadMap)));
    final checksum = getCrc32(dataBytes);

    final summary = BackupSummary(
      customers: customers.length,
      profiles: profiles.length,
      drafts: drafts.length,
      calibrations: calibrations.length,
      exports: exports.length,
    );

    final manifestMap = {
      'app': _appTag,
      'formatVersion': 1,
      'schemaVersion': _db.schemaVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'payloadCrc32': checksum,
      'counts': {
        'customers': summary.customers,
        'measurementProfiles': summary.profiles,
        'patternDrafts': summary.drafts,
        'projectorCalibrations': summary.calibrations,
        'exportHistory': summary.exports,
      },
    };
    final manifestBytes = Uint8List.fromList(
      utf8.encode(jsonEncode(manifestMap)),
    );

    final archive = Archive()
      ..addFile(ArchiveFile(_manifestName, manifestBytes.length, manifestBytes))
      ..addFile(ArchiveFile(_dataName, dataBytes.length, dataBytes));

    final encoded = ZipEncoder().encode(archive);
    return (bytes: Uint8List.fromList(encoded), summary: summary);
  }

  /// Validates [zipBytes] strictly and atomically replaces local database rows.
  ///
  /// Throws [BackupException] without modifying existing data if anything fails.
  Future<BackupSummary> restoreFromZip(Uint8List zipBytes) async {
    if (zipBytes.isEmpty) {
      throw const BackupException('Backup file is empty.');
    }

    Archive archive;
    try {
      archive = ZipDecoder().decodeBytes(zipBytes, verify: true);
    } catch (_) {
      throw const BackupException(
        'Backup file is corrupted or not a valid .zip archive.',
      );
    }

    final manifestFile = archive.findFile(_manifestName);
    final dataFile = archive.findFile(_dataName);
    if (manifestFile == null || dataFile == null) {
      throw const BackupException(
        'Missing manifest.json or data.json in backup archive.',
      );
    }

    final manifestBytes = manifestFile.readBytes();
    final dataBytes = dataFile.readBytes();
    if (manifestBytes == null || dataBytes == null) {
      throw const BackupException(
        'Could not read files inside backup archive.',
      );
    }

    Map<String, dynamic> manifest;
    Map<String, dynamic> data;
    try {
      manifest = jsonDecode(utf8.decode(manifestBytes)) as Map<String, dynamic>;
      data = jsonDecode(utf8.decode(dataBytes)) as Map<String, dynamic>;
    } catch (_) {
      throw const BackupException('Backup JSON data is malformed.');
    }

    if (manifest['app'] != _appTag) {
      throw const BackupException(
        'This archive is not a TailorMaster backup file.',
      );
    }
    final schemaVersion = manifest['schemaVersion'];
    if (schemaVersion is! int ||
        schemaVersion < 1 ||
        schemaVersion > _supportedSchemaVersion) {
      throw BackupException(
        'Unsupported backup schema version ($schemaVersion).',
      );
    }

    final expectedCrc = manifest['payloadCrc32'];
    final actualCrc = getCrc32(dataBytes);
    if (expectedCrc is! int || expectedCrc != actualCrc) {
      throw const BackupException(
        'Backup checksum mismatch — file may be damaged or edited.',
      );
    }

    // Parse ALL records strictly BEFORE opening the DB transaction.
    final customers = _parseList(data, 'customers', _parseCustomer);
    final profiles = _parseList(data, 'measurementProfiles', _parseProfile);
    final drafts = _parseList(data, 'patternDrafts', _parseDraft);
    final calibrations = _parseList(
      data,
      'projectorCalibrations',
      _parseCalibration,
    );
    final exports = _parseList(data, 'exportHistory', _parseExport);

    try {
      await _db.transaction(() async {
        // Delete child tables before parent tables (foreign keys enabled!).
        await _db.delete(_db.exportHistory).go();
        await _db.delete(_db.patternDrafts).go();
        await _db.delete(_db.measurementProfiles).go();
        await _db.delete(_db.projectorCalibrations).go();
        await _db.delete(_db.customers).go();

        await _db.batch((b) {
          if (customers.isNotEmpty) {
            b.insertAll(_db.customers, customers);
          }
          if (profiles.isNotEmpty) {
            b.insertAll(_db.measurementProfiles, profiles);
          }
          if (drafts.isNotEmpty) {
            b.insertAll(_db.patternDrafts, drafts);
          }
          if (calibrations.isNotEmpty) {
            b.insertAll(_db.projectorCalibrations, calibrations);
          }
          if (exports.isNotEmpty) {
            b.insertAll(_db.exportHistory, exports);
          }
        });
      });
    } catch (e) {
      throw BackupException(
        'Restore failed and was rolled back safely (existing data kept): $e',
      );
    }

    return BackupSummary(
      customers: customers.length,
      profiles: profiles.length,
      drafts: drafts.length,
      calibrations: calibrations.length,
      exports: exports.length,
    );
  }

  List<T> _parseList<T>(
    Map<String, dynamic> data,
    String key,
    T Function(Map<String, dynamic>) mapper,
  ) {
    final raw = data[key];
    if (raw is! List) {
      throw BackupException('Backup is missing "$key" table.');
    }
    try {
      return [for (final item in raw) mapper(item as Map<String, dynamic>)];
    } catch (e) {
      throw BackupException('Invalid record in "$key": $e');
    }
  }

  DateTime _reqDate(Map<String, dynamic> m, String key) {
    final s = m[key];
    if (s is! String) throw FormatException('Missing date "$key"');
    return DateTime.parse(s);
  }

  String _reqStr(Map<String, dynamic> m, String key) {
    final s = m[key];
    if (s is! String) throw FormatException('Missing text "$key"');
    return s;
  }

  CustomersCompanion _parseCustomer(Map<String, dynamic> m) =>
      CustomersCompanion.insert(
        id: _reqStr(m, 'id'),
        customerCode: _reqStr(m, 'customerCode'),
        name: _reqStr(m, 'name'),
        phone: Value(m['phone'] as String?),
        notes: Value(m['notes'] as String?),
        createdAt: _reqDate(m, 'createdAt'),
        updatedAt: _reqDate(m, 'updatedAt'),
      );

  MeasurementProfilesCompanion _parseProfile(Map<String, dynamic> m) =>
      MeasurementProfilesCompanion.insert(
        id: _reqStr(m, 'id'),
        customerId: Value(m['customerId'] as String?),
        garmentCategory: Value((m['garmentCategory'] as String?) ?? 'blouse'),
        label: _reqStr(m, 'label'),
        presetSize: Value(m['presetSize'] as String?),
        source: Value((m['source'] as String?) ?? 'body'),
        measurementsJson: _reqStr(m, 'measurementsJson'),
        notes: Value(m['notes'] as String?),
        createdAt: _reqDate(m, 'createdAt'),
        updatedAt: _reqDate(m, 'updatedAt'),
      );

  PatternDraftsCompanion _parseDraft(Map<String, dynamic> m) =>
      PatternDraftsCompanion.insert(
        id: _reqStr(m, 'id'),
        title: _reqStr(m, 'title'),
        customerId: Value(m['customerId'] as String?),
        measurementProfileId: Value(m['measurementProfileId'] as String?),
        garmentCategory: Value((m['garmentCategory'] as String?) ?? 'blouse'),
        templateId: _reqStr(m, 'templateId'),
        formulaVersion: _reqStr(m, 'formulaVersion'),
        selectedComponentsJson: _reqStr(m, 'selectedComponentsJson'),
        measurementsSnapshotJson: _reqStr(m, 'measurementsSnapshotJson'),
        overridesJson: _reqStr(m, 'overridesJson'),
        previewConfigJson: _reqStr(m, 'previewConfigJson'),
        markingProgressJson: _reqStr(m, 'markingProgressJson'),
        thumbnailSvg: Value(m['thumbnailSvg'] as String?),
        createdAt: _reqDate(m, 'createdAt'),
        updatedAt: _reqDate(m, 'updatedAt'),
      );

  ProjectorCalibrationsCompanion _parseCalibration(Map<String, dynamic> m) =>
      ProjectorCalibrationsCompanion.insert(
        id: _reqStr(m, 'id'),
        name: _reqStr(m, 'name'),
        refWidthMm: (m['refWidthMm'] as num).toDouble(),
        refHeightMm: (m['refHeightMm'] as num).toDouble(),
        cornersJson: _reqStr(m, 'cornersJson'),
        palette: Value((m['palette'] as String?) ?? 'dark'),
        updatedAt: _reqDate(m, 'updatedAt'),
      );

  ExportHistoryCompanion _parseExport(Map<String, dynamic> m) =>
      ExportHistoryCompanion.insert(
        id: _reqStr(m, 'id'),
        draftId: _reqStr(m, 'draftId'),
        format: _reqStr(m, 'format'),
        settingsJson: _reqStr(m, 'settingsJson'),
        filePath: Value(m['filePath'] as String?),
        createdAt: _reqDate(m, 'createdAt'),
      );
}
