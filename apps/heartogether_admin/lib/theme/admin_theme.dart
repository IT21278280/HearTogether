import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AdminTheme {
  // Modern Color Palette
  static const black = Color(0xFF000000);         // #000000
  static const primaryBlue = Color(0xFF5682B1);   // #5682B1 - rgb(86, 130, 177)
  static const lightBlue = Color(0xFF739EC9);     // #739EC9 - rgb(115, 158, 201)
  static const cream = Color(0xFFFFE8DB);         // #FFE8DB - rgb(255, 232, 219)
  
  // Primary color getter for compatibility
  static Color get primaryColor => primaryBlue;
  
  // Supporting colors for better UI
  static const darkGray = Color(0xFF2C2C2C);      // Dark gray for text
  static const lightGray = Color(0xFFF5F5F5);     // Light gray for backgrounds
  static const white = Color(0xFFFFFFFF);         // Pure white
  static const success = Color(0xFF4CAF50);       // Success green
  static const warning = Color(0xFFFF9800);       // Warning orange
  static const error = Color(0xFFF44336);         // Error red
  
  // Legacy color mappings for compatibility
  static const lividBrown = black;
  static const cadillac = primaryBlue;
  static const goldenGrass = lightBlue;
  static const ronchi = cream;
  static const buccaneer = darkGray;
  static const champagne = cream;
  static const darkWine = black;
  static const softGold = cream;
  static const pearl = white;

  static ThemeData webLight() {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryBlue,
        primary: primaryBlue,
        secondary: lightBlue,
        tertiary: cream,
        surface: white,
        onPrimary: white,
        onSecondary: black,
        onSurface: black,
      ),
      scaffoldBackgroundColor: lightGray,
      textTheme: GoogleFonts.interTextTheme(base.textTheme).copyWith(
        headlineLarge: GoogleFonts.inter(
          color: black,
          fontWeight: FontWeight.w700,
          fontSize: 36,
          height: 1.2,
        ),
        headlineMedium: GoogleFonts.inter(
          color: black,
          fontWeight: FontWeight.w600,
          fontSize: 28,
          height: 1.3,
        ),
        titleLarge: GoogleFonts.inter(
          color: black,
          fontWeight: FontWeight.w600,
          fontSize: 22,
          height: 1.4,
        ),
        titleMedium: GoogleFonts.inter(
          color: black,
          fontWeight: FontWeight.w500,
          fontSize: 18,
          height: 1.4,
        ),
        bodyLarge: GoogleFonts.inter(
          color: darkGray,
          fontSize: 16,
          height: 1.5,
        ),
        bodyMedium: GoogleFonts.inter(
          color: darkGray,
          fontSize: 14,
          height: 1.5,
        ),
        labelLarge: GoogleFonts.inter(
          color: white,
          fontWeight: FontWeight.w600,
          fontSize: 16,
          height: 1.3,
        ),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: white,
        foregroundColor: black,
        titleTextStyle: GoogleFonts.inter(
          color: black,
          fontWeight: FontWeight.w600,
          fontSize: 24,
          height: 1.3,
        ),
        iconTheme: const IconThemeData(color: black),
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
          backgroundColor: primaryBlue,
          foregroundColor: white,
          elevation: 4,
          shadowColor: primaryBlue.withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            height: 1.3,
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

  // Modern gradient definitions
  static const primaryGradient = LinearGradient(
    colors: [primaryBlue, black],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const lightGradient = LinearGradient(
    colors: [lightBlue, cream],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const backgroundGradient = LinearGradient(
    colors: [white, lightGray],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const cardGradient = LinearGradient(
    colors: [white, cream],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Legacy gradient for compatibility
  static const goldGradient = lightGradient;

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
