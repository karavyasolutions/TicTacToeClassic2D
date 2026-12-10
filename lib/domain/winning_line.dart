enum WinningLine {
  row0,
  row1,
  row2,
  col0,
  col1,
  col2,
  diagMain,
  diagAnti,
  none;

  List<int> get indices {
    switch (this) {
      case WinningLine.row0:
        return const [0, 1, 2];
      case WinningLine.row1:
        return const [3, 4, 5];
      case WinningLine.row2:
        return const [6, 7, 8];
      case WinningLine.col0:
        return const [0, 3, 6];
      case WinningLine.col1:
        return const [1, 4, 7];
      case WinningLine.col2:
        return const [2, 5, 8];
      case WinningLine.diagMain:
        return const [0, 4, 8];
      case WinningLine.diagAnti:
        return const [2, 4, 6];
      case WinningLine.none:
        return const [];
    }
  }
}
