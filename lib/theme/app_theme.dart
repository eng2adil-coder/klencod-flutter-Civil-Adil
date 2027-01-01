import 'package:flutter/material.dart';

class AppTheme {
  static const Color navyDark = Color(0xFF0F1D36);
  static const Color navyMid = Color(0xFF1A2F52);
  static const Color gold = Color(0xFFF5B041);
  static const Color goldDark = Color(0xFFD4AC0D);

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: navyDark,
      primary: navyDark,
      secondary: goldDark,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: const Color(0xFFF4F6F9),
    appBarTheme: const AppBarTheme(
      backgroundColor: navyDark,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: gold,
      foregroundColor: navyDark,
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: navyDark,
      primary: gold,
      secondary: goldDark,
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: const Color(0xFF0B1322),
    appBarTheme: const AppBarTheme(
      backgroundColor: navyDark,
      foregroundColor: gold,
      centerTitle: true,
      elevation: 0,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: gold,
      foregroundColor: navyDark,
    ),
  );
}
