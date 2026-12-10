import 'package:flutter/material.dart';

import '../services/app_services.dart';
import '../services/preferences_service.dart';
import '../theme/app_theme.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  late ModeStats _easyStats;
  late ModeStats _mediumStats;
  late ModeStats _hardStats;
  late ModeStats _vsPlayerStats;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadStats();
  }

  void _loadStats() {
    final prefs = AppServices.maybeOf(context)?.preferencesService;
    if (prefs != null) {
      setState(() {
        _easyStats = prefs.getStatsForEasy();
        _mediumStats = prefs.getStatsForMedium();
        _hardStats = prefs.getStatsForHard();
        _vsPlayerStats = prefs.getStatsForVsPlayer();
      });
    } else {
      _easyStats = const ModeStats();
      _mediumStats = const ModeStats();
      _hardStats = const ModeStats();
      _vsPlayerStats = const ModeStats();
    }
  }

  Future<void> _showResetConfirmationDialog() async {
    final services = AppServices.maybeOf(context);
    services?.soundService.playTapSound();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(children: [Text('⚠️ '), Text('Reset Statistics?')]),
        content: const Text(
          'Are you sure you want to clear all recorded wins, losses, and draws? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            child: const Text('Reset All'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await services?.preferencesService.resetStats();
      services?.soundService.playVictorySound();
      _loadStats();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Statistics have been reset! 🔄'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = AppServices.maybeOf(context);
    final themeKey =
        services?.themeNotifier.currentThemeKey ?? AppTheme.bubblegum;
    final gradient = AppTheme.getBackgroundGradient(themeKey);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics 🏆'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () {
            services?.soundService.playTapSound();
            Navigator.pop(context);
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: 'Reset Stats',
            onPressed: _showResetConfirmationDialog,
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(gradient: gradient),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    _StatCard(
                      title: 'CPU - Easy Mode',
                      emoji: '🌱',
                      color: const Color(0xFF66BB6A), // Light Green
                      stats: _easyStats,
                    ),
                    const SizedBox(height: 16),
                    _StatCard(
                      title: 'CPU - Medium Mode',
                      emoji: '⚡',
                      color: const Color(0xFFFFB74D), // Amber
                      stats: _mediumStats,
                    ),
                    const SizedBox(height: 16),
                    _StatCard(
                      title: 'CPU - Hard Mode',
                      emoji: '🔥',
                      color: const Color(0xFFEF5350), // Red
                      stats: _hardStats,
                    ),
                    const SizedBox(height: 16),
                    _StatCard(
                      title: '2 Players (Pass & Play)',
                      emoji: '👥',
                      color: const Color(0xFF42A5F5), // Blue
                      stats: _vsPlayerStats,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),

              // Reset Statistics Button
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: OutlinedButton.icon(
                    onPressed: _showResetConfirmationDialog,
                    icon: const Icon(
                      Icons.delete_sweep_rounded,
                      color: Colors.redAccent,
                    ),
                    label: const Text(
                      'Reset Statistics',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.redAccent,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.redAccent, width: 2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String emoji;
  final Color color;
  final ModeStats stats;

  const _StatCard({
    required this.title,
    required this.emoji,
    required this.color,
    required this.stats,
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
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(emoji, style: const TextStyle(fontSize: 22)),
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
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${stats.winPercentage.toStringAsFixed(1)}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Win / Loss / Draw stats counters
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatItem(
                  label: 'Wins',
                  value: stats.wins.toString(),
                  icon: '🏆',
                  color: Colors.green,
                ),
                _StatItem(
                  label: 'Losses',
                  value: stats.losses.toString(),
                  icon: '❌',
                  color: Colors.redAccent,
                ),
                _StatItem(
                  label: 'Draws',
                  value: stats.draws.toString(),
                  icon: '🤝',
                  color: Colors.orange,
                ),
                _StatItem(
                  label: 'Total',
                  value: stats.totalGames.toString(),
                  icon: '📊',
                  color: Colors.blueAccent,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final String icon;
  final Color color;

  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface
                .withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}
