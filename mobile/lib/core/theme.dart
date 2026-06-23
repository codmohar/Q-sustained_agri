// ============================================================
// QBCRP Mobile App - Theme & Constants
// ============================================================

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ---- Color Palette (matches web design) ----
class QColors {
  static const Color primary = Color(0xFF00D4FF);       // Quantum Cyan
  static const Color primaryDark = Color(0xFF0099CC);
  static const Color secondary = Color(0xFF7B2FBE);     // Bio Purple
  static const Color secondaryLight = Color(0xFFAB5CF6);
  static const Color accent = Color(0xFF00FF9F);        // Climate Green
  static const Color warning = Color(0xFFFFB300);       // Alert Amber
  static const Color danger = Color(0xFFFF4757);        // Risk Red
  static const Color info = Color(0xFF2196F3);          // Info Blue

  // Background
  static const Color bgDark = Color(0xFF050B18);
  static const Color bgCard = Color(0xFF0D1B2E);
  static const Color bgCardLight = Color(0xFF1A2B42);
  static const Color bgSurface = Color(0xFF112236);

  // Text
  static const Color textPrimary = Color(0xFFE8F4FD);
  static const Color textSecondary = Color(0xFF7BA3C8);
  static const Color textMuted = Color(0xFF4A6580);

  // Borders
  static const Color border = Color(0xFF1E3A5F);
  static const Color borderLight = Color(0xFF2A4A6B);

  // Gradients
  static const List<Color> gradientPrimary = [Color(0xFF00D4FF), Color(0xFF7B2FBE)];
  static const List<Color> gradientAccent  = [Color(0xFF00FF9F), Color(0xFF00D4FF)];
  static const List<Color> gradientDanger  = [Color(0xFFFF4757), Color(0xFFFFB300)];
  static const List<Color> gradientBg      = [Color(0xFF050B18), Color(0xFF0D1B2E)];

  // Risk levels
  static const Color riskLow      = Color(0xFF00FF9F);
  static const Color riskModerate = Color(0xFFFFB300);
  static const Color riskHigh     = Color(0xFFFF6B35);
  static const Color riskCritical = Color(0xFFFF4757);
}

// ---- Text Styles ----
class QTextStyles {
  static TextStyle get h1 => GoogleFonts.inter(
        fontSize: 28, fontWeight: FontWeight.w700, color: QColors.textPrimary, letterSpacing: -0.5);
  static TextStyle get h2 => GoogleFonts.inter(
        fontSize: 22, fontWeight: FontWeight.w700, color: QColors.textPrimary, letterSpacing: -0.3);
  static TextStyle get h3 => GoogleFonts.inter(
        fontSize: 18, fontWeight: FontWeight.w600, color: QColors.textPrimary);
  static TextStyle get h4 => GoogleFonts.inter(
        fontSize: 15, fontWeight: FontWeight.w600, color: QColors.textPrimary);
  static TextStyle get body => GoogleFonts.inter(
        fontSize: 14, fontWeight: FontWeight.w400, color: QColors.textPrimary);
  static TextStyle get bodySecondary => GoogleFonts.inter(
        fontSize: 14, fontWeight: FontWeight.w400, color: QColors.textSecondary);
  static TextStyle get small => GoogleFonts.inter(
        fontSize: 12, fontWeight: FontWeight.w400, color: QColors.textSecondary);
  static TextStyle get caption => GoogleFonts.inter(
        fontSize: 11, fontWeight: FontWeight.w500, color: QColors.textMuted, letterSpacing: 0.5);
  static TextStyle get button => GoogleFonts.inter(
        fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white, letterSpacing: 0.3);
  static TextStyle get label => GoogleFonts.inter(
        fontSize: 11, fontWeight: FontWeight.w600, color: QColors.textMuted,
        letterSpacing: 1.2, decoration: TextDecoration.none);
}

// ---- Spacing ----
class QSpacing {
  static const double xs  = 4.0;
  static const double sm  = 8.0;
  static const double md  = 16.0;
  static const double lg  = 24.0;
  static const double xl  = 32.0;
  static const double xxl = 48.0;
}

// ---- Border Radius ----
class QRadius {
  static const double sm  = 8.0;
  static const double md  = 12.0;
  static const double lg  = 16.0;
  static const double xl  = 24.0;
  static const double full = 100.0;
  static BorderRadius get sm_  => BorderRadius.circular(sm);
  static BorderRadius get md_  => BorderRadius.circular(md);
  static BorderRadius get lg_  => BorderRadius.circular(lg);
  static BorderRadius get xl_  => BorderRadius.circular(xl);
  static BorderRadius get full_=> BorderRadius.circular(full);
}

// ---- App Theme ----
ThemeData buildQTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.dark(
      primary: QColors.primary,
      secondary: QColors.secondary,
      surface: QColors.bgCard,
      error: QColors.danger,
    ),
    scaffoldBackgroundColor: QColors.bgDark,
    appBarTheme: AppBarTheme(
      backgroundColor: QColors.bgCard,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: QTextStyles.h3,
      iconTheme: const IconThemeData(color: QColors.textPrimary),
    ),
    cardTheme: CardThemeData(
      color: QColors.bgCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: QRadius.lg_,
        side: const BorderSide(color: QColors.border, width: 1),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: QColors.bgCardLight,
      border: OutlineInputBorder(
        borderRadius: QRadius.md_,
        borderSide: const BorderSide(color: QColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: QRadius.md_,
        borderSide: const BorderSide(color: QColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: QRadius.md_,
        borderSide: const BorderSide(color: QColors.primary, width: 1.5),
      ),
      labelStyle: QTextStyles.bodySecondary,
      hintStyle: QTextStyles.bodySecondary,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: QColors.primary,
        foregroundColor: QColors.bgDark,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
        shape: RoundedRectangleBorder(borderRadius: QRadius.md_),
        textStyle: QTextStyles.button,
      ),
    ),
    textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
  );
}
