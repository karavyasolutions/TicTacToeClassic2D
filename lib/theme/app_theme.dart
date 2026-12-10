import 'package:flutter/material.dart';

class AppTheme {
  // Colors - 3D Neon Logo Aesthetic (Exact match to reference screenshots)
  static const Color cosmicPrimary = Color(0xFF00A8FF);
  static const Color cosmicSecondary = Color(0xFFFF2343);
  static const Color cosmicAccent = Color(0xFF00E676); // Neon Emerald
  static const Color cosmicBgStart = Color(0xFF01071A);
  static const Color cosmicBgMid = Color(0xFF07163D);
  static const Color cosmicBgEnd = Color(0xFF26051C);
  static const Color cosmicCard = Color(0xFF071332);
  static const Color cosmicBoardSurface = Color(0xFF041641);

  static ThemeData get themeData => _buildCosmicTheme();

  static ThemeData _buildCosmicTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: cosmicPrimary,
      scaffoldBackgroundColor: cosmicBgStart,
      colorScheme: ColorScheme.dark(
        primary: cosmicPrimary,
        secondary: cosmicSecondary,
        tertiary: cosmicAccent,
        surface: cosmicCard,
        onPrimary: Colors.black,
        onSecondary: Colors.white,
        onSurface: Colors.white,
        surfaceContainerHighest: Color(0xFF161F38),
      ),
      cardTheme: CardThemeData(
        color: cosmicCard,
        surfaceTintColor: Colors.transparent,
        elevation: 12,
        shadowColor: cosmicPrimary.withValues(alpha: 0.4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28.0),
          side: BorderSide(
            color: cosmicPrimary.withValues(alpha: 0.45),
            width: 2.0,
          ),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: Colors.white,
        titleTextStyle: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          shadows: [Shadow(color: cosmicPrimary, blurRadius: 16)],
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: cosmicPrimary,
          foregroundColor: Colors.black,
          elevation: 10,
          shadowColor: cosmicPrimary.withValues(alpha: 0.7),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22.0),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.5,
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: cosmicPrimary,
          selectedForegroundColor: Colors.black,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: cosmicCard,
        selectedColor: cosmicPrimary,
        labelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        secondaryLabelStyle: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.bold,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cosmicCard,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28.0),
          side: BorderSide(
            color: cosmicPrimary.withValues(alpha: 0.5),
            width: 2.5,
          ),
        ),
      ),
    );
  }
}
