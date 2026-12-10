import 'package:flutter/material.dart';

import '../domain/player_symbol.dart';
import '../domain/winning_line.dart';
import '../services/app_services.dart';
import 'cell_mark_widget.dart';

/// 3x3 Interactive Gameplay Board Widget.
/// Renders grid cells, handles cell taps with audio/haptics,
/// animates winning line strike, and applies pulsing glow on winning cells.
class GameBoardWidget extends StatefulWidget {
  final List<PlayerSymbol> cells;
  final PlayerSymbol currentPlayer;
  final WinningLine winningLine;
  final List<int> winningIndices;
  final bool isLocked;
  final ValueChanged<int> onCellTap;

  const GameBoardWidget({
    super.key,
    required this.cells,
    required this.currentPlayer,
    this.winningLine = WinningLine.none,
    this.winningIndices = const [],
    this.isLocked = false,
    required this.onCellTap,
  });

  @override
  State<GameBoardWidget> createState() => _GameBoardWidgetState();
}

class _GameBoardWidgetState extends State<GameBoardWidget>
    with TickerProviderStateMixin {
  late AnimationController _lineController;
  late Animation<double> _lineAnimation;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _lineController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _lineAnimation = CurvedAnimation(
      parent: _lineController,
      curve: Curves.easeOutCubic,
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    if (widget.winningLine != WinningLine.none) {
      _lineController.forward();
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(GameBoardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.winningLine != widget.winningLine) {
      if (widget.winningLine == WinningLine.none) {
        _lineController.reset();
        _pulseController.stop();
        _pulseController.reset();
      } else {
        _lineController.forward(from: 0.0);
        _pulseController.repeat(reverse: true);
      }
    }
  }

  @override
  void dispose() {
    _lineController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _handleTap(int index) {
    if (widget.isLocked || widget.cells[index] != PlayerSymbol.none) {
      return;
    }
    final services = AppServices.maybeOf(context);
    services?.soundService.playMoveSound();
    services?.soundService.vibrateMove();

    widget.onCellTap(index);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    // Determine line color from winner or theme accent
    final lineColor = widget.winningIndices.isNotEmpty
        ? widget.cells[widget.winningIndices.first].color
        : primaryColor;

    return AspectRatio(
      aspectRatio: 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: primaryColor.withValues(alpha: 0.3),
            width: 3,
          ),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withValues(alpha: 0.15),
              blurRadius: 20,
              spreadRadius: 2,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Stack(
          children: [
            // 3x3 Grid of Cells
            GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: 9,
              itemBuilder: (context, index) {
                final symbol = widget.cells[index];
                final isWinningCell = widget.winningIndices.contains(index);

                return AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    final scale = isWinningCell ? _pulseAnimation.value : 1.0;
                    return Transform.scale(
                      scale: scale,
                      child: GestureDetector(
                        onTap: () => _handleTap(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: isWinningCell
                                ? symbol.color.withValues(alpha: 0.25)
                                : theme.colorScheme.surfaceContainerHighest
                                      .withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isWinningCell
                                  ? symbol.color
                                  : primaryColor.withValues(alpha: 0.15),
                              width: isWinningCell ? 3 : 1.5,
                            ),
                            boxShadow: isWinningCell
                                ? [
                                    BoxShadow(
                                      color: symbol.color.withValues(
                                        alpha: 0.5,
                                      ),
                                      blurRadius: 12,
                                      spreadRadius: 2,
                                    ),
                                  ]
                                : [],
                          ),
                          child: Center(child: CellMarkWidget(symbol: symbol)),
                        ),
                      ),
                    );
                  },
                );
              },
            ),

            // Animated Winning Strike Line Painter
            if (widget.winningLine != WinningLine.none)
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _lineAnimation,
                    builder: (context, child) {
                      return CustomPaint(
                        painter: WinningLinePainter(
                          line: widget.winningLine,
                          progress: _lineAnimation.value,
                          color: lineColor,
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// CustomPainter for the animated glowing strike line across winning 3 cells.
class WinningLinePainter extends CustomPainter {
  final WinningLine line;
  final double progress;
  final Color color;

  WinningLinePainter({
    required this.line,
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (line == WinningLine.none || progress <= 0) return;

    final cellW = size.width / 3;
    final cellH = size.height / 3;

    late Offset start;
    late Offset end;

    switch (line) {
      case WinningLine.row0:
        start = Offset(cellW * 0.2, cellH * 0.5);
        end = Offset(size.width - cellW * 0.2, cellH * 0.5);
        break;
      case WinningLine.row1:
        start = Offset(cellW * 0.2, cellH * 1.5);
        end = Offset(size.width - cellW * 0.2, cellH * 1.5);
        break;
      case WinningLine.row2:
        start = Offset(cellW * 0.2, cellH * 2.5);
        end = Offset(size.width - cellW * 0.2, cellH * 2.5);
        break;

      case WinningLine.col0:
        start = Offset(cellW * 0.5, cellH * 0.2);
        end = Offset(cellW * 0.5, size.height - cellH * 0.2);
        break;
      case WinningLine.col1:
        start = Offset(cellW * 1.5, cellH * 0.2);
        end = Offset(cellW * 1.5, size.height - cellH * 0.2);
        break;
      case WinningLine.col2:
        start = Offset(cellW * 2.5, cellH * 0.2);
        end = Offset(cellW * 2.5, size.height - cellH * 0.2);
        break;

      case WinningLine.diagMain:
        start = Offset(cellW * 0.2, cellH * 0.2);
        end = Offset(size.width - cellW * 0.2, size.height - cellH * 0.2);
        break;

      case WinningLine.diagAnti:
        start = Offset(size.width - cellW * 0.2, cellH * 0.2);
        end = Offset(cellW * 0.2, size.height - cellH * 0.2);
        break;

      case WinningLine.none:
        return;
    }

    final currentEnd = Offset(
      start.dx + (end.dx - start.dx) * progress,
      start.dy + (end.dy - start.dy) * progress,
    );

    // Glowing outer shadow
    final shadowPaint = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);

    // Core bright line
    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawLine(start, currentEnd, shadowPaint);
    canvas.drawLine(start, currentEnd, linePaint);
  }

  @override
  bool shouldRepaint(covariant WinningLinePainter oldDelegate) {
    return oldDelegate.line != line ||
        oldDelegate.progress != progress ||
        oldDelegate.color != color;
  }
}
