import 'package:flutter/material.dart';

/// Colour palette + Material themes.
class RemoteColors {
  RemoteColors._();

  // Dark
  static const darkBackground = Color(0xFF12141A);
  static const darkSurface = Color(0xFF1D2029);
  static const darkTextPrimary = Color(0xFFF0F3F8);
  static const darkTextSecondary = Color(0xFF8A93A6);

  // Light
  static const lightBackground = Color(0xFFF0F3F8);
  static const lightSurface = Color(0xFFF7F9FC);
  static const lightTextPrimary = Color(0xFF1E2638);
  static const lightTextSecondary = Color(0xFF6E798F);

  // Accents
  static const powerRed = Color(0xFFFF3333);
  static const connectedGreen = Color(0xFF00E676);
  static const irBlue = Color(0xFF00B0FF);

  static Color background(bool dark) => dark ? darkBackground : lightBackground;
  static Color surface(bool dark) => dark ? darkSurface : lightSurface;
  static Color textPrimary(bool dark) => dark ? darkTextPrimary : lightTextPrimary;
  static Color textSecondary(bool dark) => dark ? darkTextSecondary : lightTextSecondary;
  static Color hairline(bool dark) =>
      dark ? const Color(0x14FFFFFF) : const Color(0x14000000);
}

class AppTheme {
  AppTheme._();

  static ThemeData _build(Brightness b) {
    final dark = b == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: b,
      scaffoldBackgroundColor: RemoteColors.background(dark),
      colorScheme: ColorScheme.fromSeed(
        seedColor: RemoteColors.irBlue,
        brightness: b,
        surface: RemoteColors.surface(dark),
      ),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: RemoteColors.surface(dark),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: dark ? const Color(0xFF2A2F3C) : const Color(0xFF1E2638),
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  static ThemeData get darkTheme => _build(Brightness.dark);
  static ThemeData get lightTheme => _build(Brightness.light);
}
