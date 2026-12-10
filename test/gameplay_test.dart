import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tic_tac_toe_game/domain/game_difficulty.dart';
import 'package:tic_tac_toe_game/domain/game_mode.dart';
import 'package:tic_tac_toe_game/domain/match_config.dart';
import 'package:tic_tac_toe_game/domain/match_length.dart';
import 'package:tic_tac_toe_game/domain/player_symbol.dart';
import 'package:tic_tac_toe_game/screens/gameplay_screen.dart';
import 'package:tic_tac_toe_game/services/app_services.dart';
import 'package:tic_tac_toe_game/services/preferences_service.dart';
import 'package:tic_tac_toe_game/services/sound_service.dart';
import 'package:tic_tac_toe_game/theme/app_theme.dart';
import 'package:tic_tac_toe_game/widgets/game_board_widget.dart';

const _config = MatchConfig(
  mode: GameMode.vsComputer,
  player1Name: 'Kid',
  player2Name: 'Computer',
  player1Symbol: PlayerSymbol.X,
  difficulty: GameDifficulty.easy,
  matchLength: MatchLength.bestOf3,
);

Future<void> _pumpGame(WidgetTester tester) async {
  final prefs = await PreferencesService.getInstance();
  final themeNotifier = ThemeNotifier(prefs);
  await tester.pumpWidget(
    AppServices(
      preferencesService: prefs,
      soundService: SoundService(soundEnabled: false, vibrationEnabled: false),
      themeNotifier: themeNotifier,
      themeKey: themeNotifier.currentThemeKey,
      child: const MaterialApp(home: GameplayScreen(matchConfig: _config)),
    ),
  );
  await tester.pump();
}

List<PlayerSymbol> _cells(WidgetTester tester) =>
    tester.widget<GameBoardWidget>(find.byType(GameBoardWidget)).cells;

int _count(WidgetTester tester, PlayerSymbol s) =>
    _cells(tester).where((c) => c == s).length;

Future<void> _tapCell(WidgetTester tester, int index) async {
  final cells = find.descendant(
    of: find.byType(GameBoardWidget),
    matching: find.byType(GestureDetector),
  );
  await tester.tap(cells.at(index));
  await tester.pump();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Taps during the computer turn are ignored', (tester) async {
    await _pumpGame(tester);

    await _tapCell(tester, 0);
    expect(_count(tester, PlayerSymbol.X), 1);

    // Computer is "thinking": a fast second tap must not place anything.
    await _tapCell(tester, 1);
    expect(_count(tester, PlayerSymbol.X), 1);
    expect(_count(tester, PlayerSymbol.O), 0);

    await tester.pump(const Duration(milliseconds: 600));
    expect(_count(tester, PlayerSymbol.O), 1);
  });

  testWidgets('Pause cancels the pending computer move; resume restarts it', (
    tester,
  ) async {
    await _pumpGame(tester);

    await _tapCell(tester, 4);
    await tester.tap(find.byTooltip('Pause Game'));
    await tester.pump();
    expect(find.text('Game Paused'), findsOneWidget);

    // Well past the 0.5s delay: the computer must not move while paused.
    await tester.pump(const Duration(seconds: 2));
    expect(_count(tester, PlayerSymbol.O), 0);

    await tester.tap(find.text('Resume Game'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(_count(tester, PlayerSymbol.O), 1);
  });

  testWidgets('Back during a match asks before leaving', (tester) async {
    await _pumpGame(tester);
    await _tapCell(tester, 0);
    await tester.pump(const Duration(milliseconds: 600));

    await tester.tap(find.byTooltip('Back'));
    await tester.pump();
    expect(find.text('Game Paused'), findsOneWidget);
    expect(find.byType(GameplayScreen), findsOneWidget);
  });
}
