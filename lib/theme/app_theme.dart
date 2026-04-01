import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color bg = Color(0xFFF7F1FF);
  static const Color primaryPurple = Color(0xFFC9B6FF);
  static const Color softPink = Color(0xFFF4A9D8);
  static const Color softPeach = Color(0xFFFFD6C9);
  static const Color softYellow = Color(0xFFFFF2B8);
  static const Color textDark = Color(0xFF4B3F57);
  static const Color white = Colors.white;

  static ThemeData get lightTheme {
    return ThemeData(
      scaffoldBackgroundColor: bg,
      colorScheme: const ColorScheme.light(
        primary: primaryPurple,
        secondary: softPink,
        surface: white,
        onPrimary: textDark,
        onSecondary: textDark,
        onSurface: textDark,
      ),
      textTheme: TextTheme(
        headlineLarge: GoogleFonts.pressStart2p(
          fontSize: 20,
          color: textDark,
        ),
        headlineMedium: GoogleFonts.pressStart2p(
          fontSize: 14,
          color: textDark,
        ),
        bodyLarge: GoogleFonts.nunito(
          fontSize: 16,
          color: textDark,
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: GoogleFonts.nunito(
          fontSize: 14,
          color: textDark,
        ),
      ),
      cardTheme: CardTheme(
        color: white,
        elevation: 6,
        shadowColor: Colors.black.withOpacity(0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(
            color: Color(0xFFE7DDF5),
            width: 1.5,
          ),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.pressStart2p(
          fontSize: 14,
          color: textDark,
        ),
        iconTheme: const IconThemeData(color: textDark),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFE7DDF5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFE7DDF5)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: softPink, width: 2),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: softPink,
          foregroundColor: textDark,
          elevation: 4,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: GoogleFonts.pressStart2p(fontSize: 10),
        ),
      ),
    );
  }
}