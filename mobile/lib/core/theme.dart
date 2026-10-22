import 'package:flutter/material.dart';

class AppTheme {
  // Cores de alto contraste em conformidade com WCAG AA
  static const Color primaryBlue = Color(0xFF1E3A8A); // Blue 900
  static const Color accentBlue = Color(0xFF2563EB);  // Blue 600
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color textDark = Color(0xFF0F172A);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryBlue,
        primary: primaryBlue,
        secondary: accentBlue,
        background: backgroundLight,
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 26.0,
          fontWeight: FontWeight.bold,
          color: textDark,
          height: 1.3,
        ),
        headlineMedium: TextStyle(
          fontSize: 22.0,
          fontWeight: FontWeight.bold,
          color: textDark,
          height: 1.3,
        ),
        bodyLarge: TextStyle(
          fontSize: 18.0,
          color: textDark,
          height: 1.5,
        ),
        bodyMedium: TextStyle(
          fontSize: 16.0,
          color: textDark,
          height: 1.5,
        ),
      ),
      // Alvos de toque acessíveis (mínimo 48x48)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 52),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}
