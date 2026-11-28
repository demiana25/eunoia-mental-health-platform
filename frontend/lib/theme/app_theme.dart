import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();

  static bool darkMode = false;

  static Color get background =>
      darkMode ? const Color(0xFF211C30) : const Color(0xFFF2EEF9);
  static Color get rail =>
      darkMode ? const Color(0xFF282239) : const Color(0xFFE8E0F2);
  static Color get surface =>
      darkMode ? const Color(0xFF302943) : const Color(0xFFFBF9FF);
  static Color get surface2 =>
      darkMode ? const Color(0xFF403653) : const Color(0xFFE8E0F2);
  static Color get sand =>
      darkMode ? const Color(0xFF514565) : const Color(0xFFE7E1F1);
  static Color get border =>
      darkMode ? const Color(0xFF504565) : const Color(0xFFE3DCEF);
  static Color get gold =>
      darkMode ? const Color(0xFFC0ADDF) : const Color(0xFF75658F);
  static Color get goldDark =>
      darkMode ? const Color(0xFFA994C7) : const Color(0xFF65547F);
  static Color get cream =>
      darkMode ? const Color(0xFFF5F0FF) : const Color(0xFF352F46);
  static Color get muted =>
      darkMode ? const Color(0xFFBEB2D1) : const Color(0xFF837B98);
  static Color get coral =>
      darkMode ? const Color(0xFFB9A7D6) : const Color(0xFF8D7AAA);
  static const forest = Color(0xFF75658F);
  static const forestDark = Color(0xFF514565);
}

class AppTheme {
  static ThemeData get current {
    final brightness = AppColors.darkMode ? Brightness.dark : Brightness.light;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.forest,
        brightness: brightness,
        primary: AppColors.gold,
        onPrimary: Colors.white,
        surface: AppColors.surface,
        onSurface: AppColors.cream,
        outline: AppColors.border,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.gold,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: TextStyle(color: AppColors.muted),
        labelStyle: TextStyle(color: AppColors.gold),
        filled: true,
        fillColor: AppColors.rail,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: AppColors.border),
        ),
      ),
      textTheme: GoogleFonts.amiriTextTheme(
              ThemeData(brightness: brightness).textTheme)
          .apply(bodyColor: AppColors.cream, displayColor: AppColors.cream),
      fontFamily: GoogleFonts.amiri().fontFamily,
    );
  }
}
