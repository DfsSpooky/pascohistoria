import 'package:flutter/material.dart';

class AppColors {
  // Prevent instantiation
  AppColors._();

  // Premium Light Theme Palette
  static const Color lightBg = Color(0xFFF9F9FB);         // Soft light background
  static const Color lightCard = Color(0xFFFFFFFF);       // Clean white for cards & sidebar
  static const Color lightBorder = Color(0xFFE5E7EB);     // Slate 200 for thin borders
  static const Color lightTextPrimary = Color(0xFF0F172A); // Deep slate for titles
  static const Color lightTextSecondary = Color(0xFF4B5563); // Muted dark for descriptions
  static const Color lightTextMuted = Color(0xFF9CA3AF);  // Light grey for metadata

  // Netflix-style Deep Dark Palette
  static const Color slateDark = Color(0xFF141414);      // Pure Netflix Black background
  static const Color slateMedium = Color(0xFF181818);    // Coal black for cards & sidebar
  static const Color slateLight = Color(0xFF2F2F2F);     // Dark charcoal for borders
  static const Color background = Color(0xFF141414);     // Page background (Pure Black)
  
  // Brand Crimson Primary Color (premium ruby red accent)
  static const Color tealPrimary = Color(0xFFE50914);    // Crimson Red
  static const Color tealMedium = Color(0xFFB81D24);     // Muted red
  static const Color tealLight = Color(0xFFF5F5F1);      // Soft white for dark text
  static const Color tealDark = Color(0xFF800C12);       // Dark blood red

  // Highlights/Details
  static const Color goldAccent = Color(0xFFE50914);     // Accent Red
  static const Color goldBright = Color(0xFFF59E0B);     // Amber Gold
  static const Color goldLight = Color(0xFFFEF3C7);      // Gold detail
  
  // Basic colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color textPrimary = Color(0xFFFFFFFF);    // White text
  static const Color textSecondary = Color(0xFFA3A3A3);  // Muted grey for descriptions
  static const Color textLight = Color(0xFF737373);      // Darker grey for metadata

  // Gradients
  static const Gradient sidebarGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFFFFFFF), // Pure White top
      Color(0xFFF9F9FB), // Soft Light grey bottom
    ],
  );

  static const Gradient darkSidebarGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF000000), // Pure Black top
      Color(0xFF141414), // Netflix Slate bottom
    ],
  );

  static const Gradient cardOverlayGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Colors.transparent,
      Color(0xE6000000), // Rich black fade
    ],
  );

  static const Gradient accentButtonGradient = LinearGradient(
    colors: [
      Color(0xFFE50914),
      Color(0xFFB81D24),
    ],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}
