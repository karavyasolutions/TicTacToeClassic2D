import 'package:flutter/material.dart';

import '../domain/player_symbol.dart';
import '../domain/winning_line.dart';
import '../services/app_services.dart';
import '../theme/app_theme.dart';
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
    const primaryColor = AppTheme.cosmicPrimary;

    // Determine line color from winner or theme accent
    final lineColor = widget.winningIndices.isNotEmpty
        ? widget.cells[widget.winningIndices.first].color
        : primaryColor;

    return AspectRatio(
      aspectRatio: 1.0,
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              AppTheme.cosmicPrimary,
              Color(0xFF087BFF),
              Color(0xFF9B35E5),
              AppTheme.cosmicSecondary,
            ],
            stops: [0, 0.48, 0.78, 1],
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: AppTheme.cosmicPrimary.withValues(alpha: 0.38),
              blurRadius: 26,
              spreadRadius: 1,
              offset: const Offset(-2, 6),
            ),
            BoxShadow(
              color: AppTheme.cosmicSecondary.withValues(alpha: 0.34),
              blurRadius: 28,
              spreadRadius: 1,
              offset: const Offset(3, 6),
            ),
          ],
        ),
        padding: const EdgeInsets.all(4),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.cosmicBoardSurface,
            borderRadius: BorderRadius.circular(26),
          ),
          padding: const EdgeInsets.all(8),
          child: Stack(
            children: [
              // 3x3 Grid of Cells
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _NeonGridPainter(color: primaryColor),
                      ),
                    ),
                    GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                          ),
                      itemCount: 9,
                      itemBuilder: (context, index) {
                        final symbol = widget.cells[index];
                        final isWinningCell = widget.winningIndices.contains(
                          index,
                        );

                        return AnimatedBuilder(
                          animation: _pulseAnimation,
                          builder: (context, child) {
                            final scale = isWinningCell
                                ? _pulseAnimation.value
                                : 1.0;
                            return Transform.scale(
                              scale: scale,
                              child: GestureDetector(
                                onTap: () => _handleTap(index),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  decoration: BoxDecoration(
                                    color: isWinningCell
                                        ? symbol.color.withValues(alpha: 0.22)
                                        : Colors.transparent,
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
                                  child: Center(
                                    child: CellMarkWidget(symbol: symbol),
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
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
            ],
          ),
        ),
      ),
    );
  }
}

class _NeonGridPainter extends CustomPainter {
  final Color color;

  const _NeonGridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = size.shortestSide * 0.018;
    final lines = [
      (Offset(size.width / 3, 0), Offset(size.width / 3, size.height)),
      (Offset(size.width * 2 / 3, 0), Offset(size.width * 2 / 3, size.height)),
      (Offset(0, size.height / 3), Offset(size.width, size.height / 3)),
      (Offset(0, size.height * 2 / 3), Offset(size.width, size.height * 2 / 3)),
    ];

    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.7)
      ..strokeWidth = strokeWidth * 2.2
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9);
    final corePaint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..strokeWidth = strokeWidth * 0.22
      ..strokeCap = StrokeCap.round;

    for (final (start, end) in lines) {
      canvas.drawLine(start, end, glowPaint);
      canvas.drawLine(start, end, corePaint);
      canvas.drawLine(
        start.translate(-strokeWidth * 0.14, -strokeWidth * 0.14),
        end.translate(-strokeWidth * 0.14, -strokeWidth * 0.14),
        highlightPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _NeonGridPainter oldDelegate) =>
      oldDelegate.color != color;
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
