import 'package:flutter/material.dart';

import '../models/tile_state.dart';
import '../theme/app_theme.dart';

class FeedbackGrid extends StatelessWidget {
  const FeedbackGrid({
    super.key,
    required this.tiles,
    required this.onTilePressed,
  }) : assert(tiles.length == 30);

  final List<TileState> tiles;
  final ValueChanged<int> onTilePressed;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 340),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const gap = 7.0;
          final tileSize = (constraints.maxWidth - gap * 4) / 5;
          return Column(
            key: const Key('feedback-grid'),
            mainAxisSize: MainAxisSize.min,
            children: List.generate(6, (row) {
              return Padding(
                padding: EdgeInsets.only(bottom: row == 5 ? 0 : gap),
                child: Row(
                  children: List.generate(5, (column) {
                    final index = row * 5 + column;
                    return Padding(
                      padding: EdgeInsets.only(right: column == 4 ? 0 : gap),
                      child: SizedBox.square(
                        dimension: tileSize,
                        child: _FeedbackTile(
                          key: Key('tile-$index'),
                          row: row,
                          column: column,
                          state: tiles[index],
                          onPressed: () => onTilePressed(index),
                        ),
                      ),
                    );
                  }),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}

class _FeedbackTile extends StatelessWidget {
  const _FeedbackTile({
    super.key,
    required this.row,
    required this.column,
    required this.state,
    required this.onPressed,
  });

  final int row;
  final int column;
  final TileState state;
  final VoidCallback onPressed;

  Color get _color => switch (state) {
    TileState.gray => AppTheme.feedbackGray,
    TileState.green => AppTheme.feedbackGreen,
    TileState.yellow => AppTheme.feedbackYellow,
  };

  @override
  Widget build(BuildContext context) {
    final label = 'Row ${row + 1}, column ${column + 1}, ${state.label}';
    return Semantics(
      button: true,
      label: label,
      onTap: onPressed,
      child: Tooltip(
        message: '$label ${state.accessibleSymbol}',
        child: Material(
          color: _color,
          shape: RoundedRectangleBorder(
            side: BorderSide(
              color: state == TileState.gray
                  ? AppTheme.border
                  : Colors.white.withValues(alpha: 0.24),
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(5),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            focusColor: Colors.white.withValues(alpha: 0.12),
            hoverColor: Colors.white.withValues(alpha: 0.08),
            splashColor: Colors.white.withValues(alpha: 0.16),
            child: Center(
              child: ExcludeSemantics(
                child: Text(
                  state.accessibleSymbol,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.86),
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
