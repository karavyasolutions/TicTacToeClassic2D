import 'package:flutter_test/flutter_test.dart';
import 'package:tic_tac_toe_game/domain/game_difficulty.dart';
import 'package:tic_tac_toe_game/domain/game_engine.dart';
import 'package:tic_tac_toe_game/domain/player_symbol.dart';
import 'package:tic_tac_toe_game/domain/winning_line.dart';

void main() {
  group('GameEngine - checkGameState', () {
    test('Empty board is in progress with no winner or draw', () {
      final cells = List<PlayerSymbol>.filled(9, PlayerSymbol.none);
      final state = GameEngine.checkGameState(cells);

      expect(state.winner, equals(PlayerSymbol.none));
      expect(state.isDraw, isFalse);
      expect(state.winningLine, equals(WinningLine.none));
      expect(state.winningIndices, isEmpty);
      expect(state.isGameOver, isFalse);
    });

    test('Detects horizontal win (row0, row1, row2)', () {
      // Row 0
      final row0Board = [
        PlayerSymbol.X,
        PlayerSymbol.X,
        PlayerSymbol.X,
        PlayerSymbol.O,
        PlayerSymbol.none,
        PlayerSymbol.O,
        PlayerSymbol.none,
        PlayerSymbol.none,
        PlayerSymbol.none,
      ];
      final res0 = GameEngine.checkGameState(row0Board);
      expect(res0.winner, equals(PlayerSymbol.X));
      expect(res0.winningLine, equals(WinningLine.row0));
      expect(res0.winningIndices, equals([0, 1, 2]));

      // Row 1
      final row1Board = [
        PlayerSymbol.X,
        PlayerSymbol.none,
        PlayerSymbol.X,
        PlayerSymbol.O,
        PlayerSymbol.O,
        PlayerSymbol.O,
        PlayerSymbol.none,
        PlayerSymbol.none,
        PlayerSymbol.none,
      ];
      final res1 = GameEngine.checkGameState(row1Board);
      expect(res1.winner, equals(PlayerSymbol.O));
      expect(res1.winningLine, equals(WinningLine.row1));
      expect(res1.winningIndices, equals([3, 4, 5]));

      // Row 2
      final row2Board = [
        PlayerSymbol.none,
        PlayerSymbol.none,
        PlayerSymbol.none,
        PlayerSymbol.O,
        PlayerSymbol.none,
        PlayerSymbol.O,
        PlayerSymbol.X,
        PlayerSymbol.X,
        PlayerSymbol.X,
      ];
      final res2 = GameEngine.checkGameState(row2Board);
      expect(res2.winner, equals(PlayerSymbol.X));
      expect(res2.winningLine, equals(WinningLine.row2));
      expect(res2.winningIndices, equals([6, 7, 8]));
    });

    test('Detects vertical win (col0, col1, col2)', () {
      // Col 0
      final col0Board = [
        PlayerSymbol.X,
        PlayerSymbol.O,
        PlayerSymbol.none,
        PlayerSymbol.X,
        PlayerSymbol.O,
        PlayerSymbol.none,
        PlayerSymbol.X,
        PlayerSymbol.none,
        PlayerSymbol.none,
      ];
      final res0 = GameEngine.checkGameState(col0Board);
      expect(res0.winner, equals(PlayerSymbol.X));
      expect(res0.winningLine, equals(WinningLine.col0));
      expect(res0.winningIndices, equals([0, 3, 6]));

      // Col 1
      final col1Board = [
        PlayerSymbol.X,
        PlayerSymbol.O,
        PlayerSymbol.none,
        PlayerSymbol.none,
        PlayerSymbol.O,
        PlayerSymbol.X,
        PlayerSymbol.X,
        PlayerSymbol.O,
        PlayerSymbol.none,
      ];
      final res1 = GameEngine.checkGameState(col1Board);
      expect(res1.winner, equals(PlayerSymbol.O));
      expect(res1.winningLine, equals(WinningLine.col1));
      expect(res1.winningIndices, equals([1, 4, 7]));

      // Col 2
      final col2Board = [
        PlayerSymbol.none,
        PlayerSymbol.O,
        PlayerSymbol.X,
        PlayerSymbol.O,
        PlayerSymbol.none,
        PlayerSymbol.X,
        PlayerSymbol.none,
        PlayerSymbol.O,
        PlayerSymbol.X,
      ];
      final res2 = GameEngine.checkGameState(col2Board);
      expect(res2.winner, equals(PlayerSymbol.X));
      expect(res2.winningLine, equals(WinningLine.col2));
      expect(res2.winningIndices, equals([2, 5, 8]));
    });

    test('Detects diagonal win (diagMain, diagAnti)', () {
      // Diag Main (0, 4, 8)
      final mainBoard = [
        PlayerSymbol.O,
        PlayerSymbol.X,
        PlayerSymbol.none,
        PlayerSymbol.X,
        PlayerSymbol.O,
        PlayerSymbol.none,
        PlayerSymbol.X,
        PlayerSymbol.none,
        PlayerSymbol.O,
      ];
      final mainRes = GameEngine.checkGameState(mainBoard);
      expect(mainRes.winner, equals(PlayerSymbol.O));
      expect(mainRes.winningLine, equals(WinningLine.diagMain));
      expect(mainRes.winningIndices, equals([0, 4, 8]));

      // Diag Anti (2, 4, 6)
      final antiBoard = [
        PlayerSymbol.O,
        PlayerSymbol.none,
        PlayerSymbol.X,
        PlayerSymbol.O,
        PlayerSymbol.X,
        PlayerSymbol.none,
        PlayerSymbol.X,
        PlayerSymbol.none,
        PlayerSymbol.O,
      ];
      final antiRes = GameEngine.checkGameState(antiBoard);
      expect(antiRes.winner, equals(PlayerSymbol.X));
      expect(antiRes.winningLine, equals(WinningLine.diagAnti));
      expect(antiRes.winningIndices, equals([2, 4, 6]));
    });

    test('Detects draw when board is full without a winner', () {
      final drawBoard = [
        PlayerSymbol.X,
        PlayerSymbol.O,
        PlayerSymbol.X,
        PlayerSymbol.X,
        PlayerSymbol.O,
        PlayerSymbol.O,
        PlayerSymbol.O,
        PlayerSymbol.X,
        PlayerSymbol.X,
      ];
      final res = GameEngine.checkGameState(drawBoard);

      expect(res.winner, equals(PlayerSymbol.none));
      expect(res.isDraw, isTrue);
      expect(res.isGameOver, isTrue);
      expect(res.winningLine, equals(WinningLine.none));
      expect(res.winningIndices, isEmpty);
    });
  });

  group('GameEngine - Easy AI', () {
    test('Picks a valid empty cell', () {
      final cells = [
        PlayerSymbol.X,
        PlayerSymbol.O,
        PlayerSymbol.X,
        PlayerSymbol.O,
        PlayerSymbol.none,
        PlayerSymbol.O,
        PlayerSymbol.X,
        PlayerSymbol.X,
        PlayerSymbol.O,
      ];
      final move = GameEngine.getBestMove(
        cells,
        GameDifficulty.easy,
        PlayerSymbol.O,
      );

      expect(move, equals(4));
    });

    test('Returns -1 if no empty cells exist', () {
      final fullBoard = List<PlayerSymbol>.filled(9, PlayerSymbol.X);
      final move = GameEngine.getBestMove(
        fullBoard,
        GameDifficulty.easy,
        PlayerSymbol.O,
      );

      expect(move, equals(-1));
    });
  });

  group('GameEngine - Medium AI', () {
    test('Takes winning move when available', () {
      // AI is O and has indices 3, 4. Index 5 wins row 1.
      final cells = [
        PlayerSymbol.X,
        PlayerSymbol.X,
        PlayerSymbol.none,
        PlayerSymbol.O,
        PlayerSymbol.O,
        PlayerSymbol.none,
        PlayerSymbol.none,
        PlayerSymbol.none,
        PlayerSymbol.none,
      ];
      final move = GameEngine.getBestMove(
        cells,
        GameDifficulty.medium,
        PlayerSymbol.O,
      );

      expect(move, equals(5));
    });

    test('Blocks opponent winning move when opponent is about to win', () {
      // Human is X and has indices 0, 1. AI (O) must block at index 2.
      final cells = [
        PlayerSymbol.X,
        PlayerSymbol.X,
        PlayerSymbol.none,
        PlayerSymbol.none,
        PlayerSymbol.O,
        PlayerSymbol.none,
        PlayerSymbol.none,
        PlayerSymbol.none,
        PlayerSymbol.none,
      ];
      final move = GameEngine.getBestMove(
        cells,
        GameDifficulty.medium,
        PlayerSymbol.O,
      );

      expect(move, equals(2));
    });

    test('Prefers center when available if no win/block', () {
      final cells = List<PlayerSymbol>.filled(9, PlayerSymbol.none);
      final move = GameEngine.getBestMove(
        cells,
        GameDifficulty.medium,
        PlayerSymbol.O,
      );

      expect(move, equals(4));
    });
  });

  group('GameEngine - Hard AI (Minimax)', () {
    test('Takes immediate winning move', () {
      // AI (O) has 0, 4. Move at 8 completes diagonal.
      final cells = [
        PlayerSymbol.O,
        PlayerSymbol.X,
        PlayerSymbol.X,
        PlayerSymbol.none,
        PlayerSymbol.O,
        PlayerSymbol.none,
        PlayerSymbol.none,
        PlayerSymbol.none,
        PlayerSymbol.none,
      ];
      final move = GameEngine.getBestMove(
        cells,
        GameDifficulty.hard,
        PlayerSymbol.O,
      );

      expect(move, equals(8));
    });

    test('Blocks opponent immediate winning move', () {
      // Opponent (X) has 0, 3. AI (O) must block at 6.
      final cells = [
        PlayerSymbol.X,
        PlayerSymbol.O,
        PlayerSymbol.none,
        PlayerSymbol.X,
        PlayerSymbol.none,
        PlayerSymbol.none,
        PlayerSymbol.none,
        PlayerSymbol.none,
        PlayerSymbol.none,
      ];
      final move = GameEngine.getBestMove(
        cells,
        GameDifficulty.hard,
        PlayerSymbol.O,
      );

      expect(move, equals(6));
    });

    test('Full game: Hard AI vs Hard AI always results in a draw', () {
      final cells = List<PlayerSymbol>.filled(9, PlayerSymbol.none);
      PlayerSymbol currentTurn = PlayerSymbol.X;

      while (!GameEngine.checkGameState(cells).isGameOver) {
        final move = GameEngine.getBestMove(
          cells,
          GameDifficulty.hard,
          currentTurn,
        );
        expect(move, isNot(equals(-1)));
        expect(cells[move], equals(PlayerSymbol.none));
        cells[move] = currentTurn;
        currentTurn = currentTurn.opposite;
      }

      final finalState = GameEngine.checkGameState(cells);
      expect(finalState.isDraw, isTrue);
      expect(finalState.winner, equals(PlayerSymbol.none));
    });
  });

  group('Release checklist', () {
    test('A win on the 9th move is reported as a win, not a draw', () {
      const x = PlayerSymbol.X, o = PlayerSymbol.O;
      // X O X / O X O / O X X  -> board full, X wins on the main diagonal
      final cells = [x, o, x, o, x, o, o, x, x];
      final state = GameEngine.checkGameState(cells);
      expect(state.winner, PlayerSymbol.X);
      expect(state.isDraw, isFalse);
    });

    test('Hard AI never loses against every possible human line of play', () {
      var gamesChecked = 0;

      // Explore every human reply at every human turn; AI answers with minimax.
      void explore(
        List<PlayerSymbol> cells,
        PlayerSymbol toMove,
        PlayerSymbol ai,
      ) {
        final state = GameEngine.checkGameState(cells);
        if (state.isGameOver) {
          expect(
            state.winner,
            isNot(ai.opposite),
            reason: 'Human beat the hard AI with board $cells',
          );
          gamesChecked++;
          return;
        }
        if (toMove == ai) {
          final move = GameEngine.getBestMove(
            List.of(cells),
            GameDifficulty.hard,
            ai,
          );
          final next = List.of(cells)..[move] = ai;
          explore(next, ai.opposite, ai);
        } else {
          for (var i = 0; i < 9; i++) {
            if (cells[i] == PlayerSymbol.none) {
              final next = List.of(cells)..[i] = toMove;
              explore(next, ai, ai);
            }
          }
        }
      }

      final empty = List<PlayerSymbol>.filled(9, PlayerSymbol.none);
      // AI plays O while human (X) starts, and AI plays X starting first.
      explore(empty, PlayerSymbol.X, PlayerSymbol.O);
      explore(empty, PlayerSymbol.X, PlayerSymbol.X);
      // Starter alternates between rounds, so also cover O moving first.
      explore(empty, PlayerSymbol.O, PlayerSymbol.O);
      explore(empty, PlayerSymbol.O, PlayerSymbol.X);
      expect(gamesChecked, greaterThan(0));
    });

    test('Medium AI prefers winning over blocking', () {
      const x = PlayerSymbol.X, o = PlayerSymbol.O, n = PlayerSymbol.none;
      // O can win at 2 (top row); X threatens at 5 (middle row).
      final cells = [o, o, n, x, x, n, n, n, n];
      expect(GameEngine.getBestMove(cells, GameDifficulty.medium, o), 2);
    });
  });
}
