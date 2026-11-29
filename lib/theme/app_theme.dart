import 'package:flutter/material.dart';

class AppColors {
  const AppColors({
    required this.background,
    required this.surface,
    required this.givenTile,
    required this.primaryInk,
    required this.secondaryInk,
    required this.accent,
    required this.accentSoft,
    required this.hintFill,
    required this.hintInk,
    required this.errorFill,
    required this.errorInk,
    required this.operatorFill,
    required this.operatorInk,
    required this.border,
  });

  final Color background;
  final Color surface;
  final Color givenTile;
  final Color primaryInk;
  final Color secondaryInk;
  final Color accent;
  final Color accentSoft;
  final Color hintFill;
  final Color hintInk;
  final Color errorFill;
  final Color errorInk;
  final Color operatorFill;
  final Color operatorInk;
  final Color border;

  static const light = AppColors(
    background: Color(0xFFF7F6F2),
    surface: Color(0xFFFFFFFF),
    givenTile: Color(0xFFE9ECEF),
    primaryInk: Color(0xFF141B24),
    secondaryInk: Color(0xFF52606D),
    accent: Color(0xFF0F766E),
    accentSoft: Color(0xFFE6F4F1),
    hintFill: Color(0xFFFEF3C7),
    hintInk: Color(0xFFB45309),
    errorFill: Color(0xFFFEE2E2),
    errorInk: Color(0xFFB91C1C),
    operatorFill: Color(0xFFE2E8F0),
    operatorInk: Color(0xFF1E293B),
    border: Color(0xFFCBD5E1),
  );

  static const dark = AppColors(
    background: Color(0xFF0F172A),
    surface: Color(0xFF1E293B),
    givenTile: Color(0xFF334155),
    primaryInk: Color(0xFFF8FAFC),
    secondaryInk: Color(0xFF94A3B8),
    accent: Color(0xFF2DD4BF),
    accentSoft: Color(0xFF134E4A),
    hintFill: Color(0xFF451A03),
    hintInk: Color(0xFFFCD34D),
    errorFill: Color(0xFF450A0A),
    errorInk: Color(0xFFFCA5A5),
    operatorFill: Color(0xFF334155),
    operatorInk: Color(0xFFE2E8F0),
    border: Color(0xFF475569),
  );

  static AppColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

class AppTheme {
  const AppTheme._();

  static ThemeData lightTheme() {
    const c = AppColors.light;
    final scheme = ColorScheme.light(
      primary: c.accent,
      onPrimary: Colors.white,
      secondary: c.hintInk,
      surface: c.surface,
      onSurface: c.primaryInk,
      error: c.errorInk,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.background,
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: c.border.withValues(alpha: 0.7)),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        foregroundColor: c.primaryInk,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
    );
  }

  static ThemeData darkTheme() {
    const c = AppColors.dark;
    final scheme = ColorScheme.dark(
      primary: c.accent,
      onPrimary: const Color(0xFF042F2E),
      secondary: c.hintInk,
      surface: c.surface,
      onSurface: c.primaryInk,
      error: c.errorInk,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.background,
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: c.border.withValues(alpha: 0.7)),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.background,
        foregroundColor: c.primaryInk,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
    );
  }
}
