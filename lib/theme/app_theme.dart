import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_gradient.dart';

enum AppThemeType { classic, modern, minimal }

class AppTheme {
  static final themes = {
    AppThemeType.classic: ThemeData(
      brightness: Brightness.light,
      primarySwatch: Colors.green,
      fontFamily: GoogleFonts.roboto().fontFamily,
      iconTheme: const IconThemeData(color: Colors.green, size: 24),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),

      extensions: [
        const AppGradientTheme(
          primaryGradient: LinearGradient(
            colors: [
              Color(0xFFF97A00),  // orange
              Color(0xFFFED16A),  // yellow
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ],
    ),

    AppThemeType.modern: ThemeData(
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.purple),
      fontFamily: GoogleFonts.poppins().fontFamily,
      iconTheme: const IconThemeData(color: Colors.purple, size: 28),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.purple.shade600,
        foregroundColor: Colors.white,
      ),

      extensions: [
        const AppGradientTheme(
          primaryGradient: LinearGradient(
            colors: [
              Color(0xFF6A00F4),
              Color(0xFFC87CFF),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
      ],
    ),

    AppThemeType.minimal: ThemeData(
      brightness: Brightness.light,
      primarySwatch: Colors.grey,
      fontFamily: GoogleFonts.montserrat().fontFamily,
      iconTheme: const IconThemeData(color: Colors.black87, size: 20),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),

      extensions: [
        const AppGradientTheme(
          primaryGradient: LinearGradient(
            colors: [
              Color(0xFFE3E3E3),
              Color(0xFFFFFFFF),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ],
    ),
  };
}
