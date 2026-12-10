import 'dart:math';

import 'game_difficulty.dart';
import 'player_symbol.dart';
import 'winning_line.dart';

class GameStateCheck {
  final PlayerSymbol winner;
  final bool isDraw;
  final WinningLine winningLine;
  final List<int> winningIndices;

  const GameStateCheck({
    required this.winner,
    required this.isDraw,
    required this.winningLine,
    required this.winningIndices,
  });

  bool get isGameOver => winner != PlayerSymbol.none || isDraw;
}

class GameEngine {
  static const List<WinningLine> _lines = [
    WinningLine.row0,
    WinningLine.row1,
    WinningLine.row2,
    WinningLine.col0,
    WinningLine.col1,
    WinningLine.col2,
    WinningLine.diagMain,
    WinningLine.diagAnti,
  ];

  /// Evaluates 8 winning lines & draw condition for the given 9-cell board.
  static GameStateCheck checkGameState(List<PlayerSymbol> cells) {
    for (final line in _lines) {
      final idx = line.indices;
      final first = cells[idx[0]];
      if (first != PlayerSymbol.none &&
          cells[idx[1]] == first &&
          cells[idx[2]] == first) {
        return GameStateCheck(
          winner: first,
          isDraw: false,
          winningLine: line,
          winningIndices: idx,
        );
      }
    }

    final isFull = !cells.contains(PlayerSymbol.none);
    if (isFull) {
      return const GameStateCheck(
        winner: PlayerSymbol.none,
        isDraw: true,
        winningLine: WinningLine.none,
        winningIndices: [],
      );
    }

    return const GameStateCheck(
      winner: PlayerSymbol.none,
      isDraw: false,
      winningLine: WinningLine.none,
      winningIndices: [],
    );
  }

  /// Calculates the best move for AI according to [difficulty].
  static int getBestMove(
    List<PlayerSymbol> cells,
    GameDifficulty difficulty,
    PlayerSymbol aiSymbol, {
    Random? random,
  }) {
    final rand = random ?? Random();
    final emptyIndices = <int>[];
    for (int i = 0; i < 9; i++) {
      if (cells[i] == PlayerSymbol.none) {
        emptyIndices.add(i);
      }
    }

    if (emptyIndices.isEmpty) return -1;

    switch (difficulty) {
      case GameDifficulty.easy:
        return emptyIndices[rand.nextInt(emptyIndices.length)];

      case GameDifficulty.medium:
        return _getMediumMove(cells, aiSymbol, rand);

      case GameDifficulty.hard:
        return _getHardMove(cells, aiSymbol);
    }
  }

  static int _getMediumMove(
    List<PlayerSymbol> cells,
    PlayerSymbol aiSymbol,
    Random rand,
  ) {
    final humanSymbol = aiSymbol.opposite;

    // 1. Check if AI can win in 1 move
    for (int i = 0; i < 9; i++) {
      if (cells[i] == PlayerSymbol.none) {
        cells[i] = aiSymbol;
        final state = checkGameState(cells);
        cells[i] = PlayerSymbol.none;
        if (state.winner == aiSymbol) {
          return i;
        }
      }
    }

    // 2. Check if opponent can win in 1 move, and block them
    for (int i = 0; i < 9; i++) {
      if (cells[i] == PlayerSymbol.none) {
        cells[i] = humanSymbol;
        final state = checkGameState(cells);
        cells[i] = PlayerSymbol.none;
        if (state.winner == humanSymbol) {
          return i;
        }
      }
    }

    // 3. Pick center if empty (cell 4)
    if (cells[4] == PlayerSymbol.none) {
      return 4;
    }

    // 4. Pick corners if empty (0, 2, 6, 8)
    final corners = [
      0,
      2,
      6,
      8,
    ].where((i) => cells[i] == PlayerSymbol.none).toList();
    if (corners.isNotEmpty) {
      return corners[rand.nextInt(corners.length)];
    }

    // 5. Pick random remaining empty position
    final emptyIndices = <int>[];
    for (int i = 0; i < 9; i++) {
      if (cells[i] == PlayerSymbol.none) emptyIndices.add(i);
    }
    return emptyIndices[rand.nextInt(emptyIndices.length)];
  }

  static int _getHardMove(List<PlayerSymbol> cells, PlayerSymbol aiSymbol) {
    int bestScore = -1000;
    int bestMove = -1;

    for (int i = 0; i < 9; i++) {
      if (cells[i] == PlayerSymbol.none) {
        cells[i] = aiSymbol;
        final score = _minimax(cells, 0, false, aiSymbol);
        cells[i] = PlayerSymbol.none;
        if (score > bestScore) {
          bestScore = score;
          bestMove = i;
        }
      }
    }

    return bestMove;
  }

  static int _minimax(
    List<PlayerSymbol> cells,
    int depth,
    bool isMax,
    PlayerSymbol aiSymbol,
  ) {
    final state = checkGameState(cells);
    if (state.winner == aiSymbol) {
      return 10 - depth;
    }
    if (state.winner == aiSymbol.opposite) {
      return depth - 10;
    }
    if (state.isDraw) {
      return 0;
    }

    if (isMax) {
      int bestScore = -1000;
      for (int i = 0; i < 9; i++) {
        if (cells[i] == PlayerSymbol.none) {
          cells[i] = aiSymbol;
          final score = _minimax(cells, depth + 1, false, aiSymbol);
          cells[i] = PlayerSymbol.none;
          if (score > bestScore) {
            bestScore = score;
          }
        }
      }
      return bestScore;
    } else {
      int bestScore = 1000;
      for (int i = 0; i < 9; i++) {
        if (cells[i] == PlayerSymbol.none) {
          cells[i] = aiSymbol.opposite;
          final score = _minimax(cells, depth + 1, true, aiSymbol);
          cells[i] = PlayerSymbol.none;
          if (score < bestScore) {
            bestScore = score;
          }
        }
      }
      return bestScore;
    }
  }
}
