import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/studio_themes.dart';

/// Preferred cutting-markings output highlighted first in the Output Hub.
enum PreferredCutMode { guide, pdfTiled, plotter, projector }

/// App-wide boutique settings & drafting defaults persisted immediately to
/// [SharedPreferences] so every preference survives app restarts and reboots.
@immutable
class AppSettings {
  const AppSettings({
    this.displayUnit = DisplayUnit.inches,
    this.displayFormat = MeasurementDisplayFormat.inchesDecimal,
    this.themeId = StudioThemeId.royalGold,
    this.defaultSideSeamIn = 2.0,
    this.defaultHookSeamIn = 0.5,
    this.preferredCutMode = PreferredCutMode.guide,
    this.defaultRollWidth = FabricRollWidth.cloth36In,
    this.keepScreenAwakeInMarking = false,
    this.includeRulerOnPdf = true,
    this.showShopBrandingOnExports = true,
  });

  final DisplayUnit displayUnit;
  final MeasurementDisplayFormat displayFormat;
  final StudioThemeId themeId;
  final double defaultSideSeamIn;
  final double defaultHookSeamIn;
  final PreferredCutMode preferredCutMode;
  final FabricRollWidth defaultRollWidth;
  final bool keepScreenAwakeInMarking;
  final bool includeRulerOnPdf;
  final bool showShopBrandingOnExports;

  AppSettings copyWith({
    DisplayUnit? displayUnit,
    MeasurementDisplayFormat? displayFormat,
    StudioThemeId? themeId,
    double? defaultSideSeamIn,
    double? defaultHookSeamIn,
    PreferredCutMode? preferredCutMode,
    FabricRollWidth? defaultRollWidth,
    bool? keepScreenAwakeInMarking,
    bool? includeRulerOnPdf,
    bool? showShopBrandingOnExports,
  }) => AppSettings(
    displayUnit: displayUnit ?? this.displayUnit,
    displayFormat: displayFormat ?? this.displayFormat,
    themeId: themeId ?? this.themeId,
    defaultSideSeamIn: defaultSideSeamIn ?? this.defaultSideSeamIn,
    defaultHookSeamIn: defaultHookSeamIn ?? this.defaultHookSeamIn,
    preferredCutMode: preferredCutMode ?? this.preferredCutMode,
    defaultRollWidth: defaultRollWidth ?? this.defaultRollWidth,
    keepScreenAwakeInMarking:
        keepScreenAwakeInMarking ?? this.keepScreenAwakeInMarking,
    includeRulerOnPdf: includeRulerOnPdf ?? this.includeRulerOnPdf,
    showShopBrandingOnExports:
        showShopBrandingOnExports ?? this.showShopBrandingOnExports,
  );
}

/// Optional injected [SharedPreferences] instance populated in `main.dart`.
final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) => null);

class AppSettingsNotifier extends Notifier<AppSettings> {
  static const _kUnit = 'tm_display_unit';
  static const _kDisplayFormat = 'tm_display_format';
  static const _kTheme = 'tm_theme_id';
  static const _kSideSeam = 'tm_default_side_seam_in';
  static const _kHookSeam = 'tm_default_hook_seam_in';
  static const _kCutMode = 'tm_preferred_cut_mode';
  static const _kRollWidth = 'tm_default_roll_width';
  static const _kKeepAwake = 'tm_keep_awake_marking';
  static const _kIncludeRuler = 'tm_include_ruler_pdf';
  static const _kShowBranding = 'tm_show_shop_branding';

  SharedPreferences? get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    if (prefs == null) return const AppSettings();

    final unitName = prefs.getString(_kUnit);
    final formatName = prefs.getString(_kDisplayFormat);
    final themeName = prefs.getString(_kTheme);
    final cutModeName = prefs.getString(_kCutMode);
    final rollName = prefs.getString(_kRollWidth);

    final rawSideSeam = prefs.getDouble(_kSideSeam) ?? 2.0;
    final safeSideSeam = rawSideSeam == 1.5 || rawSideSeam == 2.0
        ? rawSideSeam
        : 2.0;

    final rawHookSeam = prefs.getDouble(_kHookSeam) ?? 0.5;
    final safeHookSeam =
        (rawHookSeam == 0.5 || rawHookSeam == 0.75 || rawHookSeam == 1.0)
        ? rawHookSeam
        : 0.5;

    final resolvedUnit = DisplayUnit.values.firstWhere(
      (u) => u.name == unitName,
      orElse: () => DisplayUnit.inches,
    );
    final resolvedFormat = MeasurementDisplayFormat.values.firstWhere(
      (f) => f.name == formatName,
      orElse: () => resolvedUnit == DisplayUnit.centimeters
          ? MeasurementDisplayFormat.centimeters
          : MeasurementDisplayFormat.inchesDecimal,
    );

    return AppSettings(
      displayUnit: resolvedFormat.displayUnit,
      displayFormat: resolvedFormat,
      themeId: StudioThemeId.values.firstWhere(
        (t) => t.name == themeName,
        orElse: () => StudioThemeId.royalGold,
      ),
      defaultSideSeamIn: safeSideSeam,
      defaultHookSeamIn: safeHookSeam,
      preferredCutMode: PreferredCutMode.values.firstWhere(
        (m) => m.name == cutModeName,
        orElse: () => PreferredCutMode.guide,
      ),
      defaultRollWidth: FabricRollWidth.values.firstWhere(
        (r) => r.name == rollName,
        orElse: () => FabricRollWidth.cloth36In,
      ),
      keepScreenAwakeInMarking: prefs.getBool(_kKeepAwake) ?? false,
      includeRulerOnPdf: prefs.getBool(_kIncludeRuler) ?? true,
      showShopBrandingOnExports: prefs.getBool(_kShowBranding) ?? true,
    );
  }

  Future<void> setDisplayUnit(DisplayUnit unit) async {
    final nextFormat = unit == DisplayUnit.centimeters
        ? MeasurementDisplayFormat.centimeters
        : (state.displayFormat == MeasurementDisplayFormat.inchesFraction
              ? MeasurementDisplayFormat.inchesFraction
              : MeasurementDisplayFormat.inchesDecimal);
    state = state.copyWith(displayUnit: unit, displayFormat: nextFormat);
    await _prefs?.setString(_kUnit, unit.name);
    await _prefs?.setString(_kDisplayFormat, nextFormat.name);
  }

  Future<void> setDisplayFormat(MeasurementDisplayFormat format) async {
    state = state.copyWith(
      displayFormat: format,
      displayUnit: format.displayUnit,
    );
    await _prefs?.setString(_kDisplayFormat, format.name);
    await _prefs?.setString(_kUnit, format.displayUnit.name);
  }

  Future<void> setTheme(StudioThemeId themeId) async {
    state = state.copyWith(themeId: themeId);
    await _prefs?.setString(_kTheme, themeId.name);
  }

  Future<void> setDefaultSideSeamIn(double valueIn) async {
    state = state.copyWith(defaultSideSeamIn: valueIn);
    await _prefs?.setDouble(_kSideSeam, valueIn);
  }

  Future<void> setDefaultHookSeamIn(double valueIn) async {
    state = state.copyWith(defaultHookSeamIn: valueIn);
    await _prefs?.setDouble(_kHookSeam, valueIn);
  }

  Future<void> setPreferredCutMode(PreferredCutMode mode) async {
    state = state.copyWith(preferredCutMode: mode);
    await _prefs?.setString(_kCutMode, mode.name);
  }

  Future<void> setDefaultRollWidth(FabricRollWidth width) async {
    state = state.copyWith(defaultRollWidth: width);
    await _prefs?.setString(_kRollWidth, width.name);
  }

  Future<void> setKeepScreenAwakeInMarking(bool value) async {
    state = state.copyWith(keepScreenAwakeInMarking: value);
    await _prefs?.setBool(_kKeepAwake, value);
  }

  Future<void> setIncludeRulerOnPdf(bool value) async {
    state = state.copyWith(includeRulerOnPdf: value);
    await _prefs?.setBool(_kIncludeRuler, value);
  }

  Future<void> setShowShopBrandingOnExports(bool value) async {
    state = state.copyWith(showShopBrandingOnExports: value);
    await _prefs?.setBool(_kShowBranding, value);
  }

  /// Resets app preferences back to factory defaults without touching saved
  /// customers, measurements, drafts, or tailor account/shop profile.
  Future<void> resetDefaults() async {
    const defaults = AppSettings();
    state = defaults;
    final prefs = _prefs;
    if (prefs == null) return;
    await prefs.setString(_kUnit, defaults.displayUnit.name);
    await prefs.setString(_kDisplayFormat, defaults.displayFormat.name);
    await prefs.setString(_kTheme, defaults.themeId.name);
    await prefs.setDouble(_kSideSeam, defaults.defaultSideSeamIn);
    await prefs.setDouble(_kHookSeam, defaults.defaultHookSeamIn);
    await prefs.setString(_kCutMode, defaults.preferredCutMode.name);
    await prefs.setString(_kRollWidth, defaults.defaultRollWidth.name);
    await prefs.setBool(_kKeepAwake, defaults.keepScreenAwakeInMarking);
    await prefs.setBool(_kIncludeRuler, defaults.includeRulerOnPdf);
    await prefs.setBool(_kShowBranding, defaults.showShopBrandingOnExports);
  }
}

final appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettings>(
  AppSettingsNotifier.new,
);
