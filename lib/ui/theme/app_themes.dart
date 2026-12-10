import 'package:flutter/material.dart';

class AppThemes {
  static ThemeData getTheme(String themeName) {
    switch (themeName) {
      case 'cosmic':
        return ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.indigo,
            brightness: Brightness.dark,
            primary: const Color(0xFF6C63FF),
            secondary: const Color(0xFFFF6584),
            surface: const Color(0xFF1A1A2E),
          ),
          scaffoldBackgroundColor: const Color(0xFF0F0F1A),
        );
      case 'jungle':
        return ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.green,
            brightness: Brightness.dark,
            primary: const Color(0xFF2EC4B6),
            secondary: const Color(0xFFFF9F1C),
            surface: const Color(0xFF122C22),
          ),
          scaffoldBackgroundColor: const Color(0xFF0A1812),
        );
      case 'bubblegum':
      default:
        return ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.pink,
            brightness: Brightness.light,
            primary: const Color(0xFFFF4081),
            secondary: const Color(0xFF00E5FF),
            surface: Colors.white,
          ),
          scaffoldBackgroundColor: const Color(0xFFFCE4EC),
        );
    }
  }
}
