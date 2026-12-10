import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tic_tac_toe_game/main.dart';
import 'package:tic_tac_toe_game/screens/settings_screen.dart';
import 'package:tic_tac_toe_game/services/preferences_service.dart';
import 'package:tic_tac_toe_game/services/sound_service.dart';
import 'package:tic_tac_toe_game/theme/app_theme.dart';

/// The checkmark sits in the same Column as the theme's name.
Finder _checkFor(String themeName) => find.descendant(
  of: find
      .ancestor(of: find.text(themeName), matching: find.byType(Column))
      .first,
  matching: find.byIcon(Icons.check_circle_rounded),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Selecting a theme moves the checkmark immediately', (
    tester,
  ) async {
    // Phone-sized screen (like the Galaxy A23) so Settings is on screen.
    tester.view.physicalSize = const Size(1080, 2408);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);

    final prefs = await PreferencesService.getInstance();
    final notifier = ThemeNotifier(prefs);
    await tester.pumpWidget(
      TicTacToeApp(
        preferencesService: prefs,
        soundService: SoundService(
          soundEnabled: false,
          vibrationEnabled: false,
        ),
        themeNotifier: notifier,
      ),
    );
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);

    expect(_checkFor('Bubblegum'), findsOneWidget);
    expect(_checkFor('Cosmic'), findsNothing);

    await tester.tap(find.text('Cosmic'));
    await tester.pumpAndSettle();

    expect(notifier.currentThemeKey, AppTheme.cosmic);
    expect(_checkFor('Cosmic'), findsOneWidget);
    expect(_checkFor('Bubblegum'), findsNothing);
  });
}
