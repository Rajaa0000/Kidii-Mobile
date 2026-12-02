import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';

abstract final class AppTheme {
  static TextStyle _heading(bool ar, double size) => ar
      ? GoogleFonts.tajawal(fontSize: size, fontWeight: FontWeight.w700, color: AppColors.ink)
      : GoogleFonts.fredoka(fontSize: size, fontWeight: FontWeight.w600, color: AppColors.ink);

  /// Fredoka + Nunito for French, Tajawal for Arabic.
  static ThemeData light(Locale locale) {
    final ar = locale.languageCode == 'ar';
    final base = (ar ? GoogleFonts.tajawalTextTheme() : GoogleFonts.nunitoTextTheme()).apply(
      bodyColor: AppColors.ink,
      displayColor: AppColors.ink,
    );
    final text = base.copyWith(
      headlineLarge: _heading(ar, 30),
      headlineMedium: _heading(ar, 24),
      titleLarge: _heading(ar, 20),
      titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    );
    final pill = RoundedRectangleBorder(borderRadius: BorderRadius.circular(28));
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.sage, primary: AppColors.sage, surface: Colors.white),
      scaffoldBackgroundColor: AppColors.cream,
      textTheme: text,
      appBarTheme: AppBarTheme(backgroundColor: AppColors.cream, elevation: 0, scrolledUnderElevation: 0, titleTextStyle: _heading(ar, 20)),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(56), shape: pill, elevation: 0,
          backgroundColor: AppColors.sage, foregroundColor: Colors.white,
          textStyle: text.titleMedium?.copyWith(fontSize: 17),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(56), shape: pill,
          side: const BorderSide(color: AppColors.sage, width: 2), foregroundColor: AppColors.ink,
          textStyle: text.titleMedium?.copyWith(fontSize: 17),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true, fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.line, width: 1.5)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.line, width: 1.5)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.sage, width: 2)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppColors.red, width: 1.5)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68, backgroundColor: Colors.white, indicatorColor: AppColors.sageSoft,
        labelTextStyle: WidgetStatePropertyAll(text.labelSmall?.copyWith(fontWeight: FontWeight.w700)),
      ),
    );
  }
}
