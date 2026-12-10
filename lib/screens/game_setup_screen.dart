import 'package:flutter/material.dart';

import '../app_router.dart';
import '../domain/game_difficulty.dart';
import '../domain/game_mode.dart';
import '../domain/match_config.dart';
import '../domain/match_length.dart';
import '../domain/player_symbol.dart';
import '../services/app_services.dart';
import '../theme/app_theme.dart';

/// Names longer than this would overflow the score cards on small phones.
const int maxNameLength = 12;

class GameSetupScreen extends StatefulWidget {
  final GameMode initialMode;

  const GameSetupScreen({super.key, this.initialMode = GameMode.vsComputer});

  @override
  State<GameSetupScreen> createState() => _GameSetupScreenState();
}

class _GameSetupScreenState extends State<GameSetupScreen> {
  late GameMode _mode;
  late PlayerSymbol _player1Symbol;
  late GameDifficulty _difficulty;
  late MatchLength _matchLength;

  late TextEditingController _player1NameController;
  late TextEditingController _player2NameController;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;

    // Restore the last choices the user made (plan: "Remember last choices").
    final prefs = AppServices.read(context)?.preferencesService;
    _player1Symbol = PlayerSymbol.values.firstWhere(
      (s) => s.name == prefs?.lastSymbol && s != PlayerSymbol.none,
      orElse: () => PlayerSymbol.X,
    );
    _difficulty = GameDifficulty.values.firstWhere(
      (d) => d.name == prefs?.lastDifficulty,
      orElse: () => GameDifficulty.medium,
    );
    _matchLength = MatchLength.values.firstWhere(
      (m) => m.name == prefs?.lastMatchLength,
      orElse: () => MatchLength.bestOf3,
    );

    _player1NameController = TextEditingController(
      text: prefs?.lastPlayer1Name ?? 'Player 1',
    );
    _player2NameController = TextEditingController(
      text: _mode == GameMode.vsComputer
          ? 'Computer'
          : (prefs?.lastPlayer2Name ?? 'Player 2'),
    );
  }

  @override
  void dispose() {
    _player1NameController.dispose();
    _player2NameController.dispose();
    super.dispose();
  }

  void _onModeChanged(GameMode mode) {
    setState(() {
      _mode = mode;
      if (_mode == GameMode.vsComputer) {
        _player2NameController.text = 'Computer';
      } else {
        if (_player2NameController.text == 'Computer') {
          _player2NameController.text = 'Player 2';
        }
      }
    });
  }

  void _startMatch() {
    final services = AppServices.maybeOf(context);
    services?.soundService.playTapSound();

    final p1Name = _player1NameController.text.trim().isEmpty
        ? 'Player 1'
        : _player1NameController.text.trim();
    final p2Name = _player2NameController.text.trim().isEmpty
        ? (_mode == GameMode.vsComputer ? 'Computer' : 'Player 2')
        : _player2NameController.text.trim();

    services?.preferencesService.saveLastSetup(
      player1Name: p1Name,
      player2Name: _mode == GameMode.vsPlayer ? p2Name : null,
      symbol: _player1Symbol.name,
      difficulty: _difficulty.name,
      matchLength: _matchLength.name,
    );

    final config = MatchConfig(
      mode: _mode,
      player1Name: p1Name,
      player2Name: p2Name,
      player1Symbol: _player1Symbol,
      difficulty: _difficulty,
      matchLength: _matchLength,
    );

    Navigator.pushNamed(context, AppRouter.game, arguments: config);
  }

  @override
  Widget build(BuildContext context) {
    final services = AppServices.maybeOf(context);
    final themeKey =
        services?.themeNotifier.currentThemeKey ?? AppTheme.bubblegum;
    final gradient = AppTheme.getBackgroundGradient(themeKey);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Game Setup 🚀'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () {
            services?.soundService.playTapSound();
            Navigator.pop(context);
          },
        ),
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
                    // Mode Selector Card
                    _SectionCard(
                      title: '🎯 Game Mode',
                      child: SegmentedButton<GameMode>(
                        segments: const [
                          ButtonSegment(
                            value: GameMode.vsComputer,
                            label: Text('vs Computer'),
                            icon: Icon(Icons.computer_rounded),
                          ),
                          ButtonSegment(
                            value: GameMode.vsPlayer,
                            label: Text('2 Players'),
                            icon: Icon(Icons.people_rounded),
                          ),
                        ],
                        selected: {_mode},
                        onSelectionChanged: (set) {
                          services?.soundService.playTapSound();
                          _onModeChanged(set.first);
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Player Names Input
                    _SectionCard(
                      title: '👥 Player Names',
                      child: Column(
                        children: [
                          TextField(
                            controller: _player1NameController,
                            maxLength: maxNameLength,
                            textCapitalization: TextCapitalization.words,
                            decoration: InputDecoration(
                              labelText: 'Player 1 Name',
                              prefixIcon: const Icon(Icons.person_rounded),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              filled: true,
                              fillColor: Theme.of(context).colorScheme.surface,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _player2NameController,
                            maxLength: maxNameLength,
                            textCapitalization: TextCapitalization.words,
                            decoration: InputDecoration(
                              labelText: _mode == GameMode.vsComputer
                                  ? 'Computer Name'
                                  : 'Player 2 Name',
                              prefixIcon: Icon(
                                _mode == GameMode.vsComputer
                                    ? Icons.smart_toy_rounded
                                    : Icons.person_outline_rounded,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              filled: true,
                              fillColor: Theme.of(context).colorScheme.surface,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Symbol Selection Card
                    _SectionCard(
                      title: '❌⭕ Choose Symbol',
                      child: Row(
                        children: [
                          Expanded(
                            child: _SymbolCard(
                              symbol: PlayerSymbol.X,
                              isSelected: _player1Symbol == PlayerSymbol.X,
                              onTap: () {
                                services?.soundService.playTapSound();
                                setState(() => _player1Symbol = PlayerSymbol.X);
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _SymbolCard(
                              symbol: PlayerSymbol.O,
                              isSelected: _player1Symbol == PlayerSymbol.O,
                              onTap: () {
                                services?.soundService.playTapSound();
                                setState(() => _player1Symbol = PlayerSymbol.O);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (_mode == GameMode.vsComputer) ...[
                      const SizedBox(height: 16),
                      // CPU Difficulty Selection
                      _SectionCard(
                        title: '🤖 CPU Difficulty',
                        child: SegmentedButton<GameDifficulty>(
                          segments: const [
                            ButtonSegment(
                              value: GameDifficulty.easy,
                              label: Text('Easy'),
                              icon: Text('🌱'),
                            ),
                            ButtonSegment(
                              value: GameDifficulty.medium,
                              label: Text('Medium'),
                              icon: Text('⚡'),
                            ),
                            ButtonSegment(
                              value: GameDifficulty.hard,
                              label: Text('Hard'),
                              icon: Text('🔥'),
                            ),
                          ],
                          selected: {_difficulty},
                          onSelectionChanged: (set) {
                            services?.soundService.playTapSound();
                            setState(() => _difficulty = set.first);
                          },
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),

                    // Match Length Selection Card
                    _SectionCard(
                      title: '🏆 Match Length',
                      child: SegmentedButton<MatchLength>(
                        segments: const [
                          ButtonSegment(
                            value: MatchLength.bestOf1,
                            label: Text('1 Game'),
                          ),
                          ButtonSegment(
                            value: MatchLength.bestOf3,
                            label: Text('Best of 3'),
                          ),
                          ButtonSegment(
                            value: MatchLength.bestOf5,
                            label: Text('Best of 5'),
                          ),
                        ],
                        selected: {_matchLength},
                        onSelectionChanged: (set) {
                          services?.soundService.playTapSound();
                          setState(() => _matchLength = set.first);
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // Start Match Button
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: _startMatch,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00E676), // Vibrant Green
                      foregroundColor: Colors.white,
                      elevation: 6,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '🚀 Start Match',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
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

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class _SymbolCard extends StatelessWidget {
  final PlayerSymbol symbol;
  final bool isSelected;
  final VoidCallback onTap;

  const _SymbolCard({
    required this.symbol,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = symbol.color;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.15)
              : Colors.transparent,
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade300,
            width: isSelected ? 3 : 1.5,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Text(
              symbol.displayString,
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              isSelected ? 'Selected' : 'Select',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isSelected ? color : Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
