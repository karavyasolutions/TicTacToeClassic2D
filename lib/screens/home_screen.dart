import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_router.dart';
import '../domain/game_mode.dart';
import '../services/ad_service.dart';
import '../services/app_services.dart';
import '../theme/app_theme.dart';
import '../widgets/branded_logo_widget.dart';
import '../widgets/neon_background.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _onNavigate(BuildContext context, String route, {Object? arguments}) {
    final services = AppServices.maybeOf(context);
    services?.soundService.playTapSound();
    Navigator.pushNamed(context, route, arguments: arguments);
  }

  Future<void> _confirmExit(BuildContext context) async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Exit game?'),
        content: const Text(
          'Do you really want to close Tic Tac Toe Classic 2D?',
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Stay'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Exit'),
          ),
        ],
      ),
    );
    if (shouldExit == true) {
      await SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit(context);
      },
      child: NeonBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          bottomNavigationBar: const BannerAdWidget(),
          body: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 20),
                // App Title Banner
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        AppTheme.cosmicPrimary,
                        Color(0xFF763CFA),
                        AppTheme.cosmicSecondary,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.cosmicPrimary.withValues(alpha: 0.25),
                        blurRadius: 18,
                        offset: const Offset(-2, 5),
                      ),
                      BoxShadow(
                        color: AppTheme.cosmicSecondary.withValues(alpha: 0.2),
                        blurRadius: 18,
                        offset: const Offset(2, 5),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(3),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 20,
                      horizontal: 24,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.cosmicCard,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    // Scales down on narrow phones / large system font sizes
                    // instead of overflowing.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const BrandedLogoWidget(size: 64),
                          const SizedBox(width: 14),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tic Tac Toe',
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w900,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface,
                                ),
                              ),
                              Text(
                                'Classic 2D',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 2,
                                  color: Theme.of(context).colorScheme.onSurface
                                      .withValues(alpha: 0.75),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Menu Options (Giant colorful rounded buttons)
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 8,
                    ),
                    children: [
                      _MenuButton(
                        emoji: '🎮',
                        title: 'vs Computer',
                        subtitle: 'Play against smart AI',
                        color: theme.colorScheme.primary,
                        onTap: () => _onNavigate(
                          context,
                          AppRouter.setup,
                          arguments: GameMode.vsComputer,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _MenuButton(
                        emoji: '👥',
                        title: '2 Players',
                        subtitle: 'Pass & Play with a friend',
                        color: theme.colorScheme.secondary,
                        onTap: () => _onNavigate(
                          context,
                          AppRouter.setup,
                          arguments: GameMode.vsPlayer,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _MenuButton(
                        emoji: '🏆',
                        title: 'Statistics',
                        subtitle: 'View your wins and records',
                        color: theme.colorScheme.primary,
                        onTap: () => _onNavigate(context, AppRouter.stats),
                      ),
                      const SizedBox(height: 16),
                      _MenuButton(
                        emoji: '❓',
                        title: 'How to Play',
                        subtitle: 'Learn the rules and tips',
                        color: theme.colorScheme.primary,
                        onTap: () => _onNavigate(context, AppRouter.howToPlay),
                      ),
                      const SizedBox(height: 16),
                      _MenuButton(
                        emoji: '⚙️',
                        title: 'Settings',
                        subtitle: 'Sounds & vibration',
                        color: theme.colorScheme.secondary,
                        onTap: () => _onNavigate(context, AppRouter.settings),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _MenuButton({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: AppTheme.cosmicCard,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: color.withValues(alpha: 0.7), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.22),
                blurRadius: 16,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(emoji, style: const TextStyle(fontSize: 28)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
