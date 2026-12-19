import 'package:drift/drift.dart';

/// Saved boutique/home customers linked to measurement profiles and drafts.
class Customers extends Table {
  TextColumn get id => text()();
  TextColumn get customerCode => text().unique()();
  TextColumn get name => text()();
  TextColumn get phone => text().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Reusable measurement profiles (supports `Regular`, `Trial 1`, `Bridal`, etc.).
class MeasurementProfiles extends Table {
  TextColumn get id => text()();
  TextColumn get customerId => text().nullable().references(
    Customers,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get garmentCategory =>
      text().withDefault(const Constant('blouse'))();
  TextColumn get label => text()();
  TextColumn get presetSize => text().nullable()();
  TextColumn get source => text().withDefault(const Constant('body'))();
  TextColumn get measurementsJson => text()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Saved pattern drafts with **immutable measurement snapshots** so editing
/// a customer profile later never mutates an archived cut pattern.
class PatternDrafts extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get customerId => text().nullable().references(
    Customers,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get measurementProfileId => text().nullable().references(
    MeasurementProfiles,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get garmentCategory =>
      text().withDefault(const Constant('blouse'))();
  TextColumn get templateId => text()();
  TextColumn get formulaVersion => text()();
  TextColumn get selectedComponentsJson => text()();
  TextColumn get measurementsSnapshotJson => text()();
  TextColumn get overridesJson => text()();
  TextColumn get previewConfigJson => text()();
  TextColumn get markingProgressJson => text()();
  TextColumn get thumbnailSvg => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Saved 4-corner projector keystone calibrations (Phase 10).
class ProjectorCalibrations extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  RealColumn get refWidthMm => real()();
  RealColumn get refHeightMm => real()();
  TextColumn get cornersJson => text()();
  TextColumn get palette => text().withDefault(const Constant('dark'))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Log of generated PDF / PLT / DXF / SVG exports.
class ExportHistory extends Table {
  TextColumn get id => text()();
  TextColumn get draftId =>
      text().references(PatternDrafts, #id, onDelete: KeyAction.cascade)();
  TextColumn get format => text()();
  TextColumn get settingsJson => text()();
  TextColumn get filePath => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
