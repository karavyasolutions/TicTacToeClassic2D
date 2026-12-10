import 'package:flutter/material.dart';

import '../services/app_services.dart';
import '../theme/app_theme.dart';

class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final services = AppServices.maybeOf(context);
    final themeKey =
        services?.themeNotifier.currentThemeKey ?? AppTheme.bubblegum;
    final gradient = AppTheme.getBackgroundGradient(themeKey);

    return Scaffold(
      appBar: AppBar(
        title: const Text('How to Play ❓'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () {
            services?.soundService.playTapSound();
            Navigator.pop(context);
          },
        ),
      ),
      body: Container(
        decoration: BoxDecoration(gradient: gradient),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const _InstructionCard(
                stepNumber: 1,
                title: 'Step 1: Take Turns!',
                description: 'Pick your symbol (X or O). Take turns with your opponent or the computer to tap any empty cell on the grid.',
                emojiIcon: '👆',
                badgeColor: Color(0xFFFF4081),
                previewGrid: _Step1GridPreview(),
              ),
              const SizedBox(height: 20),
              const _InstructionCard(
                stepNumber: 2,
                title: 'Step 2: Connect 3 in a Row!',
                description: 'Get 3 of your marks in a line (straight horizontally, vertically, or diagonally) to win the round!',
                emojiIcon: '✨',
                badgeColor: Color(0xFF00E5FF),
                previewGrid: _Step2GridPreview(),
              ),
              const SizedBox(height: 20),
              const _InstructionCard(
                stepNumber: 3,
                title: 'Step 3: Block Your Opponent!',
                description: 'Keep your eyes open! Block your opponent before they complete 3 in a row, and plan your strategy!',
                emojiIcon: '🛡️',
                badgeColor: Color(0xFFFF9800),
                previewGrid: _Step3GridPreview(),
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
            cellColor = const Color(0xFF00E5FF).withValues(alpha: 0.3);
          } else if (isHighlighted) {
            cellColor = const Color(0xFFFF9800).withValues(alpha: 0.3);
          }

          Color symbolColor = Colors.grey.shade700;
          if (cellText == 'X') {
            symbolColor = const Color(0xFFFF4081);
          } else if (cellText == 'O') {
            symbolColor = const Color(0xFF00E5FF);
          }

          return Container(
            decoration: BoxDecoration(
              color: cellColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isWinning
                    ? const Color(0xFF00E5FF)
                    : isHighlighted
                    ? const Color(0xFFFF9800)
                    : Colors.grey.shade300,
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
