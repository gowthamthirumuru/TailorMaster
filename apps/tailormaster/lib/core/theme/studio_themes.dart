import 'package:flutter/material.dart';

import 'tokens.dart';

/// All 7 studio color themes from DESIGN_PLAN.md (Royal Navy & Gold default).
enum StudioThemeId {
  royalGold(
    label: 'Royal & Gold',
    primary: Color(0xFF162A46),
    primaryHover: Color(0xFF1F3A60),
    accent: Color(0xFFB88A2E),
    accentText: Color(0xFF8C671C),
    accentSoft: Color(0xFFF7EED7),
    canvas: Color(0xFFF7F5F0),
    selectedTint: Color(0xFFEAEFF6),
  ),
  atelierCrimson(
    label: 'Atelier Crimson',
    primary: Color(0xFF6E1F2E),
    primaryHover: Color(0xFF842739),
    accent: Color(0xFFC99A49),
    accentText: Color(0xFF86611E),
    accentSoft: Color(0xFFF8EFE0),
    canvas: Color(0xFFFAF6F5),
    selectedTint: Color(0xFFF6ECEE),
  ),
  oceanBreeze(
    label: 'Ocean Breeze',
    primary: Color(0xFF0E4D64),
    primaryHover: Color(0xFF14617D),
    accent: Color(0xFF2AA198),
    accentText: Color(0xFF176B64),
    accentSoft: Color(0xFFE2F4F2),
    canvas: Color(0xFFF2F8F8),
    selectedTint: Color(0xFFE4F0F4),
  ),
  sageSand(
    label: 'Sage & Sand',
    primary: Color(0xFF3A5A40),
    primaryHover: Color(0xFF476D4E),
    accent: Color(0xFFA3B18A),
    accentText: Color(0xFF4E5B3A),
    accentSoft: Color(0xFFEDF1E7),
    canvas: Color(0xFFF6F5F0),
    selectedTint: Color(0xFFE9EFEA),
  ),
  lavenderDream(
    label: 'Lavender Dream',
    primary: Color(0xFF4A3566),
    primaryHover: Color(0xFF5D4480),
    accent: Color(0xFFB5838D),
    accentText: Color(0xFF7D4E59),
    accentSoft: Color(0xFFF5ECEE),
    canvas: Color(0xFFF7F4F9),
    selectedTint: Color(0xFFEEEAF4),
  ),
  blushBerry(
    label: 'Blush & Berry',
    primary: Color(0xFF6D2E46),
    primaryHover: Color(0xFF833854),
    accent: Color(0xFFD49AA3),
    accentText: Color(0xFF894B56),
    accentSoft: Color(0xFFF8ECEE),
    canvas: Color(0xFFFBF5F6),
    selectedTint: Color(0xFFF4E9ED),
  ),
  peachFizz(
    label: 'Peach Fizz',
    primary: Color(0xFF7C3F2C),
    primaryHover: Color(0xFF944C36),
    accent: Color(0xFFD98A5F),
    accentText: Color(0xFF8D4D2B),
    accentSoft: Color(0xFFFBEFE6),
    canvas: Color(0xFFFCF6F2),
    selectedTint: Color(0xFFF5EBE5),
  );

  const StudioThemeId({
    required this.label,
    required this.primary,
    required this.primaryHover,
    required this.accent,
    required this.accentText,
    required this.accentSoft,
    required this.canvas,
    required this.selectedTint,
  });

  final String label;
  final Color primary;
  final Color primaryHover;
  final Color accent;
  final Color accentText;
  final Color accentSoft;
  final Color canvas;
  final Color selectedTint;

  TmColors toTmColors() => TmColors(
    canvas: canvas,
    surface: Colors.white,
    surfaceMuted: const Color(0xFFEFECE5),
    selectedTint: selectedTint,
    primary: primary,
    primaryHover: primaryHover,
    accent: accent,
    accentText: accentText,
    accentSoft: accentSoft,
    inkPrimary: const Color(0xFF141C2B),
    inkSecondary: const Color(0xFF4A5568),
    inkMuted: const Color(0xFF64748B),
    borderSubtle: const Color(0xFFE2DDD3),
    borderStrong: primary,
    success: const Color(0xFF0F766E),
    warning: const Color(0xFFB45309),
    error: const Color(0xFFB91C1C),
    info: const Color(0xFF1D4ED8),
  );

  ThemeData toThemeData() {
    final c = toTmColors();
    final scheme = ColorScheme.fromSeed(
      seedColor: c.primary,
      primary: c.primary,
      secondary: c.accent,
      surface: c.surface,
      error: c.error,
    );

    const textTheme = TextTheme(
      displaySmall: TextStyle(
        fontSize: 26,
        height: 1.23,
        fontWeight: FontWeight.w700,
        color: Color(0xFF141C2B),
      ),
      headlineSmall: TextStyle(
        fontSize: 22,
        height: 1.27,
        fontWeight: FontWeight.w700,
        color: Color(0xFF141C2B),
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        height: 1.33,
        fontWeight: FontWeight.w600,
        color: Color(0xFF141C2B),
      ),
      titleMedium: TextStyle(
        fontSize: 15,
        height: 1.33,
        fontWeight: FontWeight.w600,
        color: Color(0xFF141C2B),
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        height: 1.43,
        fontWeight: FontWeight.w400,
        color: Color(0xFF141C2B),
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        height: 1.43,
        fontWeight: FontWeight.w600,
        color: Color(0xFF141C2B),
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        height: 1.33,
        fontWeight: FontWeight.w500,
        color: Color(0xFF4A5568),
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        height: 1.27,
        fontWeight: FontWeight.w500,
        color: Color(0xFF64748B),
      ),
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'PlusJakartaSans',
      colorScheme: scheme,
      scaffoldBackgroundColor: c.canvas,
      textTheme: textTheme,
      extensions: [c],
      appBarTheme: AppBarTheme(
        backgroundColor: c.surface,
        foregroundColor: c.inkPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: c.inkPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: TmRadius.cardAll,
          side: BorderSide(color: c.borderSubtle),
        ),
      ),
      dividerTheme: DividerThemeData(color: c.borderSubtle, thickness: 1),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        indicatorColor: c.selectedTint,
        elevation: 2,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w600
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? c.primary
                : c.inkMuted,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? c.primary
                : c.inkMuted,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: c.surface,
        indicatorColor: c.selectedTint,
        selectedIconTheme: IconThemeData(color: c.primary),
        unselectedIconTheme: IconThemeData(color: c.inkMuted),
        selectedLabelTextStyle: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: c.primary,
        ),
        unselectedLabelTextStyle: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: c.inkMuted,
        ),
      ),
    );
  }
}
