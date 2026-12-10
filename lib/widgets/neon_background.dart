import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class NeonBackground extends StatelessWidget {
  final Widget child;

  const NeonBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _NeonBackgroundPainter(), child: child);
  }
}

class _NeonBackgroundPainter extends CustomPainter {
  static const List<Offset> _rayEnds = [
    Offset(-0.15, -0.08),
    Offset(-0.04, -0.1),
    Offset(0.08, -0.12),
    Offset(0.2, -0.1),
    Offset(0.31, -0.1),
    Offset(0.42, -0.13),
    Offset(0.56, -0.12),
    Offset(0.7, -0.12),
    Offset(0.83, -0.1),
    Offset(1.12, -0.06),
    Offset(1.14, 0.18),
    Offset(1.17, 0.3),
    Offset(1.16, 0.42),
    Offset(1.17, 0.55),
    Offset(1.15, 0.68),
    Offset(1.15, 0.78),
    Offset(1.12, 0.9),
    Offset(0.94, 1.12),
    Offset(0.82, 1.14),
    Offset(0.7, 1.14),
    Offset(0.55, 1.16),
    Offset(0.28, 1.13),
    Offset(0.06, 1.12),
    Offset(-0.12, 0.89),
    Offset(-0.15, 0.77),
    Offset(-0.15, 0.62),
    Offset(-0.17, 0.48),
    Offset(-0.14, 0.34),
    Offset(-0.15, 0.22),
    Offset(-0.12, 0.12),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF01071A),
            Color(0xFF061844),
            AppTheme.cosmicBgMid,
            AppTheme.cosmicBgEnd,
          ],
          stops: [0, 0.34, 0.68, 1],
        ).createShader(bounds),
    );

    _drawGlow(
      canvas,
      Offset(size.width * 0.02, size.height * 0.48),
      size.width * 0.86,
      const Color(0xFF006BFF),
    );
    _drawGlow(
      canvas,
      Offset(size.width * 0.98, size.height * 0.48),
      size.width * 0.84,
      const Color(0xFFFF1238),
    );
    _drawGlow(
      canvas,
      Offset(size.width * 0.16, size.height * 0.88),
      size.width * 0.72,
      const Color(0xFF005BFF),
    );
    _drawGlow(
      canvas,
      Offset(size.width * 0.86, size.height * 0.86),
      size.width * 0.68,
      const Color(0xFFFF1238),
    );

    final origin = Offset(size.width * 0.5, size.height * 0.46);
    for (final point in _rayEnds) {
      final end = Offset(point.dx * size.width, point.dy * size.height);
      final color = end.dx < origin.dx
          ? AppTheme.cosmicPrimary
          : AppTheme.cosmicSecondary;

      canvas.drawLine(
        origin,
        end,
        Paint()
          ..color = color.withValues(alpha: 0.45)
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      );
      canvas.drawLine(
        origin,
        end,
        Paint()
          ..color = color.withValues(alpha: 0.32)
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _drawGlow(Canvas canvas, Offset center, double radius, Color color) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: 0.68),
            color.withValues(alpha: 0.3),
            color.withValues(alpha: 0),
          ],
          stops: const [0, 0.4, 1],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  @override
  bool shouldRepaint(covariant _NeonBackgroundPainter oldDelegate) => false;
}
