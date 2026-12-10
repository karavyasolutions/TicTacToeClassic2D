enum GameMode {
  vsPlayer,
  vsComputer;

  String get displayName {
    switch (this) {
      case GameMode.vsPlayer:
        return '2 Players';
      case GameMode.vsComputer:
        return 'VS AI';
    }
  }
}
