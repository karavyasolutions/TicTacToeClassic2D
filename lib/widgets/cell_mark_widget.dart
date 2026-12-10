import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../domain/player_symbol.dart';

/// Animated rendering of X and O mark symbols.
/// - X mark: Dual smooth cross lines drawn sequentially with scale & glow.
/// - O mark: Circular stroke arc drawn smoothly with glow.
class CellMarkWidget extends StatefulWidget {
  final PlayerSymbol symbol;
  final Color? color;
  final Duration duration;
  final double? strokeWidth;

  const CellMarkWidget({
    super.key,
    required this.symbol,
    this.color,
    this.duration = const Duration(milliseconds: 350),
    this.strokeWidth,
  });

  @override
  State<CellMarkWidget> createState() => _CellMarkWidgetState();
}

class _CellMarkWidgetState extends State<CellMarkWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    if (widget.symbol != PlayerSymbol.none) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(CellMarkWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.symbol != widget.symbol) {
      if (widget.symbol == PlayerSymbol.none) {
        _controller.reset();
      } else {
        _controller.forward(from: 0.0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.symbol == PlayerSymbol.none) {
      return const SizedBox.shrink();
    }

    final markColor = widget.color ?? widget.symbol.color;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return CustomPaint(
          size: Size.infinite,
          painter: _MarkPainter(
            symbol: widget.symbol,
            progress: _animation.value,
            color: markColor,
            customStrokeWidth: widget.strokeWidth,
          ),
        );
      },
    );
  }
}

class _MarkPainter extends CustomPainter {
  final PlayerSymbol symbol;
  final double progress;
  final Color color;
  final double? customStrokeWidth;

  _MarkPainter({
    required this.symbol,
    required this.progress,
    required this.color,
    this.customStrokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || symbol == PlayerSymbol.none) return;

    final minDimension = math.min(size.width, size.height);
    if (minDimension <= 0) return;

    final padding = minDimension * 0.22;
    final strokeWidth = customStrokeWidth ?? math.max(6.0, minDimension * 0.1);

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final shadowPaint = Paint()
      ..color = color.withValues(alpha: 0.4)
      ..strokeWidth = strokeWidth + 4.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    if (symbol == PlayerSymbol.X) {
      final left = padding;
      final top = padding;
      final right = size.width - padding;
      final bottom = size.height - padding;

      // Line 1: top-left to bottom-right (0.0 to 0.5 progress)
      final p1 = (progress * 2.0).clamp(0.0, 1.0);
      if (p1 > 0) {
        final start = Offset(left, top);
        final end = Offset(
          left + (right - left) * p1,
          top + (bottom - top) * p1,
        );
        canvas.drawLine(start, end, shadowPaint);
        canvas.drawLine(start, end, paint);
      }

      // Line 2: top-right to bottom-left (0.5 to 1.0 progress)
      final p2 = ((progress - 0.5) * 2.0).clamp(0.0, 1.0);
      if (p2 > 0) {
        final start = Offset(right, top);
        final end = Offset(
          right - (right - left) * p2,
          top + (bottom - top) * p2,
        );
        canvas.drawLine(start, end, shadowPaint);
        canvas.drawLine(start, end, paint);
      }
    } else if (symbol == PlayerSymbol.O) {
      final rect = Rect.fromLTWH(
        padding,
        padding,
        size.width - padding * 2,
        size.height - padding * 2,
      );
      final sweepAngle = 2 * math.pi * progress;

      canvas.drawArc(rect, -math.pi / 2, sweepAngle, false, shadowPaint);
      canvas.drawArc(rect, -math.pi / 2, sweepAngle, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _MarkPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.symbol != symbol ||
        oldDelegate.color != color ||
        oldDelegate.customStrokeWidth != customStrokeWidth;
  }
}
