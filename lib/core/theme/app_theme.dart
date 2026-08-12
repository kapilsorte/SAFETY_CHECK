import 'package:flutter/material.dart';

class AppTheme {
  // Colors
  static const Color background = Color(0xFF09090B);
  static const Color surfacePrimary = Color(0xFF131316);
  static const Color surfaceSecondary = Color(0xFF1A1A1F);
  static const Color primary = Color(0xFFFF6B6B);
  static const Color onPrimary = Color(0xFF09090B);
  static const Color destructive = Color(0xFFFF3B30);
  static const Color textOnSurface = Color(0xFFF5DDDB);
  static const Color textOnSurfaceVariant = Color(0xFFE0BFBD);
  static const Color border = Color(0x14FFFFFF); // 8% white opacity

  // Typography (Assuming Inter is configured in pubspec.yaml)
  static const String fontFamily = 'Inter';

  static const TextStyle display = TextStyle(
    fontFamily: fontFamily,
    fontSize: 40,
    fontWeight: FontWeight.w700,
    height: 48 / 40,
    letterSpacing: -0.02 * 40,
    color: textOnSurface,
  );

  static const TextStyle headlineLgMobile = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 30 / 24,
    color: textOnSurface,
  );

  static const TextStyle titleMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 26 / 20,
    color: textOnSurface,
  );

  static const TextStyle bodyLg = TextStyle(
    fontFamily: fontFamily,
    fontSize: 17,
    fontWeight: FontWeight.w400,
    height: 24 / 17,
    color: textOnSurface,
  );

  static const TextStyle bodyMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 22 / 15,
    color: textOnSurfaceVariant,
  );

  static const TextStyle labelCaps = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 16 / 12,
    letterSpacing: 0.05 * 12,
    color: textOnSurfaceVariant,
  );

  // Theme Data
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      primaryColor: primary,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: primary),
      ),
      iconTheme: const IconThemeData(color: primary),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: primary,
        selectionColor: Color(0x4DFF6B6B),
      ),
    );
  }
}