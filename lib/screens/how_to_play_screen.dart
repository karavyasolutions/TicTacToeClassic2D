import 'package:flutter/material.dart';

import '../domain/player_symbol.dart';
import '../services/app_services.dart';
import '../widgets/branded_logo_widget.dart';
import '../widgets/neon_background.dart';

class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = AppServices.maybeOf(context);
    final theme = Theme.of(context);

    return NeonBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Row(
            children: [
              BrandedLogoWidget(size: 28),
              SizedBox(width: 12),
              Text('How to Play ❓'),
            ],
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () {
              services?.soundService.playTapSound();
              Navigator.pop(context);
            },
          ),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _InstructionCard(
                stepNumber: 1,
                title: 'Step 1: Take Turns!',
                description: 'Pick your symbol (X or O). Take turns with your opponent or the computer to tap any empty cell on the grid.',
                emojiIcon: '👆',
                badgeColor: theme.colorScheme.secondary,
                previewGrid: const _Step1GridPreview(),
              ),
              const SizedBox(height: 20),
              _InstructionCard(
                stepNumber: 2,
                title: 'Step 2: Connect 3 in a Row!',
                description: 'Get 3 of your marks in a line (straight horizontally, vertically, or diagonally) to win the round!',
                emojiIcon: '✨',
                badgeColor: theme.colorScheme.primary,
                previewGrid: const _Step2GridPreview(),
              ),
              const SizedBox(height: 20),
              _InstructionCard(
                stepNumber: 3,
                title: 'Step 3: Block Your Opponent!',
                description: 'Keep your eyes open! Block your opponent before they complete 3 in a row, and plan your strategy!',
                emojiIcon: '🛡️',
                badgeColor: theme.colorScheme.secondary,
                previewGrid: const _Step3GridPreview(),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _InstructionCard extends StatelessWidget {
  final int stepNumber;
  final String title;
  final String description;
  final String emojiIcon;
  final Color badgeColor;
  final Widget previewGrid;

  const _InstructionCard({
    required this.stepNumber,
    required this.title,
    required this.description,
    required this.emojiIcon,
    required this.badgeColor,
    required this.previewGrid,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(emojiIcon, style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 6),
                      Text(
                        'STEP $stepNumber',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              description,
              style: TextStyle(
                fontSize: 15,
                height: 1.4,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            Center(child: previewGrid),
          ],
        ),
      ),
    );
  }
}

class _Step1GridPreview extends StatelessWidget {
  const _Step1GridPreview();

  @override
  Widget build(BuildContext context) {
    return const _MiniBoard(
      cells: ['X', '', '', '', 'O', '', '', '', 'X'],
      highlightIndex: 8,
    );
  }
}

class _Step2GridPreview extends StatelessWidget {
  const _Step2GridPreview();

  @override
  Widget build(BuildContext context) {
    return const _MiniBoard(
      cells: ['X', 'X', 'X', 'O', 'O', '', '', '', ''],
      winningLineIndices: [0, 1, 2],
    );
  }
}

class _Step3GridPreview extends StatelessWidget {
  const _Step3GridPreview();

  @override
  Widget build(BuildContext context) {
    return const _MiniBoard(
      cells: ['O', 'O', 'X', '', 'X', '', 'X', '', ''],
      highlightIndex: 2,
    );
  }
}

class _MiniBoard extends StatelessWidget {
  final List<String> cells;
  final int? highlightIndex;
  final List<int>? winningLineIndices;

  const _MiniBoard({
    required this.cells,
    this.highlightIndex,
    this.winningLineIndices,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: 180,
      height: 180,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
          width: 2,
        ),
      ),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 6,
          mainAxisSpacing: 6,
        ),
        itemCount: 9,
        itemBuilder: (context, index) {
          final cellText = cells[index];
          final isWinning = winningLineIndices?.contains(index) ?? false;
          final isHighlighted = highlightIndex == index;

          Color cellColor = Theme.of(context).cardTheme.color ?? Colors.white;
          if (isWinning) {
            cellColor = Theme.of(context).colorScheme.primary
                .withValues(alpha: 0.3);
          } else if (isHighlighted) {
            cellColor = Theme.of(context).colorScheme.secondary
                .withValues(alpha: 0.3);
          }

          Color symbolColor = Colors.grey.shade700;
          if (cellText == 'X') {
            symbolColor = PlayerSymbol.X.color;
          } else if (cellText == 'O') {
            symbolColor = PlayerSymbol.O.color;
          }

          return Container(
            decoration: BoxDecoration(
              color: cellColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isWinning
                    ? theme.colorScheme.primary
                    : isHighlighted
                    ? theme.colorScheme.secondary
                    : theme.colorScheme.onSurface.withValues(alpha: 0.2),
                width: isWinning || isHighlighted ? 2 : 1,
              ),
            ),
            child: Center(
              child: Text(
                cellText,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: symbolColor,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
