import '../models/tile_state.dart';

/// Pure implementation of Wordle's two-pass duplicate-letter scoring rules.
abstract final class WordleEngine {
  static final RegExp _validWord = RegExp(r'^[a-zA-Z]{5}$');

  static List<TileState> score({
    required String answer,
    required String guess,
  }) {
    if (!_validWord.hasMatch(answer) || !_validWord.hasMatch(guess)) {
      throw ArgumentError('Answer and guess must each contain five letters.');
    }

    final normalizedAnswer = answer.toLowerCase();
    final normalizedGuess = guess.toLowerCase();
    final result = List<TileState>.filled(5, TileState.gray);
    final unmatchedAnswerCounts = <String, int>{};

    // First pass: exact-position matches consume their answer letters.
    for (var index = 0; index < 5; index++) {
      if (normalizedGuess[index] == normalizedAnswer[index]) {
        result[index] = TileState.green;
      } else {
        final letter = normalizedAnswer[index];
        unmatchedAnswerCounts[letter] =
            (unmatchedAnswerCounts[letter] ?? 0) + 1;
      }
    }

    // Second pass: remaining guess letters consume unmatched answer copies.
    for (var index = 0; index < 5; index++) {
      if (result[index] == TileState.green) {
        continue;
      }

      final letter = normalizedGuess[index];
      final remaining = unmatchedAnswerCounts[letter] ?? 0;
      if (remaining > 0) {
        result[index] = TileState.yellow;
        unmatchedAnswerCounts[letter] = remaining - 1;
      }
    }

    return result;
  }
}
