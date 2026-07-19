enum TileState { gray, green, yellow }

extension TileStateDetails on TileState {
  TileState get next => switch (this) {
    TileState.gray => TileState.green,
    TileState.green => TileState.yellow,
    TileState.yellow => TileState.gray,
  };

  String get label => switch (this) {
    TileState.gray => 'gray',
    TileState.green => 'green',
    TileState.yellow => 'yellow',
  };

  String get accessibleSymbol => switch (this) {
    TileState.gray => '−',
    TileState.green => '✓',
    TileState.yellow => '↔',
  };
}
