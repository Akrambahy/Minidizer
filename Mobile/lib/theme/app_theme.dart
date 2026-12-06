import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Builds the ThemeData for a given UI language, swapping in the
/// Arabic-optimized fonts the same way `client/src/index.css` does for
/// `html[dir='rtl']`.
class AppTheme {
  AppTheme._();

  static ThemeData forLanguage(String languageCode) {
    final isArabic = languageCode == 'ar';

    final bodyFont = isArabic
        ? GoogleFonts.notoSansArabicTextTheme()
        : GoogleFonts.interTextTheme();
    final displayFontFamily =
        isArabic ? GoogleFonts.notoKufiArabic().fontFamily : GoogleFonts.plusJakartaSans().fontFamily;

    final base = ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.canvas,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.navy,
        primary: AppColors.navy,
        secondary: AppColors.brandOrange,
        surface: AppColors.surface,
        error: AppColors.danger,
        brightness: Brightness.light,
      ),
      textTheme: bodyFont.apply(
        bodyColor: AppColors.ink,
        displayColor: AppColors.slate700,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.beige,
        foregroundColor: AppColors.navy,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.beigeBorder),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brandOrange,
          foregroundColor: AppColors.ink,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      dividerColor: AppColors.slate100,
      fontFamily: bodyFont.bodyMedium?.fontFamily,
    );

    return base.copyWith(
      primaryTextTheme: base.textTheme.apply(fontFamily: displayFontFamily),
      textTheme: base.textTheme.copyWith(
        headlineLarge: base.textTheme.headlineLarge?.copyWith(fontFamily: displayFontFamily),
        headlineMedium: base.textTheme.headlineMedium?.copyWith(fontFamily: displayFontFamily),
        headlineSmall: base.textTheme.headlineSmall?.copyWith(fontFamily: displayFontFamily),
        titleLarge: base.textTheme.titleLarge?.copyWith(fontFamily: displayFontFamily),
        titleMedium: base.textTheme.titleMedium?.copyWith(fontFamily: displayFontFamily),
      ),
    );
  }
}
