import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class BrandedLogoWidget extends StatelessWidget {
  final double size;
  final bool showLabel;

  const BrandedLogoWidget({super.key, this.size = 36, this.showLabel = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(3.5),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [
                AppTheme.cosmicPrimary,
                AppTheme.cosmicSecondary,
                AppTheme.cosmicPrimary,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.cosmicPrimary.withValues(alpha: 0.8),
                blurRadius: 12,
                spreadRadius: 2,
              ),
              BoxShadow(
                color: AppTheme.cosmicSecondary.withValues(alpha: 0.6),
                blurRadius: 18,
                spreadRadius: 4,
              ),
            ],
          ),
          child: Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black,
            ),
            child: ClipOval(
              child: Image.asset(
                'assets/images/logo.png',
                width: size,
                height: size,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        if (showLabel) ...[
          const SizedBox(width: 10),
          const Text(
            'Tic Tac Toe Classic 2D',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.1,
              color: Colors.white,
              shadows: [
                Shadow(
                  color: AppTheme.cosmicPrimary,
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
