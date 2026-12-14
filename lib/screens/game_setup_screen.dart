import 'package:flutter/material.dart';

import '../app_router.dart';
import '../domain/game_difficulty.dart';
import '../domain/game_mode.dart';
import '../domain/match_config.dart';
import '../domain/match_length.dart';
import '../domain/player_symbol.dart';
import '../services/app_services.dart';
import '../theme/app_theme.dart';
import '../widgets/cell_mark_widget.dart';
import '../widgets/branded_logo_widget.dart';
import '../widgets/neon_background.dart';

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
      orElse: () => PlayerSymbol.O,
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
    final theme = Theme.of(context);
    final player1Color = _player1Symbol.color;
    final player2Color = _player1Symbol.opposite.color;

    return NeonBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: theme.colorScheme.primary,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: theme.colorScheme.primary.withValues(alpha: 0.5),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: const BrandedLogoWidget(size: 28),
              ),
              const SizedBox(width: 12),
              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppTheme.cosmicPrimary,
                      Color(0xFF7449FF),
                      AppTheme.cosmicSecondary,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.cosmicPrimary.withValues(alpha: 0.35),
                      blurRadius: 16,
                    ),
                    BoxShadow(
                      color: AppTheme.cosmicSecondary.withValues(alpha: 0.25),
                      blurRadius: 20,
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(3),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.cosmicCard,
                    borderRadius: BorderRadius.circular(21),
                  ),
                  child: const Text(
                    'Game Setup 🚀',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          leading: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.colorScheme.surface,
              border: Border.all(color: theme.colorScheme.primary, width: 2),
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.primary.withValues(alpha: 0.5),
                  blurRadius: 10,
                ),
              ],
            ),
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: Colors.white,
                size: 18,
              ),
              onPressed: () {
                services?.soundService.playTapSound();
                Navigator.pop(context);
              },
              tooltip: 'Back',
            ),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                  children: [
                    // Mode Selector Card
                    _SectionCard(
                      title: '🎯 Game Mode',
                      child: Row(
                        children: [
                          Expanded(
                            child: _ModeOption(
                              title: 'vs Computer',
                              icon: Icons.computer_rounded,
                              color: AppTheme.cosmicPrimary,
                              isSelected: _mode == GameMode.vsComputer,
                              onTap: () {
                                services?.soundService.playTapSound();
                                _onModeChanged(GameMode.vsComputer);
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _ModeOption(
                              title: '2 Players',
                              icon: Icons.people_rounded,
                              color: AppTheme.cosmicSecondary,
                              isSelected: _mode == GameMode.vsPlayer,
                              onTap: () {
                                services?.soundService.playTapSound();
                                _onModeChanged(GameMode.vsPlayer);
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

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
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: player1Color.withValues(alpha: 0.75),
                                  width: 1.5,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: player1Color,
                                  width: 2.5,
                                ),
                              ),
                              labelStyle: TextStyle(color: player1Color),
                              prefixIconColor: player1Color,
                              counterStyle: const TextStyle(
                                color: Colors.white70,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              filled: true,
                              fillColor: AppTheme.cosmicBoardSurface,
                            ),
                          ),
                          const SizedBox(height: 8),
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
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: player2Color.withValues(alpha: 0.75),
                                  width: 1.5,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                  color: player2Color,
                                  width: 2.5,
                                ),
                              ),
                              labelStyle: TextStyle(color: player2Color),
                              prefixIconColor: player2Color,
                              counterStyle: const TextStyle(
                                color: Colors.white70,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              filled: true,
                              fillColor: AppTheme.cosmicBoardSurface,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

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
                          const SizedBox(width: 12),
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
                      const SizedBox(height: 12),
                      // CPU Difficulty Selection
                      _SectionCard(
                        title: '🤖 CPU Difficulty',
                        child: SizedBox(
                          width: double.infinity,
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
                      ),
                    ],

                    const SizedBox(height: 12),

                    // Match Length Selection Card
                    _SectionCard(
                      title: '🏆 Match Length',
                      child: SizedBox(
                        width: double.infinity,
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
                    ),
                  ],
                ),
              ),

              // Start Match Button
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF00E85D), Color(0xFF00B947)],
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: const Color(0xFF72FF9B),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.cosmicAccent.withValues(alpha: 0.5),
                          blurRadius: 20,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: _startMatch,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        shadowColor: Colors.transparent,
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
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            AppTheme.cosmicPrimary,
            Color(0xFF365DFF),
            Color(0xFF9B35E5),
            AppTheme.cosmicSecondary,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.cosmicPrimary.withValues(alpha: 0.22),
            blurRadius: 18,
            offset: const Offset(-2, 5),
          ),
          BoxShadow(
            color: AppTheme.cosmicSecondary.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(2, 5),
          ),
        ],
      ),
      padding: const EdgeInsets.all(3),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.cosmicCard,
          borderRadius: BorderRadius.circular(21),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}

class _ModeOption extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModeOption({
    required this.title,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            gradient: isSelected
                ? LinearGradient(colors: [color, color.withValues(alpha: 0.72)])
                : null,
            color: isSelected ? null : color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: color.withValues(alpha: isSelected ? 1 : 0.75),
              width: isSelected ? 2 : 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: isSelected ? 0.4 : 0.15),
                blurRadius: isSelected ? 14 : 8,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSelected ? Icons.check_rounded : icon,
                color: Colors.white,
                size: 22,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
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
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.cosmicBoardSurface,
          border: Border.all(color: color, width: isSelected ? 3.5 : 2),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: isSelected ? 0.7 : 0.3),
              blurRadius: isSelected ? 18 : 10,
              spreadRadius: isSelected ? 2 : 0,
            ),
          ],
        ),
        child: Column(
          children: [
            SymbolMark(symbol: symbol, size: 68),
            const SizedBox(height: 6),
            Text(
              isSelected ? 'Selected' : 'Select',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
