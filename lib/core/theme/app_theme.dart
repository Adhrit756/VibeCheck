import 'package:flutter/material.dart';

class AppTheme {
  static const Color bgDark = Color(0xFF0E0F14);
  static const Color cardDark = Color(0xFF181A22);
  static const Color neonLime = Color(0xFFC6FF4D);
  static const Color electricPurple = Color(0xFF8B5CF6);
  static const Color coralAlert = Color(0xFFFF5C77);
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textMuted = Color(0xFF94A3B8);

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgDark,
      primaryColor: neonLime,
      colorScheme: const ColorScheme.dark(
        primary: neonLime,
        secondary: electricPurple,
        surface: cardDark,
        error: coralAlert,
      ),
      fontFamily: 'Roboto',
      useMaterial3: true,
    );
  }
}
