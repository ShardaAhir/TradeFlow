

import 'package:material_ui/material_ui.dart';

class AppTheme {
  static const background = Color(0xFF0B1120);
  static const surface = Color(0xFF151F32);
  static const surfaceLight = Color(0xFF202C42);
  static const primary = Color(0xFF8B7CFF);
  static const profit = Color(0xFF00C896);
  static const loss = Color(0xFFFF647C);
  static const secondaryText = Color(0xFF8995AA);

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: background,
    colorScheme: const ColorScheme.dark(
      primary: primary,
      surface: surface,
      error: loss,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: background,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceLight,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    ),
  );
}

