import 'package:flutter/material.dart';

/// Design tokens oficiais e tema acessível do InformAju
/// Baseado na identidade visual Acesso v1.1.0 e diretrizes de acessibilidade 50+ (WCAG AA).
class AppTheme {
  // Paleta oficial Acesso v1.1.0 (tokens-onda-1.json)
  static const Color primaryTeal = Color(0xFF0B6B6B);
  static const Color primaryDark = Color(0xFF084F4F);
  static const Color primarySoft = Color(0xFFE6F3F1);
  static const Color coral = Color(0xFFFF7A5C);
  static const Color textDark = Color(0xFF1F2933);
  static const Color textSecondary = Color(0xFF46534F);
  static const Color surface = Color(0xFFF7FAF9);
  static const Color paper = Color(0xFFFFFFFF);
  static const Color divider = Color(0xFFD7DEDC);
  static const Color fieldBorder = Color(0xFF7B8985);
  static const Color neutralSurface = Color(0xFFF0F3F2);
  static const Color sourceWarningSurface = Color(0xFFFFF0EB);

  // Tokens específicos de alertas e detalhes (Handoff v1.1.0 / ADR-017)
  static const Color alertBackground = Color(0xFFFFF0EB);
  static const Color alertBorder = Color(0xFFFF7A5C);
  static const Color badgeBackground = Color(0xFFE6F3F1);

  // Tokens derivados de alto contraste da Onda 2 (Handoff v0.1.1)
  static const Color alertForeground = Color(0xFF9A2F19);
  static const Color alertOutline = Color(0xFFC4492E);

  // Tokens visuais e de acessibilidade da Onda 4 (Handoff v0.1.0)
  static const Color controlSurface = Color(0xFFF0F4F8);
  static const Color controlBorder = Color(0xFFCBD5E1);
  static const Color badgeNeutralBg = Color(0xFFF1F5F9);
  static const Color badgeNeutralText = Color(0xFF334155);
  static const Color orientacaoBorder = Color(0xFF0D6E6E);

  // Tokens visuais e de acessibilidade da Onda 5 (HANDOFF-ONDA-5.md v1.0.0)
  static const Color warningSurface = Color(0xFFFFF8EB);
  static const Color warningBorder = Color(0xFFD97706);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: surface,
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: primaryTeal,
        onPrimary: paper,
        secondary: primaryDark,
        onSecondary: paper,
        error: coral,
        onError: paper,
        surface: surface,
        onSurface: textDark,
      ),
      fontFamily: 'Source Sans 3',
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 28.0,
          fontWeight: FontWeight.bold,
          color: textDark,
          height: 1.2,
        ),
        headlineMedium: TextStyle(
          fontSize: 24.0,
          fontWeight: FontWeight.w600,
          color: textDark,
          height: 1.35,
        ),
        bodyLarge: TextStyle(
          fontSize: 18.0,
          fontWeight: FontWeight.normal,
          color: textDark,
          height: 1.6,
        ),
        bodyMedium: TextStyle(
          fontSize: 16.0,
          fontWeight: FontWeight.normal,
          color: textSecondary,
          height: 1.5,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(48, 56),
          backgroundColor: primaryTeal,
          foregroundColor: paper,
          textStyle: const TextStyle(
            fontSize: 18.0,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6.0),
          ),
          elevation: 0,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          tapTargetSize: MaterialTapTargetSize.padded,
          foregroundColor: primaryDark,
          textStyle: const TextStyle(
            fontSize: 16.0,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6.0),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(88, 48),
          foregroundColor: primaryDark,
          side: const BorderSide(color: fieldBorder, width: 1.5),
          textStyle: const TextStyle(
            fontSize: 16.0,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6.0),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: paper,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6.0),
          borderSide: const BorderSide(color: fieldBorder, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6.0),
          borderSide: const BorderSide(color: fieldBorder, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6.0),
          borderSide: const BorderSide(color: primaryDark, width: 2.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6.0),
          borderSide: const BorderSide(color: coral, width: 2.0),
        ),
        labelStyle: const TextStyle(
          fontSize: 20.0,
          fontWeight: FontWeight.w600,
          color: textDark,
        ),
        hintStyle: const TextStyle(fontSize: 18.0, color: textSecondary),
      ),
    );
  }
}
