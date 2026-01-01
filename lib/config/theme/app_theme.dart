import 'package:flutter/material.dart';

class AppTheme {
  
  ThemeData getTheme() => ThemeData(
    useMaterial3: true,
    colorSchemeSeed: const Color(0xFF2862F5),
  );

  ThemeData getLightTheme() => ThemeData(
    useMaterial3: true,
    colorSchemeSeed: const Color(0xFF2862F5),
    brightness: Brightness.light,
  );

  ThemeData getDarkTheme() => ThemeData(
    useMaterial3: true,
    colorSchemeSeed: const Color(0xFF2862F5),
    brightness: Brightness.dark,
  );

  ThemeData getSystemTheme() => getLightTheme();
  
}