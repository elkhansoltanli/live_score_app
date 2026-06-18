import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: AppColors.primary,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.surface,
        error: AppColors.error,
        onSurface: AppColors.onSurface,
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.archivoNarrow(
          fontSize: 48,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.96, // -0.02em
          color: AppColors.onSurface,
          height: 1.1,
        ),
        displayMedium: GoogleFonts.archivoNarrow(
          fontSize: 32,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.32, // -0.01em
          color: AppColors.onSurface,
          height: 1.2,
        ),
        displaySmall: GoogleFonts.archivoNarrow(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: AppColors.onSurface,
          height: 1.2,
        ),
        headlineMedium: GoogleFonts.archivoNarrow(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: AppColors.onSurface,
          height: 1.2,
        ),
        headlineSmall: GoogleFonts.archivoNarrow(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.onSurface,
          height: 1.2,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: 18,
          fontWeight: FontWeight.w400,
          color: AppColors.onSurface,
          height: 1.6,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: AppColors.onSurface,
          height: 1.5,
        ),
        bodySmall: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.onSurface,
          height: 1.5,
        ),
        labelLarge: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6, // 0.05em
          color: AppColors.onSurface,
          height: 1.0,
        ),
        labelMedium: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.onSurface,
          height: 1.0,
        ),
      ),
      dividerColor: AppColors.dividerColor,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background.withValues(alpha: 0.8),
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.secondary),
        titleTextStyle: GoogleFonts.archivoNarrow(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: AppColors.secondary,
          letterSpacing: -0.5,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.transparent, // We will use custom bottom nav
        selectedItemColor: AppColors.secondary,
        unselectedItemColor: AppColors.onSurfaceVariant,
      ),
    );
  }
}
