import 'package:flutter/material.dart';

import '../../domain/game_difficulty.dart';
import '../../domain/game_mode.dart';
import '../../services/preferences_service.dart';
import '../../services/sound_service.dart';
import '../dialogs/settings_dialog.dart';
import '../dialogs/stats_dialog.dart';
import 'game_screen.dart';

class MenuScreen extends StatefulWidget {
  final PreferencesService prefsService;
  final SoundService soundService;
  final VoidCallback onSettingsChanged;

  const MenuScreen({
    super.key,
    required this.prefsService,
    required this.soundService,
    required this.onSettingsChanged,
  });

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  GameDifficulty _selectedDifficulty = GameDifficulty.medium;

  void _startGame(GameMode mode, {GameDifficulty? difficulty}) {
    widget.soundService.playTapSound();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GameScreen(
          mode: mode,
          difficulty: difficulty,
          prefsService: widget.prefsService,
          soundService: widget.soundService,
        ),
      ),
    );
  }

  void _showSettings() {
    widget.soundService.playTapSound();
    showDialog(
      context: context,
      builder: (_) => SettingsDialog(
        prefsService: widget.prefsService,
        onSettingsChanged: () {
          widget.soundService.soundEnabled = widget.prefsService.soundEnabled;
          widget.soundService.vibrationEnabled =
              widget.prefsService.vibrationEnabled;
          widget.onSettingsChanged();
        },
      ),
    );
  }

  void _showStats() {
    widget.soundService.playTapSound();
    showDialog(
      context: context,
      builder: (_) => StatsDialog(prefsService: widget.prefsService),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tic Tac Toe'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: _showStats,
            tooltip: 'Statistics',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _showSettings,
            tooltip: 'Settings',
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.grid_3x3,
                  size: 96,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  'Ultimate Tic Tac Toe',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Play, challenge AI & track your scores!',
                  style: TextStyle(
                    fontSize: 14,
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 48),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _startGame(GameMode.vsPlayer),
                    icon: const Icon(Icons.people),
                    label: const Text('2 Players (Local)'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'VS AI Difficulty',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SegmentedButton<GameDifficulty>(
                          segments: const [
                            ButtonSegment(
                              value: GameDifficulty.easy,
                              label: Text('Easy'),
                              icon: Icon(Icons.sentiment_satisfied),
                            ),
                            ButtonSegment(
                              value: GameDifficulty.medium,
                              label: Text('Medium'),
                              icon: Icon(Icons.sentiment_neutral),
                            ),
                            ButtonSegment(
                              value: GameDifficulty.hard,
                              label: Text('Hard'),
                              icon: Icon(Icons.psychology),
                            ),
                          ],
                          selected: {_selectedDifficulty},
                          onSelectionChanged:
                              (Set<GameDifficulty> newSelection) {
                                widget.soundService.playTapSound();
                                setState(() {
                                  _selectedDifficulty = newSelection.first;
                                });
                              },
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () => _startGame(
                              GameMode.vsComputer,
                              difficulty: _selectedDifficulty,
                            ),
                            icon: const Icon(Icons.smart_toy),
                            label: const Text('Play VS AI'),
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              textStyle: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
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
