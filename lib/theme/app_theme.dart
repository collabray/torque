import 'package:flutter/material.dart';

class AppColors {
  // Light mode colors
  static const Color lightBg = Color(0xFFEEF0ED);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurface2 = Color(0xFFF5F6F3);
  static const Color lightInk = Color(0xFF15201C);
  static const Color lightMuted = Color(0xFF56635B);
  static const Color lightLine = Color(0xFFD9DDD6);
  static const Color lightLine2 = Color(0xFFC3CAC1);

  static const Color lightAccent = Color(0xFFC2410C);
  static const Color lightAccentSoft = Color(0xFFFCE5D8);

  static const Color lightRed = Color(0xFFB42318);
  static const Color lightRedSoft = Color(0xFFFDE4E1);

  static const Color lightAmber = Color(0xFF8A5208);
  static const Color lightAmberSoft = Color(0xFFFBEBC8);

  static const Color lightGreen = Color(0xFF1B6B3A);
  static const Color lightGreenSoft = Color(0xFFDCF2E3);

  static const Color lightBlue = Color(0xFF1D4F91);
  static const Color lightBlueSoft = Color(0xFFDCE8F8);

  static const Color lightGrey = Color(0xFF46534B);
  static const Color lightGreySoft = Color(0xFFE4E8E2);

  // Dark mode colors
  static const Color darkBg = Color(0xFF0E1311);
  static const Color darkSurface = Color(0xFF161D1A);
  static const Color darkSurface2 = Color(0xFF1C2420);
  static const Color darkInk = Color(0xFFE7ECE8);
  static const Color darkMuted = Color(0xFF9AA8A0);
  static const Color darkLine = Color(0xFF26312C);
  static const Color darkLine2 = Color(0xFF34413B);

  static const Color darkAccent = Color(0xFFFF8F5E);
  static const Color darkAccentSoft = Color(0xFF3A2218);

  static const Color darkRed = Color(0xFFFF9088);
  static const Color darkRedSoft = Color(0xFF3C1B19);

  static const Color darkAmber = Color(0xFFF2BC55);
  static const Color darkAmberSoft = Color(0xFF3A2D12);

  static const Color darkGreen = Color(0xFF74D69E);
  static const Color darkGreenSoft = Color(0xFF15301F);

  static const Color darkBlue = Color(0xFF93BDF4);
  static const Color darkBlueSoft = Color(0xFF17283F);

  static const Color darkGrey = Color(0xFFB3C0B8);
  static const Color darkGreySoft = Color(0xFF222B27);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.lightBg,
      colorScheme: const ColorScheme.light(
        primary: AppColors.lightAccent,
        onPrimary: Colors.white,
        secondary: AppColors.lightMuted,
        surface: AppColors.lightSurface,
        onSurface: AppColors.lightInk,
        error: AppColors.lightRed,
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: AppColors.lightLine, width: 1),
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.lightBg,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.lightInk,
        elevation: 0,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.lightLine,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lightSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.lightLine2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.lightLine2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.lightAccent, width: 2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.lightAccent,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.lightInk,
          backgroundColor: AppColors.lightSurface,
          side: const BorderSide(color: AppColors.lightLine2),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.darkBg,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.darkAccent,
        onPrimary: Color(0xFF1A0E08),
        secondary: AppColors.darkMuted,
        surface: AppColors.darkSurface,
        onSurface: AppColors.darkInk,
        error: AppColors.darkRed,
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: AppColors.darkLine, width: 1),
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.darkBg,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.darkInk,
        elevation: 0,
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.darkLine,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurface2,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.darkLine2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.darkLine2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.darkAccent, width: 2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.darkAccent,
          foregroundColor: const Color(0xFF1A0E08),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.darkInk,
          backgroundColor: AppColors.darkSurface,
          side: const BorderSide(color: AppColors.darkLine2),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
      ),
    );
  }
}
