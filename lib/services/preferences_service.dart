import 'package:shared_preferences/shared_preferences.dart';

import '../domain/game_difficulty.dart';
import '../domain/game_mode.dart';

class ModeStats {
  final int wins;
  final int losses;
  final int draws;

  const ModeStats({this.wins = 0, this.losses = 0, this.draws = 0});

  int get totalGames => wins + losses + draws;

  double get winPercentage => totalGames == 0 ? 0.0 : (wins / totalGames) * 100;

  ModeStats copyWith({int? wins, int? losses, int? draws}) {
    return ModeStats(
      wins: wins ?? this.wins,
      losses: losses ?? this.losses,
      draws: draws ?? this.draws,
    );
  }
}

class PreferencesService {
  static const String _keySoundEnabled = 'sound_enabled';
  static const String _keyMusicEnabled = 'music_enabled';
  static const String _keyVibrationEnabled = 'vibration_enabled';

  final SharedPreferences _prefs;

  PreferencesService(this._prefs);

  static Future<PreferencesService> getInstance() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_keyRedPlayerOneDefaultApplied) != true) {
      if (prefs.getString(_keyLastSymbol) == 'X') {
        await prefs.setString(_keyLastSymbol, 'O');
      }
      await prefs.setBool(_keyRedPlayerOneDefaultApplied, true);
    }
    return PreferencesService(prefs);
  }

  // Settings

  bool get soundEnabled => _prefs.getBool(_keySoundEnabled) ?? true;

  Future<bool> setSoundEnabled(bool value) async {
    return await _prefs.setBool(_keySoundEnabled, value);
  }

  bool get musicEnabled => _prefs.getBool(_keyMusicEnabled) ?? true;

  Future<bool> setMusicEnabled(bool value) async {
    return await _prefs.setBool(_keyMusicEnabled, value);
  }

  bool get vibrationEnabled => _prefs.getBool(_keyVibrationEnabled) ?? true;

  Future<bool> setVibrationEnabled(bool value) async {
    return await _prefs.setBool(_keyVibrationEnabled, value);
  }

  // Last-used match setup (remembered between launches)

  static const String _keyLastP1Name = 'last_p1_name';
  static const String _keyLastP2Name = 'last_p2_name';
  static const String _keyLastSymbol = 'last_p1_symbol';
  static const String _keyLastDifficulty = 'last_difficulty';
  static const String _keyLastMatchLength = 'last_match_length';
  static const String _keyRedPlayerOneDefaultApplied =
      'red_player_one_default_applied';

  String? get lastPlayer1Name => _prefs.getString(_keyLastP1Name);
  String? get lastPlayer2Name => _prefs.getString(_keyLastP2Name);
  String? get lastSymbol => _prefs.getString(_keyLastSymbol);
  String? get lastDifficulty => _prefs.getString(_keyLastDifficulty);
  String? get lastMatchLength => _prefs.getString(_keyLastMatchLength);

  Future<void> saveLastSetup({
    required String player1Name,
    String? player2Name,
    required String symbol,
    required String difficulty,
    required String matchLength,
  }) async {
    await _prefs.setString(_keyLastP1Name, player1Name);
    if (player2Name != null) {
      await _prefs.setString(_keyLastP2Name, player2Name);
    }
    await _prefs.setString(_keyLastSymbol, symbol);
    await _prefs.setString(_keyLastDifficulty, difficulty);
    await _prefs.setString(_keyLastMatchLength, matchLength);
  }

  // Key Builders for Stats

  String _statKey(String modeKey, String statType) =>
      'stat_${modeKey}_$statType';

  String _modeKey(GameMode mode, {GameDifficulty? difficulty}) {
    if (mode == GameMode.vsPlayer) {
      return 'vs_player';
    }
    switch (difficulty ?? GameDifficulty.medium) {
      case GameDifficulty.easy:
        return 'easy';
      case GameDifficulty.medium:
        return 'medium';
      case GameDifficulty.hard:
        return 'hard';
    }
  }

  // Get Stats

  ModeStats getStats(GameMode mode, {GameDifficulty? difficulty}) {
    final mKey = _modeKey(mode, difficulty: difficulty);
    final wins = _prefs.getInt(_statKey(mKey, 'wins')) ?? 0;
    final losses = _prefs.getInt(_statKey(mKey, 'losses')) ?? 0;
    final draws = _prefs.getInt(_statKey(mKey, 'draws')) ?? 0;
    return ModeStats(wins: wins, losses: losses, draws: draws);
  }

  ModeStats getStatsForEasy() =>
      getStats(GameMode.vsComputer, difficulty: GameDifficulty.easy);
  ModeStats getStatsForMedium() =>
      getStats(GameMode.vsComputer, difficulty: GameDifficulty.medium);
  ModeStats getStatsForHard() =>
      getStats(GameMode.vsComputer, difficulty: GameDifficulty.hard);
  ModeStats getStatsForVsPlayer() => getStats(GameMode.vsPlayer);

  // Update Stats

  Future<void> recordWin(GameMode mode, {GameDifficulty? difficulty}) async {
    final mKey = _modeKey(mode, difficulty: difficulty);
    final current = _prefs.getInt(_statKey(mKey, 'wins')) ?? 0;
    await _prefs.setInt(_statKey(mKey, 'wins'), current + 1);
  }

  Future<void> recordLoss(GameMode mode, {GameDifficulty? difficulty}) async {
    final mKey = _modeKey(mode, difficulty: difficulty);
    final current = _prefs.getInt(_statKey(mKey, 'losses')) ?? 0;
    await _prefs.setInt(_statKey(mKey, 'losses'), current + 1);
  }

  Future<void> recordDraw(GameMode mode, {GameDifficulty? difficulty}) async {
    final mKey = _modeKey(mode, difficulty: difficulty);
    final current = _prefs.getInt(_statKey(mKey, 'draws')) ?? 0;
    await _prefs.setInt(_statKey(mKey, 'draws'), current + 1);
  }

  // Reset Stats

  Future<void> resetStats() async {
    final modeKeys = ['easy', 'medium', 'hard', 'vs_player'];
    final statTypes = ['wins', 'losses', 'draws'];
    for (final mKey in modeKeys) {
      for (final stat in statTypes) {
        await _prefs.remove(_statKey(mKey, stat));
      }
    }
  }
}
