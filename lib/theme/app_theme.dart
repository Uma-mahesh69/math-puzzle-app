import 'package:flutter/material.dart';
import 'package:mathgrid_engine/mathgrid_engine.dart';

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
    required this.logicInk,
    required this.logicFill,
    required this.speedInk,
    required this.speedFill,
    required this.patternInk,
    required this.patternFill,
    required this.memoryInk,
    required this.memoryFill,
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

  final Color logicInk;
  final Color logicFill;
  final Color speedInk;
  final Color speedFill;
  final Color patternInk;
  final Color patternFill;
  final Color memoryInk;
  final Color memoryFill;

  (Color ink, Color fill) pillarPalette(SkillPillar pillar) {
    switch (pillar) {
      case SkillPillar.logic:
        return (logicInk, logicFill);
      case SkillPillar.speed:
        return (speedInk, speedFill);
      case SkillPillar.patterns:
        return (patternInk, patternFill);
      case SkillPillar.memory:
        return (memoryInk, memoryFill);
    }
  }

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
    logicInk: Color(0xFF0F766E),
    logicFill: Color(0xFFE6F4F1),
    speedInk: Color(0xFFB45309),
    speedFill: Color(0xFFFEF3C7),
    patternInk: Color(0xFF4338CA),
    patternFill: Color(0xFFEEF2FF),
    memoryInk: Color(0xFF0369A1),
    memoryFill: Color(0xFFE0F2FE),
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
    logicInk: Color(0xFF2DD4BF),
    logicFill: Color(0xFF134E4A),
    speedInk: Color(0xFFFCD34D),
    speedFill: Color(0xFF451A03),
    patternInk: Color(0xFFA5B4FC),
    patternFill: Color(0xFF1E1B4B),
    memoryInk: Color(0xFF7DD3FC),
    memoryFill: Color(0xFF0C4A6E),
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
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        indicatorColor: c.accentSoft,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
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
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.surface,
        indicatorColor: c.accentSoft,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
