import 'package:flutter_test/flutter_test.dart';
import 'package:wordle_drawer/models/tile_state.dart';
import 'package:wordle_drawer/services/word_generator.dart';
import 'package:wordle_drawer/services/wordle_engine.dart';

void main() {
  const generator = WordGenerator();
  const answer = 'apple';

  test('every generated candidate matches its requested pattern', () {
    final pattern = WordleEngine.score(answer: answer, guess: 'crane');
    final rows = List.generate(6, (_) => List<TileState>.of(pattern));

    final result = generator.generate(
      answer: answer,
      requestedRows: rows,
      candidates: const ['crane', 'brick'],
    );

    expect(result.isPossible, isTrue);
    expect(result.words, hasLength(6));
    for (var row = 0; row < 6; row++) {
      expect(
        WordleEngine.score(answer: answer, guess: result.words[row]),
        rows[row],
      );
    }
  });

  test('duplicate generated words are allowed', () {
    final gray = List.filled(5, TileState.gray);
    final result = generator.generate(
      answer: answer,
      requestedRows: List.generate(6, (_) => List<TileState>.of(gray)),
      candidates: const ['brick'],
    );

    expect(result.isPossible, isTrue);
    expect(result.words, List.filled(6, 'brick'));
  });

  test('one row without a candidate makes the entire grid impossible', () {
    final gray = List.filled(5, TileState.gray);
    final firstLetterGreen = [TileState.green, ...gray.skip(1)];
    final result = generator.generate(
      answer: answer,
      requestedRows: [
        firstLetterGreen,
        ...List.generate(5, (_) => List<TileState>.of(gray)),
      ],
      candidates: const ['brick'],
    );

    expect(result.isPossible, isFalse);
    expect(result.words, isEmpty);
  });

  test('an all-green row before row six is impossible', () {
    final green = List.filled(5, TileState.green);
    final gray = List.filled(5, TileState.gray);
    final result = generator.generate(
      answer: answer,
      requestedRows: [gray, green, gray, gray, gray, gray],
      candidates: const ['brick'],
    );

    expect(result.isPossible, isFalse);
  });

  test('an all-green sixth row uses the answer outside the dictionary', () {
    final gray = List.filled(5, TileState.gray);
    final result = generator.generate(
      answer: answer,
      requestedRows: [
        ...List.generate(5, (_) => List<TileState>.of(gray)),
        List.filled(5, TileState.green),
      ],
      candidates: const ['brick'],
    );

    expect(result.isPossible, isTrue);
    expect(result.words, ['brick', 'brick', 'brick', 'brick', 'brick', answer]);
  });
}
