import 'package:flutter/material.dart';

import '../../services/preferences_service.dart';

class StatsDialog extends StatefulWidget {
  final PreferencesService prefsService;

  const StatsDialog({super.key, required this.prefsService});

  @override
  State<StatsDialog> createState() => _StatsDialogState();
}

class _StatsDialogState extends State<StatsDialog> {
  @override
  Widget build(BuildContext context) {
    final easyStats = widget.prefsService.getStatsForEasy();
    final medStats = widget.prefsService.getStatsForMedium();
    final hardStats = widget.prefsService.getStatsForHard();
    final vsPlayerStats = widget.prefsService.getStatsForVsPlayer();

    return AlertDialog(
      title: const Text('Player Statistics'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildStatCard('VS AI (Easy)', easyStats),
            const SizedBox(height: 8),
            _buildStatCard('VS AI (Medium)', medStats),
            const SizedBox(height: 8),
            _buildStatCard('VS AI (Hard)', hardStats),
            const SizedBox(height: 8),
            _buildStatCard('2 Players', vsPlayerStats),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () async {
            await widget.prefsService.resetStats();
            setState(() {});
          },
          child: const Text('Reset Stats', style: TextStyle(color: Colors.red)),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, ModeStats stats) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _statItem('Wins', '${stats.wins}', Colors.green),
                _statItem('Losses', '${stats.losses}', Colors.red),
                _statItem('Draws', '${stats.draws}', Colors.orange),
              ],
            ),
            const SizedBox(height: 4),
            Center(
              child: Text(
                'Win Rate: ${stats.winPercentage.toStringAsFixed(1)}% (${stats.totalGames} games)',
                style: const TextStyle(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
