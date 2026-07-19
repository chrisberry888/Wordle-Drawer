import '../models/tile_state.dart';
import 'wordle_engine.dart';

class GenerationResult {
  const GenerationResult._({required this.isPossible, required this.words});

  const GenerationResult.success(List<String> words)
    : this._(isPossible: true, words: words);

  const GenerationResult.impossible()
    : this._(isPossible: false, words: const []);

  final bool isPossible;
  final List<String> words;
}

class WordGenerator {
  const WordGenerator();

  GenerationResult generate({
    required String answer,
    required List<List<TileState>> requestedRows,
    required List<String> candidates,
  }) {
    _validateInput(answer, requestedRows);
    final normalizedAnswer = answer.toLowerCase();

    // Wordle stops immediately on a correct guess, so rows after an early
    // all-green pattern could never have been played.
    for (var row = 0; row < 5; row++) {
      if (_isAllGreen(requestedRows[row])) {
        return const GenerationResult.impossible();
      }
    }

    final words = <String>[];
    for (var row = 0; row < 6; row++) {
      final pattern = requestedRows[row];
      if (row == 5 && _isAllGreen(pattern)) {
        words.add(normalizedAnswer);
        continue;
      }

      String? match;
      for (final candidate in candidates) {
        if (_patternsMatch(
          WordleEngine.score(answer: normalizedAnswer, guess: candidate),
          pattern,
        )) {
          match = candidate;
          break;
        }
      }

      if (match == null) {
        return const GenerationResult.impossible();
      }
      words.add(match);
    }

    return GenerationResult.success(List<String>.unmodifiable(words));
  }

  static bool _isAllGreen(List<TileState> row) =>
      row.every((state) => state == TileState.green);

  static bool _patternsMatch(
    List<TileState> actual,
    List<TileState> requested,
  ) {
    for (var index = 0; index < 5; index++) {
      if (actual[index] != requested[index]) {
        return false;
      }
    }
    return true;
  }

  static void _validateInput(
    String answer,
    List<List<TileState>> requestedRows,
  ) {
    if (!RegExp(r'^[a-zA-Z]{5}$').hasMatch(answer)) {
      throw ArgumentError.value(answer, 'answer', 'Must be five letters.');
    }
    if (requestedRows.length != 6 ||
        requestedRows.any((row) => row.length != 5)) {
      throw ArgumentError('Exactly six rows of five tile states are required.');
    }
  }
}
