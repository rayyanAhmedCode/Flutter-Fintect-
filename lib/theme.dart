import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LuminousTheme {
  // Theme Color System
  static const Color background = Color(0xFF0F131E);
  static const Color surfaceBase = Color(0xFF0A0E19);
  static const Color primary = Color(0xFFD5EE73);
  static const Color onPrimary = Color(0xFF181E00);
  static const Color primaryFixedDim = Color(0xFFB9D15A);
  static const Color onPrimaryFixed = Color(0xFF181E00);
  
  static const Color surfaceLow = Color(0xFF171B27);
  static const Color surfaceMedium = Color(0xFF1B1F2B);
  static const Color surfaceHigh = Color(0xFF262A36);
  static const Color surfaceHighest = Color(0xFF313441);
  
  static const Color onBackground = Color(0xFFDFE2F2);
  static const Color onSurface = Color(0xFFDFE2F2);
  static const Color onSurfaceVariant = Color(0xFFC6C8B3);
  static const Color secondaryText = Color(0xFFC0C6DB);
  static const Color outline = Color(0xFF90927F);
  
  static const Color success = Color(0xFF4ADE80);
  static const Color error = Color(0xFFF87171);
  
  // Custom Gradient Systems
  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFF0A0E19), Color(0xFF0F131E)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFD5EE73), Color(0xFFB9D15A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient purpleNeonBlob = LinearGradient(
    colors: [Color(0xFF2A1B4D), Color(0x000F131E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient blueNeonBlob = LinearGradient(
    colors: [Color(0xFF1A2B3C), Color(0x000F131E)],
    begin: Alignment.bottomRight,
    end: Alignment.topLeft,
  );

  // Soft high-end neon glow shadow
  static List<BoxShadow> primaryGlow = [
    BoxShadow(
      color: primary.withOpacity(0.35),
      blurRadius: 25,
      spreadRadius: -5,
      offset: const Offset(0, 8),
    )
  ];

  // Soft dark card elevation shadow
  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Colors.black.withOpacity(0.3),
      blurRadius: 40,
      spreadRadius: -10,
      offset: const Offset(0, 15),
    )
  ];

  // Translucent border catching light
  static Border glassBorder = Border.all(
    color: Colors.white.withOpacity(0.08),
    width: 1.0,
  );

  // Modern Glassmorphic Container Decoration
  static BoxDecoration glassCardDecoration({
    double radius = 24.0, 
    Color? color,
    Border? border,
  }) {
    return BoxDecoration(
      color: color ?? surfaceLow.withOpacity(0.65),
      borderRadius: BorderRadius.circular(radius),
      border: border ?? glassBorder,
      boxShadow: cardShadow,
    );
  }

  // Master ThemeData object
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: primary,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        background: background,
        surface: surfaceLow,
        onSurface: onSurface,
        primary: primary,
        onPrimary: onPrimary,
        secondary: secondaryText,
        error: error,
      ),
      fontFamily: 'Plus Jakarta Sans',
      textTheme: TextTheme(
        // displayPrice
        displayLarge: GoogleFonts.plusJakartaSans(
          fontSize: 40.0,
          fontWeight: FontWeight.bold,
          letterSpacing: -1.2,
          color: onBackground,
        ),
        // headline-lg
        headlineLarge: GoogleFonts.plusJakartaSans(
          fontSize: 32.0,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.6,
          color: onBackground,
        ),
        // headline-lg-mobile
        headlineMedium: GoogleFonts.plusJakartaSans(
          fontSize: 28.0,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.5,
          color: onBackground,
        ),
        // headline-md
        headlineSmall: GoogleFonts.plusJakartaSans(
          fontSize: 24.0,
          fontWeight: FontWeight.w600,
          color: onBackground,
        ),
        // body-lg
        bodyLarge: GoogleFonts.plusJakartaSans(
          fontSize: 18.0,
          fontWeight: FontWeight.w500,
          color: onBackground,
        ),
        // body-md
        bodyMedium: GoogleFonts.plusJakartaSans(
          fontSize: 16.0,
          fontWeight: FontWeight.normal,
          color: secondaryText,
        ),
        // label-md
        labelLarge: GoogleFonts.plusJakartaSans(
          fontSize: 14.0,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
          color: onSurfaceVariant,
        ),
        // label-sm
        labelMedium: GoogleFonts.plusJakartaSans(
          fontSize: 12.0,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.2,
          color: secondaryText,
        ),
      ),
      // Styling custom inputs
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceMedium,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.05)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.05)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primary, width: 1.5),
        ),
        hintStyle: GoogleFonts.plusJakartaSans(
          color: outline.withOpacity(0.6),
          fontSize: 15,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      ),
    );
  }
}
