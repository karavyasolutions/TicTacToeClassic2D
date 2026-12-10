import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

/// Overlay widget that wraps screen content and displays a celebratory
/// burst of colorful confetti particles when triggered.
class ConfettiOverlay extends StatelessWidget {
  final ConfettiController controller;
  final Widget child;

  const ConfettiOverlay({
    super.key,
    required this.controller,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: controller,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            emissionFrequency: 0.05,
            numberOfParticles: 35,
            maxBlastForce: 25,
            minBlastForce: 10,
            gravity: 0.25,
            colors: const [
              Color(0xFFFF4081), // Magenta / Pink
              Color(0xFF00E5FF), // Cyan
              Color(0xFFFFD700), // Gold
              Color(0xFF7C4DFF), // Purple
              Color(0xFF00E676), // Neon Green
              Color(0xFFFF9800), // Orange
            ],
          ),
        ),
      ],
    );
  }
}
