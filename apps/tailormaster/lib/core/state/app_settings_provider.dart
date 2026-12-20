import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/studio_themes.dart';

/// Preferred cutting-markings output highlighted first in the Output Hub.
enum PreferredCutMode { guide, pdfTiled, plotter, projector }

@immutable
class AppSettings {
  const AppSettings({
    this.displayUnit = DisplayUnit.inches,
    this.themeId = StudioThemeId.royalGold,
    this.defaultSideSeamIn = 2.0,
    this.preferredCutMode = PreferredCutMode.guide,
    this.onboardingCompleted = false,
  });

  final DisplayUnit displayUnit;
  final StudioThemeId themeId;
  final double defaultSideSeamIn;
  final PreferredCutMode preferredCutMode;
  final bool onboardingCompleted;

  AppSettings copyWith({
    DisplayUnit? displayUnit,
    StudioThemeId? themeId,
    double? defaultSideSeamIn,
    PreferredCutMode? preferredCutMode,
    bool? onboardingCompleted,
  }) => AppSettings(
    displayUnit: displayUnit ?? this.displayUnit,
    themeId: themeId ?? this.themeId,
    defaultSideSeamIn: defaultSideSeamIn ?? this.defaultSideSeamIn,
    preferredCutMode: preferredCutMode ?? this.preferredCutMode,
    onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
  );
}

/// Optional injected [SharedPreferences] instance populated in `main.dart`.
final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) => null);

class AppSettingsNotifier extends Notifier<AppSettings> {
  static const _kUnit = 'tm_display_unit';
  static const _kTheme = 'tm_theme_id';
  static const _kSideSeam = 'tm_default_side_seam_in';
  static const _kCutMode = 'tm_preferred_cut_mode';
  static const _kOnboarded = 'tm_onboarding_completed';

  SharedPreferences? get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    if (prefs == null) return const AppSettings();

    final unitName = prefs.getString(_kUnit);
    final themeName = prefs.getString(_kTheme);
    final cutModeName = prefs.getString(_kCutMode);

    final rawSideSeam = prefs.getDouble(_kSideSeam) ?? 2.0;
    final safeSideSeam = rawSideSeam == 1.5 || rawSideSeam == 2.0
        ? rawSideSeam
        : 2.0;

    return AppSettings(
      displayUnit: DisplayUnit.values.firstWhere(
        (u) => u.name == unitName,
        orElse: () => DisplayUnit.inches,
      ),
      themeId: StudioThemeId.values.firstWhere(
        (t) => t.name == themeName,
        orElse: () => StudioThemeId.royalGold,
      ),
      defaultSideSeamIn: safeSideSeam,
      preferredCutMode: PreferredCutMode.values.firstWhere(
        (m) => m.name == cutModeName,
        orElse: () => PreferredCutMode.guide,
      ),
      onboardingCompleted: prefs.getBool(_kOnboarded) ?? false,
    );
  }

  Future<void> setDisplayUnit(DisplayUnit unit) async {
    state = state.copyWith(displayUnit: unit);
    await _prefs?.setString(_kUnit, unit.name);
  }

  Future<void> setTheme(StudioThemeId themeId) async {
    state = state.copyWith(themeId: themeId);
    await _prefs?.setString(_kTheme, themeId.name);
  }

  Future<void> setDefaultSideSeamIn(double valueIn) async {
    state = state.copyWith(defaultSideSeamIn: valueIn);
    await _prefs?.setDouble(_kSideSeam, valueIn);
  }

  Future<void> setPreferredCutMode(PreferredCutMode mode) async {
    state = state.copyWith(preferredCutMode: mode);
    await _prefs?.setString(_kCutMode, mode.name);
  }

  Future<void> completeOnboarding() async {
    state = state.copyWith(onboardingCompleted: true);
    await _prefs?.setBool(_kOnboarded, true);
  }

  Future<void> resetOnboarding() async {
    state = state.copyWith(onboardingCompleted: false);
    await _prefs?.setBool(_kOnboarded, false);
  }
}

final appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettings>(
  AppSettingsNotifier.new,
);
