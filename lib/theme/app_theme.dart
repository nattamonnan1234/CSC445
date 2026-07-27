import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Clean Warm Nude & Soft Cream Palette
class AppColors {
  // Backgrounds
  static const Color background = Color(0xFFFDFBF7);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceWarm = Color(0xFFFAF5EF);
  static const Color cardBackground = Color(0xFFFFFDF9);
  
  // Primary Nude Tones
  static const Color nudeLight = Color(0xFFF5EBE1);
  static const Color nudeMedium = Color(0xFFE8D8C8);
  static const Color nudeDark = Color(0xFFD4C2B0);
  
  // Warm Accent Tones (Terracotta / Warm Copper)
  static const Color accent = Color(0xFFC87D55);
  static const Color accentLight = Color(0xFFF7E9E1);
  static const Color accentHover = Color(0xFFB56C45);
  
  // Secondary Accent (Soft Sage Green for Verified / Success)
  static const Color success = Color(0xFF6B8E78);
  static const Color successLight = Color(0xFFEAF2EB);
  
  // Web3 / Blockchain Accent (Soft Warm Gold / Amber)
  static const Color blockchain = Color(0xFFD4A359);
  static const Color blockchainLight = Color(0xFFFFF8EA);

  // Text Colors
  static const Color textPrimary = Color(0xFF2C1D11);
  static const Color textSecondary = Color(0xFF6E5D4F);
  static const Color textMuted = Color(0xFF9C8C7E);
  static const Color textLight = Color(0xFFFFFFFF);

  // Borders & Dividers
  static const Color border = Color(0xFFEAE0D5);
  static const Color borderFocus = Color(0xFFC87D55);

  // Shadows
  static const BoxShadow softShadow = BoxShadow(
    color: Color(0x0A4A3728),
    blurRadius: 16,
    offset: Offset(0, 4),
  );
  
  static const BoxShadow cardShadow = BoxShadow(
    color: Color(0x123A2A1E),
    blurRadius: 20,
    offset: Offset(0, 6),
  );
}

class AppTheme {
  static ThemeData get nudeCreamTheme {
    final baseTextTheme = GoogleFonts.kanitTextTheme();

    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.accent,
        onPrimary: AppColors.textLight,
        secondary: AppColors.nudeMedium,
        onSecondary: AppColors.textPrimary,
        surface: AppColors.surface,
        onSurface: AppColors.textPrimary,
        error: Color(0xFFD9534F),
      ),
      textTheme: baseTextTheme.copyWith(
        displayLarge: GoogleFonts.kanit(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: AppColors.textPrimary,
        ),
        titleLarge: GoogleFonts.kanit(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        titleMedium: GoogleFonts.kanit(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        bodyLarge: GoogleFonts.kanit(
          fontSize: 16,
          fontWeight: FontWeight.normal,
          color: AppColors.textPrimary,
        ),
        bodyMedium: GoogleFonts.kanit(
          fontSize: 14,
          fontWeight: FontWeight.normal,
          color: AppColors.textSecondary,
        ),
        labelLarge: GoogleFonts.kanit(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        titleTextStyle: GoogleFonts.kanit(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.cardBackground,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceWarm,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        hintStyle: GoogleFonts.kanit(color: AppColors.textMuted, fontSize: 14),
        labelStyle: GoogleFonts.kanit(color: AppColors.textSecondary, fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.textLight,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.kanit(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.accent,
          side: const BorderSide(color: AppColors.accent, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.kanit(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.nudeLight,
        selectedColor: AppColors.accent,
        secondarySelectedColor: AppColors.accent,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        labelStyle: GoogleFonts.kanit(color: AppColors.textPrimary),
        secondaryLabelStyle: GoogleFonts.kanit(color: AppColors.textLight),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
          side: BorderSide.none,
        ),
      ),
    );
  }
}
