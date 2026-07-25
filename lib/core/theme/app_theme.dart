import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: AppColors.tealPrimary,
      scaffoldBackgroundColor: AppColors.lightBg,
      cardColor: AppColors.lightCard,
      dividerColor: AppColors.lightBorder,
      fontFamily: GoogleFonts.outfit().fontFamily,
      
      // Text styling hierarchy using Google Fonts
      textTheme: TextTheme(
        displayLarge: GoogleFonts.playfairDisplay(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: AppColors.lightTextPrimary,
          letterSpacing: -0.5,
        ),
        headlineMedium: GoogleFonts.playfairDisplay(
          fontSize: 26,
          fontWeight: FontWeight.bold,
          color: AppColors.lightTextPrimary,
          letterSpacing: 0.2,
        ),
        titleLarge: GoogleFonts.outfit(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.lightTextPrimary,
          letterSpacing: -0.3,
        ),
        titleMedium: GoogleFonts.outfit(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.lightTextPrimary,
        ),
        bodyLarge: GoogleFonts.outfit(
          fontSize: 15,
          color: AppColors.lightTextSecondary,
          height: 1.6,
        ),
        bodyMedium: GoogleFonts.outfit(
          fontSize: 13,
          color: AppColors.lightTextMuted,
          height: 1.5,
        ),
        labelLarge: GoogleFonts.outfit(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: AppColors.tealPrimary,
          letterSpacing: 0.8,
        ),
      ),

      // Card Design System
      cardTheme: CardThemeData(
        color: AppColors.lightCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.lightBorder, width: 1.2),
        ),
        clipBehavior: Clip.antiAlias,
      ),

      // Scrollbar theme customized for desktop
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.all(AppColors.tealPrimary.withValues(alpha: 0.2)),
        trackColor: WidgetStateProperty.all(AppColors.lightBg.withValues(alpha: 0.5)),
        thickness: WidgetStateProperty.all(8.0),
        radius: const Radius.circular(8),
        thumbVisibility: WidgetStateProperty.all(true),
        interactive: true,
      ),

      // Custom button theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: AppColors.tealPrimary,
          foregroundColor: AppColors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: GoogleFonts.outfit(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: AppColors.tealPrimary,
      scaffoldBackgroundColor: AppColors.background,
      cardColor: AppColors.slateMedium,
      dividerColor: AppColors.slateLight,
      fontFamily: GoogleFonts.outfit().fontFamily,
      
      // Text styling hierarchy using Google Fonts
      textTheme: TextTheme(
        displayLarge: GoogleFonts.playfairDisplay(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: AppColors.white,
          letterSpacing: -0.5,
        ),
        headlineMedium: GoogleFonts.playfairDisplay(
          fontSize: 26,
          fontWeight: FontWeight.bold,
          color: AppColors.white,
          letterSpacing: 0.2,
        ),
        titleLarge: GoogleFonts.outfit(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.white,
          letterSpacing: -0.3,
        ),
        titleMedium: GoogleFonts.outfit(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.white,
        ),
        bodyLarge: GoogleFonts.outfit(
          fontSize: 15,
          color: const Color(0xFFE5E5E5), // Slate 200 equivalent
          height: 1.6,
        ),
        bodyMedium: GoogleFonts.outfit(
          fontSize: 13,
          color: const Color(0xFFA3A3A3), // Neutral grey
          height: 1.5,
        ),
        labelLarge: GoogleFonts.outfit(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: AppColors.tealPrimary,
          letterSpacing: 0.8,
        ),
      ),

      // Card Design System
      cardTheme: CardThemeData(
        color: AppColors.slateMedium,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: AppColors.slateLight, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
      ),

      // Scrollbar theme customized for desktop
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.all(AppColors.tealPrimary.withValues(alpha: 0.3)),
        trackColor: WidgetStateProperty.all(const Color(0xFF141414).withValues(alpha: 0.5)),
        thickness: WidgetStateProperty.all(8.0),
        radius: const Radius.circular(8),
        thumbVisibility: WidgetStateProperty.all(true),
        interactive: true,
      ),

      // Custom button theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: AppColors.tealPrimary,
          foregroundColor: AppColors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: GoogleFonts.outfit(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}
