enum MatchLength {
  bestOf1,
  bestOf3,
  bestOf5;

  int get targetWins {
    switch (this) {
      case MatchLength.bestOf1:
        return 1;
      case MatchLength.bestOf3:
        return 2;
      case MatchLength.bestOf5:
        return 3;
    }
  }

  String get displayName {
    switch (this) {
      case MatchLength.bestOf1:
        return 'Best of 1';
      case MatchLength.bestOf3:
        return 'Best of 3';
      case MatchLength.bestOf5:
        return 'Best of 5';
    }
  }
}
