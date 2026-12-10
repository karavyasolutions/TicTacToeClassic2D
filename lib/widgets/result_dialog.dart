import 'package:flutter/material.dart';

import '../domain/board_state.dart';
import '../domain/game_mode.dart';
import '../domain/match_config.dart';
import '../domain/player_symbol.dart';
import '../services/app_services.dart';

enum ResultDialogAction { nextRound, rematch, home }

/// Modal overlay presented at the end of each round or overall match.
/// Displays round winner banner, match score tracker, and action buttons.
class ResultDialog extends StatelessWidget {
  final MatchConfig matchConfig;
  final BoardState boardState;
  final int player1Score;
  final int player2Score;
  final int drawScore;
  final int currentRound;
  final bool isMatchOver;

  const ResultDialog({
    super.key,
    required this.matchConfig,
    required this.boardState,
    required this.player1Score,
    required this.player2Score,
    required this.drawScore,
    required this.currentRound,
    required this.isMatchOver,
  });

  static Future<ResultDialogAction?> show(
    BuildContext context, {
    required MatchConfig matchConfig,
    required BoardState boardState,
    required int player1Score,
    required int player2Score,
    required int drawScore,
    required int currentRound,
    required bool isMatchOver,
  }) {
    return showDialog<ResultDialogAction>(
      context: context,
      barrierDismissible: false,
      builder: (context) => ResultDialog(
        matchConfig: matchConfig,
        boardState: boardState,
        player1Score: player1Score,
        player2Score: player2Score,
        drawScore: drawScore,
        currentRound: currentRound,
        isMatchOver: isMatchOver,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final services = AppServices.maybeOf(context);

    // Determine Banner Header
    final PlayerSymbol winnerSymbol = boardState.winner;
    final String bannerTitle;
    final String bannerSubtitle;
    final Color bannerColor;

    if (winnerSymbol == matchConfig.player1Symbol) {
      bannerTitle = '🎉 ${matchConfig.player1Name} Wins!';
      bannerSubtitle = 'Round $currentRound Victor';
      bannerColor = matchConfig.player1Symbol.color;
    } else if (winnerSymbol == matchConfig.player2Symbol) {
      if (matchConfig.mode == GameMode.vsComputer) {
        bannerTitle = '🤖 ${matchConfig.player2Name} Wins!';
      } else {
        bannerTitle = '🎉 ${matchConfig.player2Name} Wins!';
      }
      bannerSubtitle = 'Round $currentRound Victor';
      bannerColor = matchConfig.player2Symbol.color;
    } else {
      bannerTitle = '🤝 Round Drawn!';
      bannerSubtitle = 'No points awarded this round';
      bannerColor = theme.colorScheme.secondary;
    }

    // Match Champion Text if match is completed
    String? championText;
    if (isMatchOver) {
      if (player1Score > player2Score) {
        championText = '🏆 Match Champion: ${matchConfig.player1Name}!';
      } else if (player2Score > player1Score) {
        championText = '🏆 Match Champion: ${matchConfig.player2Name}!';
      } else {
        championText = '🤝 Match Tied Overall!';
      }
    }

    return Dialog(
      backgroundColor: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: BorderSide(
          color: theme.colorScheme.primary.withValues(alpha: 0.5),
          width: 2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Winner Banner Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: bannerColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: bannerColor.withValues(alpha: 0.5),
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    bannerTitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    bannerSubtitle,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: bannerColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Match Champion Banner if overall match is over
            if (championText != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      theme.colorScheme.primary,
                      theme.colorScheme.secondary,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  championText,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Match Score Tracker Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.5,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  Text(
                    'Match Score Tracker (${matchConfig.matchLength.displayName})',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _ScoreTile(
                        name: matchConfig.player1Name,
                        symbol: matchConfig.player1Symbol,
                        score: player1Score,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Draws: $drawScore',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      _ScoreTile(
                        name: matchConfig.player2Name,
                        symbol: matchConfig.player2Symbol,
                        score: player2Score,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Action Buttons
            if (!isMatchOver) ...[
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.arrow_forward_rounded, size: 24),
                  label: const Text(
                    'Next Round',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  onPressed: () {
                    services?.soundService.playTapSound();
                    Navigator.pop(context, ResultDialogAction.nextRound);
                  },
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.refresh_rounded, size: 22),
                  label: const Text(
                    'Rematch',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  onPressed: () {
                    services?.soundService.playTapSound();
                    Navigator.pop(context, ResultDialogAction.rematch);
                  },
                ),
              ),
            ] else ...[
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.refresh_rounded, size: 24),
                  label: const Text(
                    'Rematch',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  onPressed: () {
                    services?.soundService.playTapSound();
                    Navigator.pop(context, ResultDialogAction.rematch);
                  },
                ),
              ),
            ],

            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: TextButton.icon(
                icon: const Icon(Icons.home_rounded, size: 22),
                label: const Text(
                  'Home Menu',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                onPressed: () {
                  services?.soundService.playTapSound();
                  Navigator.pop(context, ResultDialogAction.home);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreTile extends StatelessWidget {
  final String name;
  final PlayerSymbol symbol;
  final int score;

  const _ScoreTile({
    required this.name,
    required this.symbol,
    required this.score,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              symbol.displayString,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: symbol.color,
              ),
            ),
            const SizedBox(width: 4),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 80),
              child: Text(
                name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '$score',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: symbol.color,
          ),
        ),
      ],
    );
  }
}
