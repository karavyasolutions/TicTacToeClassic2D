import 'player_symbol.dart';
import 'winning_line.dart';

class BoardState {
  final List<PlayerSymbol> cells;
  final PlayerSymbol currentPlayer;
  final PlayerSymbol winner;
  final bool isDraw;
  final WinningLine winningLine;
  final List<int> winningIndices;

  const BoardState({
    required this.cells,
    required this.currentPlayer,
    this.winner = PlayerSymbol.none,
    this.isDraw = false,
    this.winningLine = WinningLine.none,
    this.winningIndices = const [],
  });

  factory BoardState.initial({PlayerSymbol startingPlayer = PlayerSymbol.X}) {
    return BoardState(
      cells: List<PlayerSymbol>.filled(9, PlayerSymbol.none),
      currentPlayer: startingPlayer,
    );
  }

  bool get isGameOver => winner != PlayerSymbol.none || isDraw;

  BoardState copyWith({
    List<PlayerSymbol>? cells,
    PlayerSymbol? currentPlayer,
    PlayerSymbol? winner,
    bool? isDraw,
    WinningLine? winningLine,
    List<int>? winningIndices,
  }) {
    return BoardState(
      cells: cells != null
          ? List<PlayerSymbol>.from(cells)
          : List<PlayerSymbol>.from(this.cells),
      currentPlayer: currentPlayer ?? this.currentPlayer,
      winner: winner ?? this.winner,
      isDraw: isDraw ?? this.isDraw,
      winningLine: winningLine ?? this.winningLine,
      winningIndices: winningIndices ?? List<int>.from(this.winningIndices),
    );
  }
}
