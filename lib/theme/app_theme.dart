import 'package:flutter/material.dart';

import '../services/preferences_service.dart';

class ThemeNotifier extends ChangeNotifier {
  final PreferencesService _prefsService;
  late String _currentThemeKey;

  ThemeNotifier(this._prefsService) {
    _currentThemeKey = _prefsService.selectedTheme;
  }

  String get currentThemeKey => _currentThemeKey;

  ThemeData get themeData => AppTheme.getTheme(_currentThemeKey);

  Future<void> setTheme(String themeKey) async {
    if (_currentThemeKey == themeKey) return;
    _currentThemeKey = themeKey;
    await _prefsService.setSelectedTheme(themeKey);
    notifyListeners();
  }
}

class AppTheme {
  // Theme keys matching PreferencesService constants
  static const String bubblegum = PreferencesService.themeBubblegum;
  static const String cosmic = PreferencesService.themeCosmic;
  static const String jungle = PreferencesService.themeJungle;

  // Colors - Bubblegum
  static const Color bubblegumPrimary = Color(0xFFFF69B4); // Pink #FF69B4
  static const Color bubblegumSecondary = Color(
    0xFFBA55D3,
  ); // Medium Orchid #BA55D3
  static const Color bubblegumAccent = Color(0xFF00FFFF); // Cyan #00FFFF
  static const Color bubblegumBgStart = Color(0xFFFFF0F5);
  static const Color bubblegumBgEnd = Color(0xFFFFE4E1);
  static const Color bubblegumCard = Color(0xFFFFFFFF);

  // Colors - Cosmic
  static const Color cosmicPrimary = Color(0xFF303F9F); // Deep Indigo #303F9F
  static const Color cosmicSecondary = Color(0xFF7C4DFF); // Deep Purple #7C4DFF
  static const Color cosmicAccent = Color(0xFF00E676); // Neon Green #00E676
  static const Color cosmicBgStart = Color(0xFF120E2E);
  static const Color cosmicBgEnd = Color(0xFF1E1442);
  static const Color cosmicCard = Color(0xFF281F54);

  // Colors - Jungle
  static const Color junglePrimary = Color(0xFF4CAF50); // Leaf Green #4CAF50
  static const Color jungleSecondary = Color(0xFF8BC34A); // Lime Green #8BC34A
  static const Color jungleAccent = Color(0xFFFF9800); // Jungle Orange #FF9800
  static const Color jungleBgStart = Color(0xFFF1F8E9);
  static const Color jungleBgEnd = Color(0xFFDCEDC8);
  static const Color jungleCard = Color(0xFFFFFFFF);

  static ThemeData getTheme(String themeKey) {
    switch (themeKey) {
      case cosmic:
        return _buildCosmicTheme();
      case jungle:
        return _buildJungleTheme();
      case bubblegum:
      default:
        return _buildBubblegumTheme();
    }
  }

  static ThemeData _buildBubblegumTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: bubblegumPrimary,
      scaffoldBackgroundColor: bubblegumBgStart,
      colorScheme: const ColorScheme.light(
        primary: bubblegumPrimary,
        secondary: bubblegumSecondary,
        tertiary: bubblegumAccent,
        surface: bubblegumCard,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: Color(0xFF333333),
      ),
      cardTheme: CardThemeData(
        color: bubblegumCard,
        elevation: 4,
        shadowColor: bubblegumPrimary.withValues(alpha: 0.2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.0),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: Color(0xFF4A154B),
        titleTextStyle: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Color(0xFF4A154B),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: bubblegumPrimary,
          foregroundColor: Colors.white,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: bubblegumPrimary,
          selectedForegroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: bubblegumPrimary,
        labelStyle: const TextStyle(fontWeight: FontWeight.bold),
        secondaryLabelStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.0),
        ),
      ),
    );
  }

  static ThemeData _buildCosmicTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: cosmicPrimary,
      scaffoldBackgroundColor: cosmicBgStart,
      colorScheme: const ColorScheme.dark(
        primary: cosmicPrimary,
        secondary: cosmicSecondary,
        tertiary: cosmicAccent,
        surface: cosmicCard,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: Colors.white,
      ),
      cardTheme: CardThemeData(
        color: cosmicCard,
        elevation: 6,
        shadowColor: cosmicSecondary.withValues(alpha: 0.4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.0),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: Colors.white,
        titleTextStyle: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: cosmicSecondary,
          foregroundColor: Colors.white,
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: cosmicSecondary,
          selectedForegroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: cosmicCard,
        selectedColor: cosmicSecondary,
        labelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        secondaryLabelStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cosmicCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.0),
        ),
      ),
    );
  }

  static ThemeData _buildJungleTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: junglePrimary,
      scaffoldBackgroundColor: jungleBgStart,
      colorScheme: const ColorScheme.light(
        primary: junglePrimary,
        secondary: jungleSecondary,
        tertiary: jungleAccent,
        surface: jungleCard,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: Color(0xFF1B5E20),
      ),
      cardTheme: CardThemeData(
        color: jungleCard,
        elevation: 4,
        shadowColor: junglePrimary.withValues(alpha: 0.2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.0),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: Color(0xFF1B5E20),
        titleTextStyle: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Color(0xFF1B5E20),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: junglePrimary,
          foregroundColor: Colors.white,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: junglePrimary,
          selectedForegroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: junglePrimary,
        labelStyle: const TextStyle(fontWeight: FontWeight.bold),
        secondaryLabelStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.0),
        ),
      ),
    );
  }

  // Helper getters for styling and gradients
  static LinearGradient getBackgroundGradient(String themeKey) {
    switch (themeKey) {
      case cosmic:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [cosmicBgStart, cosmicBgEnd],
        );
      case jungle:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [jungleBgStart, jungleBgEnd],
        );
      case bubblegum:
      default:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [bubblegumBgStart, bubblegumBgEnd],
        );
    }
  }

  static Color getPrimaryColor(String themeKey) {
    switch (themeKey) {
      case cosmic:
        return cosmicPrimary;
      case jungle:
        return junglePrimary;
      case bubblegum:
      default:
        return bubblegumPrimary;
    }
  }

  static Color getSecondaryColor(String themeKey) {
    switch (themeKey) {
      case cosmic:
        return cosmicSecondary;
      case jungle:
        return jungleSecondary;
      case bubblegum:
      default:
        return bubblegumSecondary;
    }
  }

  static Color getAccentColor(String themeKey) {
    switch (themeKey) {
      case cosmic:
        return cosmicAccent;
      case jungle:
        return jungleAccent;
      case bubblegum:
      default:
        return bubblegumAccent;
    }
  }

  static String getThemeDisplayName(String themeKey) {
    switch (themeKey) {
      case cosmic:
        return 'Cosmic 🚀';
      case jungle:
        return 'Jungle 🌿';
      case bubblegum:
      default:
        return 'Bubblegum 🍬';
    }
  }
}
