import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AdminTheme {
  // Cartier-Inspired Color Palette
  static const lividBrown = Color(0xFF582C3D);    // Deep wine/burgundy
  static const cadillac = Color(0xFFA54A69);      // Rose gold/pink
  static const goldenGrass = Color(0xFFE1A22D);   // Rich gold
  static const ronchi = Color(0xFFF1C84B);        // Light gold
  static const buccaneer = Color(0xFF6D3B3B);     // Dark brown
  
  // Additional supporting colors for web
  static const cream = Color(0xFFFAF7F2);         // Warm white
  static const champagne = Color(0xFFF7E7CE);     // Light champagne
  static const darkWine = Color(0xFF3D1A24);      // Very dark wine
  static const softGold = Color(0xFFF5E6A8);      // Very light gold
  static const pearl = Color(0xFFF8F6F0);         // Pearl white

  static ThemeData webLight() {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: cadillac,
        primary: cadillac,
        secondary: goldenGrass,
        tertiary: ronchi,
        surface: pearl,
        onPrimary: Colors.white,
        onSecondary: darkWine,
        onSurface: lividBrown,
      ),
      scaffoldBackgroundColor: pearl,
      textTheme: GoogleFonts.playfairDisplayTextTheme(base.textTheme).copyWith(
        headlineLarge: GoogleFonts.playfairDisplay(
          color: lividBrown,
          fontWeight: FontWeight.w700,
          fontSize: 36,
        ),
        headlineMedium: GoogleFonts.playfairDisplay(
          color: lividBrown,
          fontWeight: FontWeight.w600,
          fontSize: 32,
        ),
        titleLarge: GoogleFonts.playfairDisplay(
          color: lividBrown,
          fontWeight: FontWeight.w600,
          fontSize: 24,
        ),
        titleMedium: GoogleFonts.poppins(
          color: lividBrown,
          fontWeight: FontWeight.w500,
          fontSize: 18,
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
          fontSize: 16,
        ),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: lividBrown,
        titleTextStyle: GoogleFonts.playfairDisplay(
          color: lividBrown,
          fontWeight: FontWeight.w600,
          fontSize: 24,
        ),
        iconTheme: const IconThemeData(color: lividBrown),
        toolbarHeight: 80,
      ),
      cardTheme: CardThemeData(
        elevation: 8,
        shadowColor: lividBrown.withValues(alpha: 0.1),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
        color: Colors.white,
        margin: const EdgeInsets.all(16),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: cadillac,
          foregroundColor: Colors.white,
          elevation: 6,
          shadowColor: cadillac.withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
          textStyle: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: cadillac,
          side: const BorderSide(color: champagne, width: 2),
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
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
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: champagne, width: 1),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: champagne, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(20)),
          borderSide: BorderSide(color: cadillac.withValues(alpha: 0.3)),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
          borderSide: BorderSide(color: Colors.red, width: 1),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        hintStyle: GoogleFonts.poppins(
          color: buccaneer.withValues(alpha: 0.6),
          fontSize: 16,
        ),
        labelStyle: GoogleFonts.poppins(
          color: buccaneer,
          fontSize: 16,
        ),
      ),
      dataTableTheme: DataTableThemeData(
        headingRowColor: WidgetStateProperty.all(champagne.withValues(alpha: 0.3)),
        dataRowColor: WidgetStateProperty.resolveWith<Color>(
          (Set<WidgetState> states) {
            if (states.contains(WidgetState.pressed)) {
              return goldenGrass.withValues(alpha: 0.8);
            }
            return Colors.white;
          },
        ),
        headingTextStyle: GoogleFonts.poppins(
          color: lividBrown,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
        dataTextStyle: GoogleFonts.poppins(
          color: buccaneer,
          fontSize: 14,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: champagne,
        thickness: 1,
        space: 32,
      ),
    );
  }

  // Gradient definitions for enhanced web UI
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
    colors: [pearl, champagne],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const cardGradient = LinearGradient(
    colors: [Colors.white, champagne],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Responsive breakpoints
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 1024;
  static const double desktopBreakpoint = 1440;

  // Responsive helper methods
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < mobileBreakpoint;

  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= mobileBreakpoint &&
      MediaQuery.of(context).size.width < tabletBreakpoint;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= tabletBreakpoint;

  static double getResponsivePadding(BuildContext context) {
    if (isMobile(context)) return 16;
    if (isTablet(context)) return 24;
    return 32;
  }

  static int getResponsiveColumns(BuildContext context) {
    if (isMobile(context)) return 1;
    if (isTablet(context)) return 2;
    return 3;
  }
}
