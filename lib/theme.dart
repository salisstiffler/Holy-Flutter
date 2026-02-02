import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum AppThemeMode { light, dark, sepia }

class AppTheme {
  // Light
  static const Color lightPrimary = Color(0xFF6366F1);
  static const Color lightBg = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF1F2937);
  static const Color lightCard = Color(0xFFF9FAFB);
  static const Color lightBorder = Color(0xFFE5E7EB);

  // Dark
  static const Color darkPrimary = Color(0xFF818CF8);
  static const Color darkBg = Color(0xFF111827);
  static const Color darkText = Color(0xFFF9FAFB);
  static const Color darkCard = Color(0xFF1F2937);
  static const Color darkBorder = Color(0xFF374151);

  // Sepia
  static const Color sepiaPrimary = Color(0xFF795548);
  static const Color sepiaBg = Color(0xFFF4ECD8);
  static const Color sepiaText = Color(0xFF5D4037);
  static const Color sepiaCard = Color(0xFFEADDCA);
  static const Color sepiaBorder = Color(0xFFD7CCC8);

  static ThemeData getTheme(AppThemeMode mode) {
    Color primary, bg, text, card, border;
    Brightness brightness;

    switch (mode) {
      case AppThemeMode.light:
        primary = lightPrimary;
        bg = lightBg;
        text = lightText;
        card = lightCard;
        border = lightBorder;
        brightness = Brightness.light;
        break;
      case AppThemeMode.dark:
        primary = darkPrimary;
        bg = darkBg;
        text = darkText;
        card = darkCard;
        border = darkBorder;
        brightness = Brightness.dark;
        break;
      case AppThemeMode.sepia:
        primary = sepiaPrimary;
        bg = sepiaBg;
        text = sepiaText;
        card = sepiaCard;
        border = sepiaBorder;
        brightness = Brightness.light;
        break;
    }

    return ThemeData(
      brightness: brightness,
      primaryColor: primary,
      scaffoldBackgroundColor: bg,
      cardColor: card,
      dividerColor: border,
      textTheme: GoogleFonts.interTextTheme().apply(
        bodyColor: text,
        displayColor: text,
      ),
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        brightness: brightness,
        primary: primary,
        surface: bg,
        onSurface: text,
        secondary: primary, // Simplified
      ),
      useMaterial3: true,
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: bg,
        selectedItemColor: primary,
        unselectedItemColor: text.withOpacity(0.6),
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        showSelectedLabels: true,
        showUnselectedLabels: true,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg.withOpacity(0.8),
        foregroundColor: text,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}
