import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:uuid/uuid.dart';

import '../../../data/db/app_database.dart';
import '../../../data/repositories/database_providers.dart';
import '../../../data/repositories/serialization.dart';

/// Editable in-memory session driving the 5-step Pattern Studio wizard,
/// live pattern re-drafting, and Undo/Redo customization history.
@immutable
class StudioSessionState {
  const StudioSessionState({
    required this.draftId,
    required this.title,
    required this.measurements,
    this.presetSize = '36',
    this.family = BlouseFamily.threeDart,
    this.opening = BlouseOpening.backOpen,
    this.hasPatti = true,
    this.sleeveStyle = BasicSleeveStyle.basic,
    this.frontNeckStyle = BasicNeckStyle.round,
    this.backNeckStyle = BasicNeckStyle.uDeep,
    this.customization = const BlouseCustomization(),
    this.fitPreset = FitPreset.standardBalanced,
    this.customerId,
    this.customerName,
    this.measurementProfileId,
    this.previewColorValue,
    this.previewSwatchId,
    this.fabricImagePath,
    this.fabricTileScale = 1.0,
    this.completedMarkingSteps = const {},
    this.undoStack = const [],
    this.redoStack = const [],
    this.isDirty = false,
  });

  final String draftId;
  final String title;
  final String? presetSize;
  final BlouseFamily family;
  final BlouseOpening opening;
  final bool hasPatti;
  final BasicSleeveStyle sleeveStyle;
  final BasicNeckStyle frontNeckStyle;
  final BasicNeckStyle backNeckStyle;
  final BlouseMeasurements measurements;
  final BlouseCustomization customization;
  final FitPreset fitPreset;
  final String? customerId;
  final String? customerName;
  final String? measurementProfileId;
  final int? previewColorValue;
  final String? previewSwatchId;
  final String? fabricImagePath;
  final double fabricTileScale;
  final Set<String> completedMarkingSteps;
  final List<BlouseCustomization> undoStack;
  final List<BlouseCustomization> redoStack;
  final bool isDirty;

  bool get canUndo => undoStack.isNotEmpty;
  bool get canRedo => redoStack.isNotEmpty;

  BlouseDraftRequest toRequest() => BlouseDraftRequest(
    id: draftId,
    title: title,
    measurements: measurements,
    family: family,
    opening: opening,
    hasPatti: hasPatti,
    sleeveStyle: sleeveStyle,
    frontNeckStyle: frontNeckStyle,
    backNeckStyle: backNeckStyle,
    customization: customization,
    fitPreset: fitPreset,
  );

  StudioSessionState copyWith({
    String? draftId,
    String? title,
    String? presetSize,
    bool clearPresetSize = false,
    BlouseFamily? family,
    BlouseOpening? opening,
    bool? hasPatti,
    BasicSleeveStyle? sleeveStyle,
    BasicNeckStyle? frontNeckStyle,
    BasicNeckStyle? backNeckStyle,
    BlouseMeasurements? measurements,
    BlouseCustomization? customization,
    FitPreset? fitPreset,
    String? customerId,
    String? customerName,
    bool clearCustomer = false,
    String? measurementProfileId,
    int? previewColorValue,
    bool clearPreviewColor = false,
    String? previewSwatchId,
    bool clearPreviewSwatch = false,
    String? fabricImagePath,
    bool clearFabricImage = false,
    double? fabricTileScale,
    Set<String>? completedMarkingSteps,
    List<BlouseCustomization>? undoStack,
    List<BlouseCustomization>? redoStack,
    bool? isDirty,
  }) => StudioSessionState(
    draftId: draftId ?? this.draftId,
    title: title ?? this.title,
    presetSize: clearPresetSize ? null : (presetSize ?? this.presetSize),
    family: family ?? this.family,
    opening: opening ?? this.opening,
    hasPatti: hasPatti ?? this.hasPatti,
    sleeveStyle: sleeveStyle ?? this.sleeveStyle,
    frontNeckStyle: frontNeckStyle ?? this.frontNeckStyle,
    backNeckStyle: backNeckStyle ?? this.backNeckStyle,
    measurements: measurements ?? this.measurements,
    customization: customization ?? this.customization,
    fitPreset: fitPreset ?? this.fitPreset,
    customerId: clearCustomer ? null : (customerId ?? this.customerId),
    customerName: clearCustomer ? null : (customerName ?? this.customerName),
    measurementProfileId: clearCustomer
        ? null
        : (measurementProfileId ?? this.measurementProfileId),
    previewColorValue: clearPreviewColor
        ? null
        : (previewColorValue ?? this.previewColorValue),
    previewSwatchId: clearPreviewSwatch
        ? null
        : (previewSwatchId ?? this.previewSwatchId),
    fabricImagePath: clearFabricImage
        ? null
        : (fabricImagePath ?? this.fabricImagePath),
    fabricTileScale: fabricTileScale ?? this.fabricTileScale,
    completedMarkingSteps: completedMarkingSteps ?? this.completedMarkingSteps,
    undoStack: undoStack ?? this.undoStack,
    redoStack: redoStack ?? this.redoStack,
    isDirty: isDirty ?? this.isDirty,
  );
}

class StudioSessionNotifier extends Notifier<StudioSessionState> {
  static const _uuid = Uuid();

  @override
  StudioSessionState build() => StudioSessionState(
    draftId: _uuid.v4(),
    title: '3-Dart Blouse · Size 36',
    presetSize: '36',
    measurements: standardBlouseMeasurementsForSize(36),
  );

  void startNew({
    int size = 36,
    String? customerId,
    String? customerName,
    BlouseMeasurements? initialMeasurements,
    String? profileId,
  }) {
    final m = initialMeasurements ?? standardBlouseMeasurementsForSize(size);
    final sizeTag = initialMeasurements == null ? 'Size $size' : 'Custom';
    final prefix = customerName == null ? '' : '$customerName · ';
    state = StudioSessionState(
      draftId: _uuid.v4(),
      title: '${prefix}3-Dart Blouse · $sizeTag',
      presetSize: initialMeasurements == null ? '$size' : null,
      measurements: m,
      customerId: customerId,
      customerName: customerName,
      measurementProfileId: profileId,
      isDirty: true,
    );
  }

  void loadFromDraft(PatternDraft draft, {String? customerName}) {
    final comps = decodeJsonMap(draft.selectedComponentsJson);
    final preview = decodeJsonMap(draft.previewConfigJson);
    state = StudioSessionState(
      draftId: draft.id,
      title: draft.title,
      presetSize: comps['presetSize'] as String?,
      family: BlouseFamily.values.firstWhere(
        (f) => f.name == comps['family'],
        orElse: () => BlouseFamily.threeDart,
      ),
      opening: BlouseOpening.values.firstWhere(
        (o) => o.name == comps['opening'],
        orElse: () => BlouseOpening.backOpen,
      ),
      hasPatti: (comps['hasPatti'] as bool?) ?? true,
      sleeveStyle: BasicSleeveStyle.values.firstWhere(
        (s) => s.name == comps['sleeveStyle'],
        orElse: () => BasicSleeveStyle.basic,
      ),
      frontNeckStyle: BasicNeckStyle.values.firstWhere(
        (n) => n.name == comps['frontNeckStyle'],
        orElse: () => BasicNeckStyle.round,
      ),
      backNeckStyle: BasicNeckStyle.values.firstWhere(
        (n) => n.name == comps['backNeckStyle'],
        orElse: () => BasicNeckStyle.uDeep,
      ),
      fitPreset: FitPreset.all.firstWhere(
        (p) => p.id == comps['fitPresetId'],
        orElse: () => FitPreset.standardBalanced,
      ),
      measurements: decodeBlouseMeasurements(draft.measurementsSnapshotJson),
      customization: decodeBlouseCustomization(draft.overridesJson),
      customerId: draft.customerId,
      customerName: customerName,
      measurementProfileId: draft.measurementProfileId,
      previewColorValue: (preview['colorValue'] as num?)?.toInt(),
      previewSwatchId: preview['swatchId'] as String?,
      fabricImagePath: preview['fabricImagePath'] as String?,
      fabricTileScale: ((preview['fabricTileScale'] as num?) ?? 1.0).toDouble(),
      completedMarkingSteps: _decodeStepKeys(draft.markingProgressJson),
      isDirty: false,
    );
  }

  void setPreviewColor(int? colorValue) {
    state = state.copyWith(
      previewColorValue: colorValue,
      clearPreviewColor: colorValue == null,
      clearPreviewSwatch: colorValue != null,
      clearFabricImage: colorValue != null,
      isDirty: true,
    );
  }

  void setPreviewSwatch(String? swatchId) {
    state = state.copyWith(
      previewSwatchId: swatchId,
      clearPreviewSwatch: swatchId == null,
      clearPreviewColor: swatchId != null,
      clearFabricImage: swatchId != null,
      isDirty: true,
    );
  }

  void setFabricImage(String? path) {
    state = state.copyWith(
      fabricImagePath: path,
      clearFabricImage: path == null,
      clearPreviewColor: path != null,
      clearPreviewSwatch: path != null,
      isDirty: true,
    );
  }

  void setFabricTileScale(double scale) {
    state = state.copyWith(fabricTileScale: scale.clamp(0.4, 2.5));
  }

  void clearPreviewFill() {
    state = state.copyWith(
      clearPreviewColor: true,
      clearPreviewSwatch: true,
      clearFabricImage: true,
      isDirty: true,
    );
  }

  void setCustomer({String? customerId, String? customerName}) {
    if (customerId == null) {
      state = state.copyWith(clearCustomer: true, isDirty: true);
      return;
    }
    state = state.copyWith(
      customerId: customerId,
      customerName: customerName,
      isDirty: true,
    );
  }

  void applyPresetSize(int size) {
    final source = state.measurements.source;
    state = state.copyWith(
      presetSize: '$size',
      measurements: standardBlouseMeasurementsForSize(
        size,
      ).copyWith(source: source),
      title: state.customerName == null
          ? '${state.family == BlouseFamily.threeDart ? "3-Dart" : state.family.name} Blouse · Size $size'
          : '${state.customerName} · Blouse · Size $size',
      isDirty: true,
    );
  }

  void setMeasureSource(MeasureSource source) {
    state = state.copyWith(
      measurements: state.measurements.copyWith(source: source),
      isDirty: true,
    );
  }

  void updateMeasurements(BlouseMeasurements next) {
    state = state.copyWith(
      measurements: next,
      clearPresetSize: true,
      isDirty: true,
    );
  }

  void updateStyle({
    BlouseFamily? family,
    BlouseOpening? opening,
    bool? hasPatti,
    BasicSleeveStyle? sleeveStyle,
    BasicNeckStyle? frontNeckStyle,
    BasicNeckStyle? backNeckStyle,
    FitPreset? fitPreset,
  }) {
    state = state.copyWith(
      family: family,
      opening: opening,
      hasPatti: hasPatti,
      sleeveStyle: sleeveStyle,
      frontNeckStyle: frontNeckStyle,
      backNeckStyle: backNeckStyle,
      fitPreset: fitPreset,
      isDirty: true,
    );
  }

  void updateCustomization(BlouseCustomization next) {
    final history = [...state.undoStack, state.customization];
    final capped = history.length > 30
        ? history.sublist(history.length - 30)
        : history;
    state = state.copyWith(
      customization: next,
      undoStack: capped,
      redoStack: const [],
      isDirty: true,
    );
  }

  void undo() {
    if (!state.canUndo) return;
    final prev = state.undoStack.last;
    state = state.copyWith(
      customization: prev,
      undoStack: state.undoStack.sublist(0, state.undoStack.length - 1),
      redoStack: [...state.redoStack, state.customization],
      isDirty: true,
    );
  }

  void redo() {
    if (!state.canRedo) return;
    final next = state.redoStack.last;
    state = state.copyWith(
      customization: next,
      undoStack: [...state.undoStack, state.customization],
      redoStack: state.redoStack.sublist(0, state.redoStack.length - 1),
      isDirty: true,
    );
  }

  void resetCustomization() {
    updateCustomization(const BlouseCustomization());
  }

  static Set<String> _decodeStepKeys(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.map((e) => e.toString()).toSet();
      }
    } catch (_) {}
    return const {};
  }

  Future<void> toggleMarkingStep(String stepKey) async {
    final next = Set<String>.from(state.completedMarkingSteps);
    if (!next.remove(stepKey)) {
      next.add(stepKey);
    }
    state = state.copyWith(completedMarkingSteps: next);
    try {
      await ref
          .read(tailorRepositoryProvider)
          .updateMarkingProgress(state.draftId, next);
    } catch (_) {
      // Unsaved draft or test stub without DB; in-memory state stays updated.
    }
  }

  Future<void> resetMarkingProgress() async {
    state = state.copyWith(completedMarkingSteps: const {});
    try {
      await ref
          .read(tailorRepositoryProvider)
          .updateMarkingProgress(state.draftId, const []);
    } catch (_) {}
  }

  Future<PatternDraft> saveDraft({String? customTitle}) async {
    final repo = ref.read(tailorRepositoryProvider);
    final title = (customTitle?.trim().isNotEmpty == true)
        ? customTitle!.trim()
        : state.title;
    final previewJson = jsonEncode({
      'colorValue': state.previewColorValue,
      'swatchId': state.previewSwatchId,
      'fabricImagePath': state.fabricImagePath,
      'fabricTileScale': state.fabricTileScale,
    });
    final saved = await repo.upsertDraft(
      id: state.draftId,
      title: title,
      request: state.toRequest(),
      customerId: state.customerId,
      measurementProfileId: state.measurementProfileId,
      presetSize: state.presetSize,
      previewConfigJson: previewJson,
      markingProgressJson: jsonEncode(state.completedMarkingSteps.toList()),
    );
    state = state.copyWith(title: title, isDirty: false);
    return saved;
  }
}

final studioSessionProvider =
    NotifierProvider<StudioSessionNotifier, StudioSessionState>(
      StudioSessionNotifier.new,
    );

final draftingEngineProvider = Provider<DraftingEngine>(
  (_) => const DraftingEngine(),
);

/// Derived live [PatternDocument] recomputed instantaneously on any edit.
final computedPatternProvider = Provider<PatternDocument>((ref) {
  final session = ref.watch(studioSessionProvider);
  final engine = ref.watch(draftingEngineProvider);
  return engine.draftBlouse(session.toRequest());
});
