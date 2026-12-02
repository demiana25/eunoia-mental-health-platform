import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// نفس أسماء الألوان القديمة (gold = اللون الأساسي، coral = لون التمييز)
/// علشان باقي الشاشات تشتغل من غير أي تعديل.
class AppColors {
  AppColors._();

  static bool darkMode = false;

  // ---------- الخلفيات ----------
<<<<<<< Updated upstream
  static Color get background =>
=======



static Color get background =>
>>>>>>> Stashed changes
      darkMode ? const Color(0xFF1C1A2A) : const Color(0xFFF7F2F8);
  static Color get rail =>
      darkMode ? const Color(0xFF242134) : const Color(0xFFEFE7F3);
  static Color get surface =>
      darkMode ? const Color(0xFF2B2840) : const Color(0xFFFFFBFD);
  static Color get surface2 =>
      darkMode ? const Color(0xFF39344F) : const Color(0xFFEFE6F5);
  static Color get sand =>
<<<<<<< Updated upstream
      darkMode ? const Color(0xFF453F5E) : const Color(0xFFF0E6EC);
  static Color get border =>
      darkMode ? const Color(0xFF433D5C) : const Color(0xFFE6DCEB);

=======
      darkMode ? const Color(0xFF453F5E) : const Color.fromARGB(255, 181, 159, 172);
  static Color get border =>
      darkMode ? const Color(0xFF433D5C) : const Color.fromARGB(255, 181, 156, 194);
>>>>>>> Stashed changes
  // ---------- الأساسي والنصوص ----------
  /// اللون الأساسي (بنفسجي هادي). تباينه مع الخلفية 5:1 تقريبًا.
  static Color get gold =>
      darkMode ? const Color(0xFFCDBCEA) : const Color(0xFF6F5F96);
  static Color get goldDark =>
      darkMode ? const Color(0xFFB5A1D8) : const Color(0xFF5C4D80);

  /// لون النص على الأزرار الأساسية (غامق في الداكن، أبيض في الفاتح).
<<<<<<< Updated upstream
  static Color get onGold =>
      darkMode ? const Color(0xFF241F36) : Colors.white;
=======
  static Color get onGold => darkMode ? const Color(0xFF241F36) : Colors.white;
>>>>>>> Stashed changes

  /// لون النص الرئيسي.
  static Color get cream =>
      darkMode ? const Color(0xFFF4F0FB) : const Color(0xFF2E2840);

  /// النص الفرعي. اتغمّق شوية علشان يتقري بسهولة (تباين 5.5:1).
  static Color get muted =>
      darkMode ? const Color(0xFFC4BAD8) : const Color(0xFF655E7A);

  /// لون التمييز الدافي (للعناوين الصغيرة وكلمات الإبراز).
  static Color get coral =>
      darkMode ? const Color(0xFFE0B3A3) : const Color(0xFF9A5B4A);

  static const forest = Color(0xFF6F5F96);
  static const forestDark = Color(0xFF4A3F66);

  // ---------- ألوان المزاج ----------
  /// ألوان باستيل هادية. مفيش أحمر صارخ، لأن اللون لوحده مش بيشرح الإحساس
  /// (الوجه والاسم بيشرحوه).
  static Color moodColor(String? label) {
    switch (label) {
      case 'مبسوط':
        return darkMode ? const Color(0xFFE8C77A) : const Color(0xFFF3C969);
      case 'رايق':
        return darkMode ? const Color(0xFF8FCDB8) : const Color(0xFF8FD0B9);
      case 'متوازن':
        return darkMode ? const Color(0xFF9DB8E0) : const Color(0xFF9FBDE6);
      case 'قلقان':
        return darkMode ? const Color(0xFFE5AE93) : const Color(0xFFF0B79C);
      case 'مضغوط':
        return darkMode ? const Color(0xFFD99CB0) : const Color(0xFFE3A3B5);
      default:
        return gold;
    }
  }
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
        onPrimary: AppColors.onGold,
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
      // Tajawal أوضح من Amiri في النصوص الصغيرة على الشاشة.
      // لو عايزة ترجعي لـ Amiri: GoogleFonts.amiriTextTheme + GoogleFonts.amiri()
      textTheme: GoogleFonts.tajawalTextTheme(
              ThemeData(brightness: brightness).textTheme)
          .apply(bodyColor: AppColors.cream, displayColor: AppColors.cream),
      fontFamily: GoogleFonts.tajawal().fontFamily,
    );
  }
}