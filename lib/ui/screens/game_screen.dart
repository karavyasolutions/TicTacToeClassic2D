import 'dart:async';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

import '../../domain/board_state.dart';
import '../../domain/game_difficulty.dart';
import '../../domain/game_engine.dart';
import '../../domain/game_mode.dart';
import '../../domain/player_symbol.dart';
import '../../services/preferences_service.dart';
import '../../services/sound_service.dart';

class GameScreen extends StatefulWidget {
  final GameMode mode;
  final GameDifficulty? difficulty;
  final PreferencesService prefsService;
  final SoundService soundService;

  const GameScreen({
    super.key,
    required this.mode,
    this.difficulty,
    required this.prefsService,
    required this.soundService,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late BoardState _boardState;
  late ConfettiController _confettiController;
  bool _isAiThinking = false;

  @override
  void initState() {
    super.initState();
    _boardState = BoardState.initial();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _handleCellTap(int index) {
    if (_boardState.isGameOver ||
        _boardState.cells[index] != PlayerSymbol.none ||
        _isAiThinking) {
      return;
    }

    widget.soundService.playTapSound();
    widget.soundService.vibrateMove();

    setState(() {
      final newCells = List<PlayerSymbol>.from(_boardState.cells);
      newCells[index] = _boardState.currentPlayer;

      final stateCheck = GameEngine.checkGameState(newCells);

      _boardState = BoardState(
        cells: newCells,
        currentPlayer: _boardState.currentPlayer.opposite,
        winner: stateCheck.winner,
        isDraw: stateCheck.isDraw,
        winningLine: stateCheck.winningLine,
        winningIndices: stateCheck.winningIndices,
      );
    });

    _checkGameOverAction();

    // If VS AI mode and game is not over, let AI make a move
    if (!_boardState.isGameOver &&
        widget.mode == GameMode.vsComputer &&
        _boardState.currentPlayer == PlayerSymbol.O) {
      _makeAiMove();
    }
  }

  Future<void> _makeAiMove() async {
    setState(() => _isAiThinking = true);

    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted || _boardState.isGameOver) {
      setState(() => _isAiThinking = false);
      return;
    }

    final aiMove = GameEngine.getBestMove(
      _boardState.cells,
      widget.difficulty ?? GameDifficulty.medium,
      PlayerSymbol.O,
    );

    if (aiMove != -1) {
      widget.soundService.playMoveSound();
      widget.soundService.vibrateMove();

      setState(() {
        final newCells = List<PlayerSymbol>.from(_boardState.cells);
        newCells[aiMove] = PlayerSymbol.O;

        final stateCheck = GameEngine.checkGameState(newCells);

        _boardState = BoardState(
          cells: newCells,
          currentPlayer: PlayerSymbol.X,
          winner: stateCheck.winner,
          isDraw: stateCheck.isDraw,
          winningLine: stateCheck.winningLine,
          winningIndices: stateCheck.winningIndices,
        );
      });

      _checkGameOverAction();
    }

    setState(() => _isAiThinking = false);
  }

  void _checkGameOverAction() {
    if (_boardState.isGameOver) {
      if (_boardState.winner != PlayerSymbol.none) {
        widget.soundService.playVictorySound();
        widget.soundService.vibrateWin();
        _confettiController.play();

        if (widget.mode == GameMode.vsComputer) {
          if (_boardState.winner == PlayerSymbol.X) {
            widget.prefsService.recordWin(
              widget.mode,
              difficulty: widget.difficulty,
            );
          } else {
            widget.prefsService.recordLoss(
              widget.mode,
              difficulty: widget.difficulty,
            );
          }
        } else {
          widget.prefsService.recordWin(widget.mode);
        }
      } else if (_boardState.isDraw) {
        widget.soundService.playDrawSound();
        widget.prefsService.recordDraw(
          widget.mode,
          difficulty: widget.difficulty,
        );
      }
    }
  }

  void _resetGame() {
    widget.soundService.playTapSound();
    setState(() {
      _boardState = BoardState.initial();
      _isAiThinking = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final modeTitle = widget.mode == GameMode.vsPlayer
        ? '2 Players'
        : 'VS AI (${widget.difficulty?.name.toUpperCase() ?? 'MEDIUM'})';

    return Scaffold(
      appBar: AppBar(
        title: Text(modeTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _resetGame,
            tooltip: 'Restart Game',
          ),
        ],
      ),
      body: Stack(
        alignment: Alignment.center,
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildStatusHeader(theme),
                  const SizedBox(height: 32),
                  AspectRatio(
                    aspectRatio: 1.0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest
                            .withOpacity(0.5),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(12),
                      child: GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              crossAxisSpacing: 8,
                              mainAxisSpacing: 8,
                            ),
                        itemCount: 9,
                        itemBuilder: (context, index) {
                          final symbol = _boardState.cells[index];
                          final isWinningCell = _boardState.winningIndices
                              .contains(index);

                          return GestureDetector(
                            onTap: () => _handleCellTap(index),
                            child: Container(
                              decoration: BoxDecoration(
                                color: isWinningCell
                                    ? theme.colorScheme.primary.withOpacity(0.3)
                                    : theme.colorScheme.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: isWinningCell
                                    ? Border.all(
                                        color: theme.colorScheme.primary,
                                        width: 2,
                                      )
                                    : null,
                              ),
                              child: Center(
                                child: Text(
                                  symbol == PlayerSymbol.none
                                      ? ''
                                      : symbol == PlayerSymbol.X
                                      ? 'X'
                                      : 'O',
                                  style: TextStyle(
                                    fontSize: 48,
                                    fontWeight: FontWeight.bold,
                                    color: symbol == PlayerSymbol.X
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.secondary,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  if (_boardState.isGameOver)
                    ElevatedButton.icon(
                      onPressed: _resetGame,
                      icon: const Icon(Icons.replay),
                      label: const Text('Play Again'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                        textStyle: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  else if (_isAiThinking)
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'AI is thinking...',
                          style: TextStyle(fontStyle: FontStyle.italic),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [
              Colors.green,
              Colors.blue,
              Colors.pink,
              Colors.orange,
              Colors.purple,
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusHeader(ThemeData theme) {
    String text;
    if (_boardState.winner != PlayerSymbol.none) {
      text = widget.mode == GameMode.vsComputer
          ? (_boardState.winner == PlayerSymbol.X
                ? 'You Won! 🎉'
                : 'AI Won! 🤖')
          : 'Player ${_boardState.winner.name} Wins! 🎉';
    } else if (_boardState.isDraw) {
      text = "It's a Draw! 🤝";
    } else {
      text = widget.mode == GameMode.vsComputer
          ? (_boardState.currentPlayer == PlayerSymbol.X
                ? 'Your Turn (X)'
                : "AI's Turn (O)")
          : 'Turn: Player ${_boardState.currentPlayer.name}';
    }

    return Text(
      text,
      style: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: theme.colorScheme.onSurface,
      ),
      textAlign: TextAlign.center,
    );
  }
}
