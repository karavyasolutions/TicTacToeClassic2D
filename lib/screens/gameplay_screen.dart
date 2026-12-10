import 'dart:async';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

import '../domain/board_state.dart';
import '../domain/game_difficulty.dart';
import '../domain/game_engine.dart';
import '../domain/game_mode.dart';
import '../domain/match_config.dart';
import '../domain/match_length.dart';
import '../domain/player_symbol.dart';
import '../services/ad_service.dart';
import '../services/app_services.dart';
import '../services/sound_service.dart';
import '../theme/app_theme.dart';
import '../widgets/confetti_overlay.dart';
import '../widgets/game_board_widget.dart';
import '../widgets/neon_background.dart';
import '../widgets/pause_dialog.dart';
import '../widgets/result_dialog.dart';
import '../widgets/branded_logo_widget.dart';

/// Full interactive Gameplay Controller & Screen.
/// Manages turn state, artificial CPU move delay, score tracking,
/// confetti burst, pause menu, and result modal overlays.
class GameplayScreen extends StatefulWidget {
  final MatchConfig? matchConfig;

  const GameplayScreen({super.key, this.matchConfig});

  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen> {
  static const Duration _cpuDelay = Duration(milliseconds: 500);
  static const Duration _resultDelay = Duration(milliseconds: 700);

  late MatchConfig _config;
  late BoardState _boardState;
  late ConfettiController _confettiController;

  int _player1Score = 0;
  int _player2Score = 0;
  int _drawScore = 0;
  int _currentRound = 1;

  /// Player 1 starts round 1; the starting symbol alternates each round.
  late PlayerSymbol _roundStarter;
  SoundService? _soundService;

  bool _isCpuThinking = false;
  bool _isMatchOver = false;
  bool _isResultDialogOpen = false;
  bool _isPaused = false;

  /// Pending timers. Cancelled on pause / restart / dispose so a stale
  /// computer move or result popup can never land on a new board.
  Timer? _cpuTimer;
  Timer? _resultTimer;

  @override
  void initState() {
    super.initState();
    _config =
        widget.matchConfig ??
        const MatchConfig(
          mode: GameMode.vsComputer,
          player1Name: 'Player 1',
          player2Name: 'Computer',
          player1Symbol: PlayerSymbol.O,
          difficulty: GameDifficulty.medium,
          matchLength: MatchLength.bestOf3,
        );

    _roundStarter = _config.player1Symbol;
    _soundService = AppServices.read(context)?.soundService;
    _boardState = BoardState.initial(startingPlayer: _roundStarter);
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 3),
    );

    // If CPU goes first, trigger AI move
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkCpuTurn();
      _soundService?.startGameMusic();
    });
  }

  @override
  void dispose() {
    _cpuTimer?.cancel();
    _resultTimer?.cancel();
    _soundService?.stopGameMusic();
    _confettiController.dispose();
    super.dispose();
  }

  bool get _isInputLocked =>
      _isCpuThinking ||
      _isPaused ||
      _isResultDialogOpen ||
      _boardState.isGameOver ||
      _isMatchOver;

  /// True while a match is under way and leaving would lose progress.
  bool get _hasMatchInProgress =>
      !_isMatchOver &&
      (_currentRound > 1 ||
          _boardState.cells.any((c) => c != PlayerSymbol.none));

  void _checkCpuTurn() {
    if (!mounted) return;
    if (_config.mode == GameMode.vsComputer &&
        _boardState.currentPlayer == _config.player2Symbol &&
        !_boardState.isGameOver &&
        !_isMatchOver &&
        !_isPaused &&
        _cpuTimer == null) {
      setState(() => _isCpuThinking = true);
      _cpuTimer = Timer(_cpuDelay, _makeCpuMove);
    }
  }

  void _cancelCpuMove() {
    _cpuTimer?.cancel();
    _cpuTimer = null;
    _isCpuThinking = false;
  }

  void _makeCpuMove() {
    _cpuTimer = null;
    if (!mounted || _isPaused || _boardState.isGameOver || _isMatchOver) {
      if (mounted) setState(() => _isCpuThinking = false);
      return;
    }

    final cpuMove = GameEngine.getBestMove(
      List<PlayerSymbol>.from(_boardState.cells),
      _config.difficulty,
      _config.player2Symbol,
    );

    if (cpuMove == -1) {
      setState(() => _isCpuThinking = false);
      return;
    }

    final services = AppServices.maybeOf(context);
    services?.soundService.playMoveSound();
    services?.soundService.vibrateMove();

    setState(() {
      _isCpuThinking = false;
      _applyMove(cpuMove, _config.player2Symbol);
    });

    _handleRoundEndIfNeeded();
  }

  /// Places [symbol] at [index], then checks the 8 lines before the draw
  /// (so a win on the 9th move is never reported as a draw).
  void _applyMove(int index, PlayerSymbol symbol) {
    final newCells = List<PlayerSymbol>.from(_boardState.cells);
    newCells[index] = symbol;
    final stateCheck = GameEngine.checkGameState(newCells);
    _boardState = BoardState(
      cells: newCells,
      currentPlayer: symbol.opposite,
      winner: stateCheck.winner,
      isDraw: stateCheck.isDraw,
      winningLine: stateCheck.winningLine,
      winningIndices: stateCheck.winningIndices,
    );
  }

  void _handleCellTap(int index) {
    if (_isInputLocked || _boardState.cells[index] != PlayerSymbol.none) {
      return;
    }
    // In vs-computer mode, the human may only play their own symbol.
    if (_config.mode == GameMode.vsComputer &&
        _boardState.currentPlayer != _config.player1Symbol) {
      return;
    }

    final services = AppServices.maybeOf(context);
    services?.soundService.playMoveSound();
    services?.soundService.vibrateMove();

    setState(() => _applyMove(index, _boardState.currentPlayer));

    if (_boardState.isGameOver) {
      _handleRoundEndIfNeeded();
    } else {
      _checkCpuTurn();
    }
  }

  void _handleRoundEndIfNeeded() {
    if (!_boardState.isGameOver) return;

    final services = AppServices.maybeOf(context);

    _soundService?.stopGameMusic();
    setState(() {
      if (_boardState.winner != PlayerSymbol.none) {
        if (_boardState.winner == _config.player1Symbol) {
          services?.soundService.playVictorySound();
        } else {
          services?.soundService.playLossSound();
        }
        services?.soundService.vibrateWin();
        _confettiController.play();

        if (_boardState.winner == _config.player1Symbol) {
          _player1Score++;
        } else {
          _player2Score++;
        }
      } else {
        services?.soundService.playDrawSound();
        _drawScore++;
      }

      // Draws don't count as a round win: the match is only decided once a
      // player reaches the target (1 / 2 / 3 wins).
      final targetWins = _config.matchLength.targetWins;
      if (_player1Score >= targetWins || _player2Score >= targetWins) {
        _isMatchOver = true;
      }
    });

    // Statistics are updated exactly once per finished round.
    _recordRoundStats();

    _resultTimer?.cancel();
    _resultTimer = Timer(_resultDelay, () {
      _resultTimer = null;
      if (mounted) _showResultOverlay();
    });
  }

  Future<void> _recordRoundStats() async {
    final prefs = AppServices.maybeOf(context)?.preferencesService;
    if (prefs == null) return;

    final winner = _boardState.winner;
    if (_config.mode == GameMode.vsComputer) {
      if (winner == _config.player1Symbol) {
        await prefs.recordWin(_config.mode, difficulty: _config.difficulty);
      } else if (winner == _config.player2Symbol) {
        await prefs.recordLoss(_config.mode, difficulty: _config.difficulty);
      } else {
        await prefs.recordDraw(_config.mode, difficulty: _config.difficulty);
      }
    } else {
      if (winner != PlayerSymbol.none) {
        await prefs.recordWin(_config.mode);
      } else {
        await prefs.recordDraw(_config.mode);
      }
    }
  }

  Future<void> _showResultOverlay() async {
    if (_isResultDialogOpen) return;
    setState(() => _isResultDialogOpen = true);

    final action = await ResultDialog.show(
      context,
      matchConfig: _config,
      boardState: _boardState,
      player1Score: _player1Score,
      player2Score: _player2Score,
      drawScore: _drawScore,
      currentRound: _currentRound,
      isMatchOver: _isMatchOver,
    );

    if (!mounted) return;

    // Full-screen video ad after every finished game (round), once the
    // player has seen the result. Input stays locked while it shows.
    await AdService.instance.maybeShowInterstitial();
    if (!mounted) return;

    setState(() => _isResultDialogOpen = false);

    switch (action) {
      case ResultDialogAction.nextRound:
        _startNextRound();
        break;
      case ResultDialogAction.rematch:
        _restartMatch();
        break;
      case ResultDialogAction.home:
      default:
        Navigator.pop(context);
        break;
    }
  }

  void _startNextRound() {
    setState(() {
      _cancelCpuMove();
      _currentRound++;
      _roundStarter = _roundStarter.opposite;
      _boardState = BoardState.initial(startingPlayer: _roundStarter);
    });
    _soundService?.startGameMusic();
    _checkCpuTurn();
  }

  void _restartMatch() {
    _resultTimer?.cancel();
    _resultTimer = null;
    setState(() {
      _cancelCpuMove();
      _currentRound = 1;
      _player1Score = 0;
      _player2Score = 0;
      _drawScore = 0;
      _isMatchOver = false;
      _roundStarter = _config.player1Symbol;
      _boardState = BoardState.initial(startingPlayer: _roundStarter);
    });
    _soundService?.startGameMusic();
    _checkCpuTurn();
  }

  Future<void> _openPauseDialog() async {
    // Board is locked and a result popup is on its way; nothing to pause.
    if (_boardState.isGameOver || _isResultDialogOpen || _isPaused) return;

    final services = AppServices.maybeOf(context);
    services?.soundService.playTapSound();

    // Block input and cancel any pending computer move.
    _soundService?.stopGameMusic();
    setState(() {
      _isPaused = true;
      _cancelCpuMove();
    });

    final action = await PauseDialog.show(context);
    if (!mounted) return;
    setState(() => _isPaused = false);

    switch (action) {
      case PauseDialogAction.restartMatch:
        _restartMatch();
        break;
      case PauseDialogAction.quit:
        Navigator.pop(context);
        break;
      case PauseDialogAction.resume:
      default:
        // Restart the computer's move if it was its turn.
        _soundService?.startGameMusic();
        _checkCpuTurn();
        break;
    }
  }

  /// Back arrow / system back: confirm before abandoning a match.
  Future<void> _handleBack() async {
    if (_isPaused || _isResultDialogOpen) return;
    if (!_hasMatchInProgress) {
      Navigator.pop(context);
      return;
    }
    // Reuse the pause menu, which already confirms before quitting.
    await _openPauseDialog();
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isTabletOrLandscape =
        mediaQuery.size.width >= 600 ||
        mediaQuery.orientation == Orientation.landscape;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: ConfettiOverlay(
        controller: _confettiController,
        child: NeonBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            bottomNavigationBar: const BannerAdWidget(),
            body: SafeArea(
              child: Column(
                children: [
                  // Header Bar with Player Scores and Pause Button
                  _buildHeaderBar(context),

                  const SizedBox(height: 8),

                  // Main Gameplay Area (Responsive)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: isTabletOrLandscape
                          ? _buildTabletLayout(context)
                          : _buildPhoneLayout(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Top Header Bar with Player Badges, Current Scores, & Pause Button
  Widget _buildHeaderBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              _buildHeaderButton(
                icon: Icons.arrow_back_ios_new_rounded,
                tooltip: 'Back',
                onPressed: () {
                  AppServices.maybeOf(context)?.soundService.playTapSound();
                  _handleBack();
                },
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppTheme.cosmicPrimary,
                      Color(0xFF8A3DEB),
                      AppTheme.cosmicSecondary,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.cosmicPrimary.withValues(alpha: 0.35),
                      blurRadius: 14,
                    ),
                  ],
                ),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: AppTheme.cosmicCard,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const BrandedLogoWidget(size: 32),
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  AppTheme.cosmicPrimary,
                  Color(0xFF763CFA),
                  AppTheme.cosmicSecondary,
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.cosmicPrimary.withValues(alpha: 0.25),
                  blurRadius: 14,
                ),
              ],
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppTheme.cosmicCard,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Text(
                'Round $_currentRound - First to ${_config.matchLength.targetWins}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          _buildHeaderButton(
            icon: Icons.pause_rounded,
            tooltip: 'Pause Game',
            onPressed: _openPauseDialog,
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: 52,
      height: 52,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.cosmicPrimary, AppTheme.cosmicSecondary],
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.cosmicPrimary.withValues(alpha: 0.3),
            blurRadius: 14,
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppTheme.cosmicCard,
        ),
        child: IconButton(
          icon: Icon(icon, color: Colors.white, size: 22),
          onPressed: onPressed,
          tooltip: tooltip,
        ),
      ),
    );
  }

  /// Status Banner showing current player turn or game outcome
  Widget _buildStatusBanner(BuildContext context) {
    final theme = Theme.of(context);
    final String statusText;
    final Color bannerColor;
    String? turnName;
    String? turnSymbol;

    if (_isCpuThinking) {
      statusText = '🤖 ${_config.player2Name} is thinking...';
      bannerColor = AppTheme.cosmicPrimary;
    } else if (_boardState.isGameOver) {
      if (_boardState.winner == _config.player1Symbol) {
        statusText = '🎉 ${_config.player1Name} Wins!';
        bannerColor = _config.player1Symbol.color;
      } else if (_boardState.winner == _config.player2Symbol) {
        statusText = '🤖 ${_config.player2Name} Wins!';
        bannerColor = _config.player2Symbol.color;
      } else {
        statusText = '🤝 Round Drawn!';
        bannerColor = theme.colorScheme.secondary;
      }
    } else {
      final isP1Turn = _boardState.currentPlayer == _config.player1Symbol;
      turnName = isP1Turn ? _config.player1Name : _config.player2Name;
      turnSymbol = _boardState.currentPlayer.displayString;
      statusText = '';
      bannerColor = _boardState.currentPlayer.color;
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 370),
        child: Container(
          padding: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                AppTheme.cosmicPrimary,
                Color(0xFF763CFA),
                AppTheme.cosmicSecondary,
              ],
            ),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: AppTheme.cosmicPrimary.withValues(alpha: 0.28),
                blurRadius: 18,
                offset: const Offset(-2, 4),
              ),
              BoxShadow(
                color: AppTheme.cosmicSecondary.withValues(alpha: 0.2),
                blurRadius: 18,
                offset: const Offset(2, 4),
              ),
            ],
          ),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.cosmicBoardSurface,
              borderRadius: BorderRadius.circular(27),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_isCpuThinking)
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(bannerColor),
                      ),
                    ),
                  )
                else if (turnName != null)
                  const Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: Icon(
                      Icons.bolt_rounded,
                      color: Color(0xFFFFC400),
                      size: 28,
                    ),
                  ),
                Flexible(
                  child: turnName != null
                      ? Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: '$turnName’s Turn (',
                                style: const TextStyle(color: Colors.white),
                              ),
                              TextSpan(
                                text: turnSymbol,
                                style: TextStyle(
                                  color: bannerColor,
                                  fontWeight: FontWeight.w900,
                                  shadows: [
                                    Shadow(
                                      color: bannerColor.withValues(alpha: 0.8),
                                      blurRadius: 10,
                                    ),
                                  ],
                                ),
                              ),
                              const TextSpan(
                                text: ')',
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        )
                      : Text(
                          statusText,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Score Display Card for P1 and P2 / CPU
  Widget _buildScoreTracker(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildPlayerCard(
            context,
            name: _config.player1Name,
            symbol: _config.player1Symbol,
            score: _player1Score,
            isCurrentTurn:
                !_boardState.isGameOver &&
                _boardState.currentPlayer == _config.player1Symbol,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildPlayerCard(
            context,
            name: _config.player2Name,
            symbol: _config.player2Symbol,
            score: _player2Score,
            isCurrentTurn:
                !_boardState.isGameOver &&
                _boardState.currentPlayer == _config.player2Symbol,
          ),
        ),
      ],
    );
  }

  Widget _buildPlayerCard(
    BuildContext context, {
    required String name,
    required PlayerSymbol symbol,
    required int score,
    required bool isCurrentTurn,
  }) {
    final theme = Theme.of(context);
    final cardColor = symbol.color;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            cardColor.withValues(alpha: isCurrentTurn ? 0.32 : 0.2),
            AppTheme.cosmicBoardSurface,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: cardColor.withValues(alpha: isCurrentTurn ? 1 : 0.72),
          width: isCurrentTurn ? 2.5 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: cardColor.withValues(alpha: isCurrentTurn ? 0.38 : 0.16),
            blurRadius: isCurrentTurn ? 16 : 10,
            spreadRadius: isCurrentTurn ? 1 : 0,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: cardColor.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    symbol.displayString,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: cardColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  name,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '$score',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              color: cardColor,
            ),
          ),
        ],
      ),
    );
  }

  /// Phone Layout: Stacked vertically
  Widget _buildPhoneLayout(BuildContext context) {
    return Column(
      children: [
        _buildScoreTracker(context),
        const SizedBox(height: 16),
        _buildStatusBanner(context),
        const SizedBox(height: 16),
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: GameBoardWidget(
                cells: _boardState.cells,
                currentPlayer: _boardState.currentPlayer,
                winningLine: _boardState.winningLine,
                winningIndices: _boardState.winningIndices,
                isLocked: _isInputLocked,
                onCellTap: _handleCellTap,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Tablet / Landscape Layout: Side-by-side
  Widget _buildTabletLayout(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 4,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildScoreTracker(context),
              const SizedBox(height: 24),
              _buildStatusBanner(context),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.pause_circle_filled_rounded),
                  label: const Text(
                    'Pause Game',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  onPressed: _openPauseDialog,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 32),
        Expanded(
          flex: 5,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 450),
              child: GameBoardWidget(
                cells: _boardState.cells,
                currentPlayer: _boardState.currentPlayer,
                winningLine: _boardState.winningLine,
                winningIndices: _boardState.winningIndices,
                isLocked: _isInputLocked,
                onCellTap: _handleCellTap,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
