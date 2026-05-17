import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF2E5BFF);
  static const Color backgroundColor = Color(0xFF0F111A);
  static const Color cardColor = Color(0xFF1A1D2D);
  static const Color accentColor = Color(0xFF00D1FF);
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFF8F9BB3);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: backgroundColor,
      colorScheme: const ColorScheme.dark(
        primary: primaryColor,
        secondary: accentColor,
        surface: cardColor,
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.5,
        ),
        titleLarge: TextStyle(
          color: textPrimary,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(
          color: Colors.black, // Ensure input text is black
        ),
        bodyMedium: TextStyle(
          color: textSecondary,
        ),
      ),
    );
  }
}
