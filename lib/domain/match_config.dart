import 'game_difficulty.dart';
import 'game_mode.dart';
import 'match_length.dart';
import 'player_symbol.dart';

class MatchConfig {
  final GameMode mode;
  final String player1Name;
  final String player2Name;
  final PlayerSymbol player1Symbol;
  final GameDifficulty difficulty;
  final MatchLength matchLength;

  const MatchConfig({
    required this.mode,
    required this.player1Name,
    required this.player2Name,
    required this.player1Symbol,
    required this.difficulty,
    required this.matchLength,
  });

  PlayerSymbol get player2Symbol => player1Symbol.opposite;

  MatchConfig copyWith({
    GameMode? mode,
    String? player1Name,
    String? player2Name,
    PlayerSymbol? player1Symbol,
    GameDifficulty? difficulty,
    MatchLength? matchLength,
  }) {
    return MatchConfig(
      mode: mode ?? this.mode,
      player1Name: player1Name ?? this.player1Name,
      player2Name: player2Name ?? this.player2Name,
      player1Symbol: player1Symbol ?? this.player1Symbol,
      difficulty: difficulty ?? this.difficulty,
      matchLength: matchLength ?? this.matchLength,
    );
  }
}
