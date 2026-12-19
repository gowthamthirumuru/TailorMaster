import 'package:flutter/material.dart';

/// Spacing, radii, elevation, typography, motion, and universal CAD color
/// tokens defined in DESIGN_PLAN.md.
abstract final class TmSpace {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;
  static const double touchMin = 48;
}

abstract final class TmRadius {
  static const double input = 10;
  static const double card = 16;
  static const double sheet = 24;
  static const double pill = 999;

  static final BorderRadius inputAll = BorderRadius.circular(input);
  static final BorderRadius cardAll = BorderRadius.circular(card);
  static final BorderRadius sheetTop = const BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
  static final BorderRadius pillAll = BorderRadius.circular(pill);
}

abstract final class TmMotion {
  static const Duration fast = Duration(milliseconds: 140);
  static const Duration base = Duration(milliseconds: 240);
  static const Duration canvas = Duration(milliseconds: 320);

  static const Curve fastCurve = Curves.easeOutCubic;
  static const Curve baseCurve = Curves.easeInOutCubic;
  static const Curve canvasCurve = Curves.easeOutQuart;
}

abstract final class TmElevation {
  static const List<BoxShadow> raised = [
    BoxShadow(color: Color(0x0F141C2B), blurRadius: 8, offset: Offset(0, 2)),
  ];

  static const List<BoxShadow> modal = [
    BoxShadow(color: Color(0x1F141C2B), blurRadius: 24, offset: Offset(0, 8)),
  ];
}

/// Universal CAD drafting line semantics shared across Canvas, Marking Guide,
/// PDF, and SVG rendering (light paper background).
abstract final class TmCadColors {
  static const Color cutLine = Color(0xFF0F172A);
  static const Color stitchLine = Color(0xFF2F55D4);
  static const Color seamTint = Color(0x0F2F55D4);
  static const Color foldLine = Color(0xFFB91C1C);
  static const Color dartLine = Color(0xFFB45309);
  static const Color grainLine = Color(0xFF0F766E);
  static const Color gridMinor = Color(0xFFE2E8F0);
  static const Color gridMajor = Color(0xFFCBD5E1);
  static const Color gridText = Color(0xFF64748B);
}

/// Semantic studio palette exposed via `Theme.of(context).extension<TmColors>()!`.
@immutable
class TmColors extends ThemeExtension<TmColors> {
  const TmColors({
    required this.canvas,
    required this.surface,
    required this.surfaceMuted,
    required this.selectedTint,
    required this.primary,
    required this.primaryHover,
    required this.accent,
    required this.accentText,
    required this.accentSoft,
    required this.inkPrimary,
    required this.inkSecondary,
    required this.inkMuted,
    required this.borderSubtle,
    required this.borderStrong,
    required this.success,
    required this.warning,
    required this.error,
    required this.info,
  });

  final Color canvas;
  final Color surface;
  final Color surfaceMuted;
  final Color selectedTint;
  final Color primary;
  final Color primaryHover;
  final Color accent;
  final Color accentText;
  final Color accentSoft;
  final Color inkPrimary;
  final Color inkSecondary;
  final Color inkMuted;
  final Color borderSubtle;
  final Color borderStrong;
  final Color success;
  final Color warning;
  final Color error;
  final Color info;

  @override
  TmColors copyWith({
    Color? canvas,
    Color? surface,
    Color? surfaceMuted,
    Color? selectedTint,
    Color? primary,
    Color? primaryHover,
    Color? accent,
    Color? accentText,
    Color? accentSoft,
    Color? inkPrimary,
    Color? inkSecondary,
    Color? inkMuted,
    Color? borderSubtle,
    Color? borderStrong,
    Color? success,
    Color? warning,
    Color? error,
    Color? info,
  }) {
    return TmColors(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      selectedTint: selectedTint ?? this.selectedTint,
      primary: primary ?? this.primary,
      primaryHover: primaryHover ?? this.primaryHover,
      accent: accent ?? this.accent,
      accentText: accentText ?? this.accentText,
      accentSoft: accentSoft ?? this.accentSoft,
      inkPrimary: inkPrimary ?? this.inkPrimary,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      inkMuted: inkMuted ?? this.inkMuted,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderStrong: borderStrong ?? this.borderStrong,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      info: info ?? this.info,
    );
  }

  @override
  TmColors lerp(covariant ThemeExtension<TmColors>? other, double t) {
    if (other is! TmColors) return this;
    return TmColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      selectedTint: Color.lerp(selectedTint, other.selectedTint, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryHover: Color.lerp(primaryHover, other.primaryHover, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentText: Color.lerp(accentText, other.accentText, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      inkPrimary: Color.lerp(inkPrimary, other.inkPrimary, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      info: Color.lerp(info, other.info, t)!,
    );
  }
}

extension TmThemeContext on BuildContext {
  TmColors get tmColors => Theme.of(this).extension<TmColors>()!;
  TextTheme get tmText => Theme.of(this).textTheme;
}

/// Tabular numeral style helper for jitter-free measurements and rulers.
TextStyle tmMetricStyle({
  required Color color,
  double fontSize = 18,
  FontWeight fontWeight = FontWeight.w600,
  bool mono = false,
}) => TextStyle(
  fontFamily: mono ? 'JetBrainsMono' : 'PlusJakartaSans',
  fontSize: fontSize,
  fontWeight: fontWeight,
  color: color,
  height: 1.22,
  fontFeatures: const [FontFeature.tabularFigures()],
);
