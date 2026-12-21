import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:uuid/uuid.dart';

import '../../../core/state/app_settings_provider.dart';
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
    this.collarStyle = CollarStyle.none,
    this.backDropStyle = BackDropStyle.none,
    this.patchStyle = PatchStyle.none,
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
  final CollarStyle collarStyle;
  final BackDropStyle backDropStyle;
  final PatchStyle patchStyle;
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
    collarStyle: collarStyle,
    backDropStyle: backDropStyle,
    patchStyle: patchStyle,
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
    CollarStyle? collarStyle,
    BackDropStyle? backDropStyle,
    PatchStyle? patchStyle,
    BlouseMeasurements? measurements,
    BlouseCustomization? customization,
    FitPreset? fitPreset,
    String? customerId,
    String? customerName,
    bool clearCustomer = false,
    String? measurementProfileId,
    bool clearProfileId = false,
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
    collarStyle: collarStyle ?? this.collarStyle,
    backDropStyle: backDropStyle ?? this.backDropStyle,
    patchStyle: patchStyle ?? this.patchStyle,
    measurements: measurements ?? this.measurements,
    customization: customization ?? this.customization,
    fitPreset: fitPreset ?? this.fitPreset,
    customerId: clearCustomer ? null : (customerId ?? this.customerId),
    customerName: clearCustomer ? null : (customerName ?? this.customerName),
    measurementProfileId: (clearCustomer || clearProfileId)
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
  int _editVersion = 0;

  void _bumpEdit() => _editVersion++;

  String _familyLabel(BlouseFamily f) => switch (f) {
    BlouseFamily.threeDart => '3-Dart',
    BlouseFamily.fourDart => '4-Dart',
    BlouseFamily.princess => 'Princess',
    BlouseFamily.katori => 'Katori',
    BlouseFamily.sabyasachi => 'Sabyasachi',
    _ => f.label,
  };

  @override
  StudioSessionState build() {
    final sideSeamIn = ref.read(appSettingsProvider).defaultSideSeamIn;
    return StudioSessionState(
      draftId: _uuid.v4(),
      title: '3-Dart Blouse · Size 36',
      presetSize: '36',
      measurements: standardBlouseMeasurementsForSize(36),
      customization: BlouseCustomization(sideSeamMm: inchToMm(sideSeamIn)),
    );
  }

  void startNew({
    int size = 36,
    String? customerId,
    String? customerName,
    BlouseMeasurements? initialMeasurements,
    String? profileId,
  }) {
    _bumpEdit();
    final sideSeamIn = ref.read(appSettingsProvider).defaultSideSeamIn;
    final m = initialMeasurements ?? standardBlouseMeasurementsForSize(size);
    final sizeTag = initialMeasurements == null ? 'Size $size' : 'Custom';
    final prefix = customerName == null ? '' : '$customerName · ';
    state = StudioSessionState(
      draftId: _uuid.v4(),
      title: '${prefix}3-Dart Blouse · $sizeTag',
      presetSize: initialMeasurements == null ? '$size' : null,
      measurements: m,
      customization: BlouseCustomization(sideSeamMm: inchToMm(sideSeamIn)),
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
      collarStyle: CollarStyle.values.firstWhere(
        (c) => c.name == comps['collarStyle'],
        orElse: () => CollarStyle.none,
      ),
      backDropStyle: BackDropStyle.values.firstWhere(
        (b) => b.name == comps['backDropStyle'],
        orElse: () => BackDropStyle.none,
      ),
      patchStyle: PatchStyle.values.firstWhere(
        (p) => p.name == comps['patchStyle'],
        orElse: () => PatchStyle.none,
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
    state = state.copyWith(
      fabricTileScale: scale.clamp(0.4, 2.5),
      isDirty: true,
    );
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
    _bumpEdit();
    if (customerId == null) {
      state = state.copyWith(clearCustomer: true, isDirty: true);
      return;
    }
    final changed = customerId != state.customerId;
    state = state.copyWith(
      customerId: customerId,
      customerName: customerName,
      clearProfileId: changed,
      isDirty: true,
    );
  }

  void applyPresetSize(int size) {
    _bumpEdit();
    final source = state.measurements.source;
    state = state.copyWith(
      presetSize: '$size',
      measurements: standardBlouseMeasurementsForSize(
        size,
      ).copyWith(source: source),
      title: state.customerName == null
          ? '${_familyLabel(state.family)} Blouse · Size $size'
          : '${state.customerName} · ${_familyLabel(state.family)} · Size $size',
      completedMarkingSteps: const {},
      isDirty: true,
    );
  }

  void setMeasureSource(MeasureSource source) {
    _bumpEdit();
    state = state.copyWith(
      measurements: state.measurements.copyWith(source: source),
      completedMarkingSteps: const {},
      isDirty: true,
    );
  }

  void updateMeasurements(BlouseMeasurements next) {
    _bumpEdit();
    state = state.copyWith(
      measurements: next,
      clearPresetSize: true,
      completedMarkingSteps: const {},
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
    CollarStyle? collarStyle,
    BackDropStyle? backDropStyle,
    PatchStyle? patchStyle,
    FitPreset? fitPreset,
  }) {
    _bumpEdit();
    final nextFamily = family ?? state.family;
    final familyChanged = family != null && family != state.family;
    final nextTitle = familyChanged && state.presetSize != null
        ? (state.customerName == null
              ? '${_familyLabel(nextFamily)} Blouse · Size ${state.presetSize}'
              : '${state.customerName} · ${_familyLabel(nextFamily)} · Size ${state.presetSize}')
        : state.title;
    final requestedSleeve = sleeveStyle ?? state.sleeveStyle;
    final safeSleeve = CatalogCompatibility.effectiveSleeve(
      nextFamily,
      requestedSleeve,
    );
    state = state.copyWith(
      family: family,
      opening: opening,
      hasPatti: hasPatti ??
          (familyChanged && CatalogCompatibility.requiresIntegratedBelt(nextFamily)
              ? true
              : null),
      sleeveStyle: safeSleeve,
      frontNeckStyle: frontNeckStyle,
      backNeckStyle: backNeckStyle,
      collarStyle: collarStyle,
      backDropStyle: backDropStyle,
      patchStyle: patchStyle,
      fitPreset: fitPreset,
      title: nextTitle,
      completedMarkingSteps: const {},
      isDirty: true,
    );
  }

  void updateCustomization(BlouseCustomization next) {
    if (next == state.customization) return;
    _bumpEdit();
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
    } catch (e) {
      debugPrint('TailorMaster: could not decode markingProgressJson: $e');
    }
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
    } catch (e) {
      debugPrint('TailorMaster: could not persist marking step: $e');
    }
  }

  Future<void> resetMarkingProgress() async {
    state = state.copyWith(completedMarkingSteps: const {});
    try {
      await ref
          .read(tailorRepositoryProvider)
          .updateMarkingProgress(state.draftId, const []);
    } catch (e) {
      debugPrint('TailorMaster: could not reset marking progress: $e');
    }
  }

  Future<PatternDraft> saveDraft({String? customTitle}) async {
    final repo = ref.read(tailorRepositoryProvider);
    final snapshotVersion = _editVersion;
    final snapshot = state;
    final title = (customTitle?.trim().isNotEmpty == true)
        ? customTitle!.trim()
        : snapshot.title;
    final previewJson = jsonEncode({
      'colorValue': snapshot.previewColorValue,
      'swatchId': snapshot.previewSwatchId,
      'fabricImagePath': snapshot.fabricImagePath,
      'fabricTileScale': snapshot.fabricTileScale,
    });
    final saved = await repo.upsertDraft(
      id: snapshot.draftId,
      title: title,
      request: snapshot.toRequest(),
      customerId: snapshot.customerId,
      measurementProfileId: snapshot.measurementProfileId,
      presetSize: snapshot.presetSize,
      previewConfigJson: previewJson,
      markingProgressJson: jsonEncode(snapshot.completedMarkingSteps.toList()),
    );
    // Only clear isDirty when no concurrent edit occurred during the save await.
    if (state.draftId == snapshot.draftId && _editVersion == snapshotVersion) {
      state = state.copyWith(title: title, isDirty: false);
    } else if (state.draftId == snapshot.draftId) {
      state = state.copyWith(title: title);
    }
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
