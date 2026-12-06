import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF2B6CB0);
  static const Color getReady = Color(0xFF4A5568);
  static const Color squeeze = Color(0xFFC2255C);
  static const Color relax = Color(0xFF1B7F6B);
  static const Color track = Color(0xFFE6EAF0);
  static const Color cardBackground = Color(0xFFF4F7FB);
  static const Color textPrimary = Color(0xFF1A202C);
  static const Color textSecondary = Color(0xFF4A5568);
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: Brightness.light,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Colors.white,
  );
}
