import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Latar & permukaan
  static const Color background = Color(0xFFFAF6EE);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color sand = Color(0xFFEFE8D8);
  static const Color border = Color(0xFFE6DFCC);
  static const Color outlineStrong = Color(0xFF9C9783);

  // Teks
  static const Color ink = Color(0xFF26261F);
  static const Color inkSoft = Color(0xFF626055);

  // Sage green
  static const Color sage = Color(0xFF7FA184);
  static const Color sageMid = Color(0xFF4F7A5A);
  static const Color sageDark = Color(0xFF3B5E44);
  static const Color sageSoft = Color(0xFFE2EDDF);

  // Tea & amber
  static const Color tea = Color(0xFF9A5B14);
  static const Color teaDark = Color(0xFF5E3A12);
  static const Color amber = Color(0xFFD97706);
  static const Color amberSoft = Color(0xFFFFF3D6);
  static const Color amberDark = Color(0xFF92400E);

  // Danger / peringatan
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerSoft = Color(0xFFFEE2E2);
  static const Color dangerDark = Color(0xFF991B1B);
}

OutlineInputBorder inputBorder({
  Color color = AppColors.border,
  double width = 1,
}) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide(color: color, width: width),
  );
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.sageDark,
      primary: AppColors.sageDark,
      surface: AppColors.surface,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: AppColors.ink,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.sageDark,
        foregroundColor: Colors.white,
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.tea,
      foregroundColor: Colors.white,
    ),
  );
}