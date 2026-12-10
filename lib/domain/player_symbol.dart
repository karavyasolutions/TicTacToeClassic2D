import 'package:flutter/material.dart';

enum PlayerSymbol {
  X,
  O,
  none;

  String get displayString {
    switch (this) {
      case PlayerSymbol.X:
        return 'X';
      case PlayerSymbol.O:
        return 'O';
      case PlayerSymbol.none:
        return '';
    }
  }

  Color get color {
    switch (this) {
      case PlayerSymbol.X:
        return const Color(0xFFFF4081); // Vibrant Pink / Magenta
      case PlayerSymbol.O:
        return const Color(0xFF00E5FF); // Vibrant Cyan
      case PlayerSymbol.none:
        return Colors.transparent;
    }
  }

  PlayerSymbol get opposite {
    switch (this) {
      case PlayerSymbol.X:
        return PlayerSymbol.O;
      case PlayerSymbol.O:
        return PlayerSymbol.X;
      case PlayerSymbol.none:
        return PlayerSymbol.none;
    }
  }

  PlayerSymbol get oppositeSymbol => opposite;
}
