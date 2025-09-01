import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Cartier-Inspired Color Palette
  static const lividBrown = Color(0xFF582C3D);    // Deep wine/burgundy
  static const cadillac = Color(0xFFA54A69);      // Rose gold/pink
  static const goldenGrass = Color(0xFFE1A22D);   // Rich gold
  static const ronchi = Color(0xFFF1C84B);        // Light gold
  static const buccaneer = Color(0xFF6D3B3B);     // Dark brown
  
  // Additional supporting colors
  static const cream = Color(0xFFFAF7F2);         // Warm white
  static const champagne = Color(0xFFF7E7CE);     // Light champagne
  static const darkWine = Color(0xFF3D1A24);      // Very dark wine
  static const softGold = Color(0xFFF5E6A8);      // Very light gold

  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: cadillac,
        primary: cadillac,
        secondary: goldenGrass,
        tertiary: ronchi,
        surface: cream,
        onPrimary: Colors.white,
        onSecondary: darkWine,
        onSurface: lividBrown,
      ),
      scaffoldBackgroundColor: cream,
      textTheme: GoogleFonts.playfairDisplayTextTheme(base.textTheme).copyWith(
        headlineLarge: GoogleFonts.playfairDisplay(
          color: lividBrown,
          fontWeight: FontWeight.w700,
          fontSize: 32,
        ),
        headlineMedium: GoogleFonts.playfairDisplay(
          color: lividBrown,
          fontWeight: FontWeight.w600,
          fontSize: 28,
        ),
        titleLarge: GoogleFonts.playfairDisplay(
          color: lividBrown,
          fontWeight: FontWeight.w600,
          fontSize: 22,
        ),
        titleMedium: GoogleFonts.poppins(
          color: lividBrown,
          fontWeight: FontWeight.w500,
          fontSize: 16,
        ),
        bodyLarge: GoogleFonts.poppins(
          color: buccaneer,
          fontSize: 16,
        ),
        bodyMedium: GoogleFonts.poppins(
          color: buccaneer,
          fontSize: 14,
        ),
        labelLarge: GoogleFonts.poppins(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: cream,
        foregroundColor: lividBrown,
        titleTextStyle: GoogleFonts.playfairDisplay(
          color: lividBrown,
          fontWeight: FontWeight.w600,
          fontSize: 20,
        ),
        iconTheme: const IconThemeData(color: lividBrown),
      ),
      cardTheme: CardThemeData(
        elevation: 8,
        shadowColor: lividBrown.withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        color: Colors.white,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: cadillac,
          foregroundColor: Colors.white,
          elevation: 4,
          shadowColor: cadillac.withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          textStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: cadillac,
          side: const BorderSide(color: cadillac, width: 2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          textStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: goldenGrass,
          textStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: champagne, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: champagne, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: cadillac, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.red, width: 1),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        hintStyle: GoogleFonts.poppins(
          color: buccaneer.withValues(alpha: 0.6),
          fontSize: 14,
        ),
        labelStyle: GoogleFonts.poppins(
          color: buccaneer,
          fontSize: 14,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: goldenGrass,
        foregroundColor: Colors.white,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: cadillac,
        unselectedItemColor: buccaneer.withValues(alpha: 0.6),
        elevation: 8,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: GoogleFonts.poppins(
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        unselectedLabelStyle: GoogleFonts.poppins(
          fontWeight: FontWeight.w400,
          fontSize: 12,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: champagne,
        selectedColor: cadillac,
        labelStyle: GoogleFonts.poppins(
          color: lividBrown,
          fontSize: 12,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      dividerTheme: const DividerThemeData(
        color: champagne,
        thickness: 1,
        space: 24,
      ),
    );
  }

  // Gradient definitions for enhanced UI
  static const primaryGradient = LinearGradient(
    colors: [cadillac, lividBrown],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const goldGradient = LinearGradient(
    colors: [goldenGrass, ronchi],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const backgroundGradient = LinearGradient(
    colors: [cream, champagne],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
