import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tic_tac_toe_game/domain/game_difficulty.dart';
import 'package:tic_tac_toe_game/domain/game_mode.dart';
import 'package:tic_tac_toe_game/domain/match_config.dart';
import 'package:tic_tac_toe_game/domain/match_length.dart';
import 'package:tic_tac_toe_game/domain/player_symbol.dart';
import 'package:tic_tac_toe_game/main.dart';
import 'package:tic_tac_toe_game/screens/game_setup_screen.dart';
import 'package:tic_tac_toe_game/screens/home_screen.dart';
import 'package:tic_tac_toe_game/screens/how_to_play_screen.dart';
import 'package:tic_tac_toe_game/screens/privacy_policy_screen.dart';
import 'package:tic_tac_toe_game/screens/settings_screen.dart';
import 'package:tic_tac_toe_game/screens/splash_screen.dart';
import 'package:tic_tac_toe_game/screens/statistics_screen.dart';
import 'package:tic_tac_toe_game/services/preferences_service.dart';
import 'package:tic_tac_toe_game/services/sound_service.dart';
import 'package:tic_tac_toe_game/theme/app_theme.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'TicTacToeApp loads SplashScreen and auto-navigates to HomeScreen',
    (WidgetTester tester) async {
      final prefs = await PreferencesService.getInstance();
      final sound = SoundService(soundEnabled: false, vibrationEnabled: false);
      final themeNotifier = ThemeNotifier(prefs);

      await tester.pumpWidget(
        TicTacToeApp(
          preferencesService: prefs,
          soundService: sound,
          themeNotifier: themeNotifier,
        ),
      );

      // Verify SplashScreen is presented
      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.text('Tic Tac Toe Classic 2D'), findsOneWidget);

      // Fast forward 1.5s for splash auto-navigation
      await tester.pump(const Duration(milliseconds: 1500));
      await tester.pumpAndSettle();

      // Verify HomeScreen is displayed
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('vs Computer'), findsOneWidget);
      expect(find.text('2 Players'), findsOneWidget);
      expect(find.text('Statistics'), findsOneWidget);
      expect(find.text('How to Play'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    },
  );

  testWidgets('Navigation from HomeScreen to GameSetupScreen works', (
    WidgetTester tester,
  ) async {
    final prefs = await PreferencesService.getInstance();
    final sound = SoundService(soundEnabled: false, vibrationEnabled: false);
    final themeNotifier = ThemeNotifier(prefs);

    await tester.pumpWidget(
      TicTacToeApp(
        preferencesService: prefs,
        soundService: sound,
        themeNotifier: themeNotifier,
      ),
    );

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    final vsComputerFinder = find.text('vs Computer');
    await tester.ensureVisible(vsComputerFinder);
    await tester.tap(vsComputerFinder);
    await tester.pumpAndSettle();

    expect(find.byType(GameSetupScreen), findsOneWidget);
    expect(find.textContaining('Game Setup'), findsOneWidget);
    expect(find.textContaining('Start Match'), findsOneWidget);
  });

  testWidgets(
    'Navigation to StatisticsScreen, HowToPlayScreen, SettingsScreen works',
    (WidgetTester tester) async {
      final prefs = await PreferencesService.getInstance();
      final sound = SoundService(soundEnabled: false, vibrationEnabled: false);
      final themeNotifier = ThemeNotifier(prefs);

      await tester.pumpWidget(
        TicTacToeApp(
          preferencesService: prefs,
          soundService: sound,
          themeNotifier: themeNotifier,
        ),
      );

      await tester.pump(const Duration(milliseconds: 1500));
      await tester.pumpAndSettle();

      // Navigate to Stats
      final statsFinder = find.text('Statistics');
      await tester.ensureVisible(statsFinder);
      await tester.tap(statsFinder);
      await tester.pumpAndSettle();
      expect(find.byType(StatisticsScreen), findsOneWidget);

      // Pop back to Home
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();

      // Navigate to How to Play
      final howToPlayFinder = find.text('How to Play');
      await tester.ensureVisible(howToPlayFinder);
      await tester.tap(howToPlayFinder);
      await tester.pumpAndSettle();
      expect(find.byType(HowToPlayScreen), findsOneWidget);

      // Pop back to Home
      await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
      await tester.pumpAndSettle();

      // Navigate to Settings
      final settingsFinder = find.text('Settings');
      await tester.ensureVisible(settingsFinder);
      await tester.tap(settingsFinder);
      await tester.pumpAndSettle();
      expect(find.byType(SettingsScreen), findsOneWidget);

      // Navigate to Privacy Policy & Disclaimer from Settings
      final privacyFinder = find.text('Privacy Policy & Disclaimer');
      await tester.scrollUntilVisible(
        privacyFinder,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(privacyFinder);
      await tester.pumpAndSettle();

      expect(find.byType(PrivacyPolicyScreen), findsOneWidget);
      expect(
        find.textContaining(
          'This application is designed strictly for entertainment purposes only.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('1. User Responsibility'), findsOneWidget);
      expect(find.textContaining('2. Advertisements'), findsOneWidget);
      expect(find.textContaining('3. In-App Purchases'), findsOneWidget);
      expect(find.textContaining('4. Privacy'), findsOneWidget);
      expect(find.textContaining('5. No Guarantee'), findsOneWidget);
      expect(find.textContaining('6. Acceptance'), findsOneWidget);
    },
  );

  testWidgets('Theme switching in ThemeNotifier updates ThemeData', (
    WidgetTester tester,
  ) async {
    final prefs = await PreferencesService.getInstance();
    final themeNotifier = ThemeNotifier(prefs);

    expect(themeNotifier.currentThemeKey, AppTheme.bubblegum);
    expect(themeNotifier.themeData.primaryColor, AppTheme.bubblegumPrimary);

    await themeNotifier.setTheme(AppTheme.cosmic);
    expect(themeNotifier.currentThemeKey, AppTheme.cosmic);
    expect(themeNotifier.themeData.primaryColor, AppTheme.cosmicPrimary);

    await themeNotifier.setTheme(AppTheme.jungle);
    expect(themeNotifier.currentThemeKey, AppTheme.jungle);
    expect(themeNotifier.themeData.primaryColor, AppTheme.junglePrimary);
  });

  testWidgets('MatchConfig model getters and copyWith work', (
    WidgetTester tester,
  ) async {
    const config = MatchConfig(
      mode: GameMode.vsComputer,
      player1Name: 'Alice',
      player2Name: 'Bob',
      player1Symbol: PlayerSymbol.X,
      difficulty: GameDifficulty.hard,
      matchLength: MatchLength.bestOf5,
    );

    expect(config.player2Symbol, PlayerSymbol.O);
    final updated = config.copyWith(player1Name: 'Charlie');
    expect(updated.player1Name, 'Charlie');
    expect(updated.player2Name, 'Bob');
  });
}
