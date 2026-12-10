import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tic_tac_toe_game/main.dart';
import 'package:tic_tac_toe_game/screens/settings_screen.dart';
import 'package:tic_tac_toe_game/services/preferences_service.dart';
import 'package:tic_tac_toe_game/services/sound_service.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Settings has no theme chooser', (tester) async {
    tester.view.physicalSize = const Size(1080, 2408);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);

    final prefs = await PreferencesService.getInstance();
    await tester.pumpWidget(
      TicTacToeApp(
        preferencesService: prefs,
        soundService: SoundService(
          soundEnabled: false,
          vibrationEnabled: false,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsOneWidget);
    final musicTile = find.ancestor(
      of: find.text('Game Music'),
      matching: find.byType(SwitchListTile),
    );
    expect(musicTile, findsOneWidget);
    await tester.tap(musicTile);
    await tester.pumpAndSettle();
    expect(prefs.musicEnabled, isFalse);

    expect(find.textContaining('Choose Theme'), findsNothing);
    expect(find.text('Bubblegum'), findsNothing);
    expect(find.text('Neon Dual'), findsNothing);
  });
}
