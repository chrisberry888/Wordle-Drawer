import 'package:flutter_test/flutter_test.dart';
import 'package:wordle_drawer/models/tile_state.dart';
import 'package:wordle_drawer/services/wordle_engine.dart';

void main() {
  group('WordleEngine.score', () {
    test('five exact matches produce five greens', () {
      expect(
        WordleEngine.score(answer: 'crane', guess: 'CRANE'),
        List.filled(5, TileState.green),
      );
    });

    test('five absent letters produce five grays', () {
      expect(
        WordleEngine.score(answer: 'apple', guess: 'brick'),
        List.filled(5, TileState.gray),
      );
    });

    test('letters in different positions produce yellows', () {
      expect(
        WordleEngine.score(answer: 'crate', guess: 'ecrat'),
        List.filled(5, TileState.yellow),
      );
    });

    test('duplicate matches are limited by answer letter counts', () {
      expect(WordleEngine.score(answer: 'cacao', guess: 'aaaaa'), [
        TileState.gray,
        TileState.green,
        TileState.gray,
        TileState.green,
        TileState.gray,
      ]);
    });

    test('APPLE versus ALLEE follows exact duplicate-letter rules', () {
      expect(WordleEngine.score(answer: 'APPLE', guess: 'ALLEE'), [
        TileState.green,
        TileState.yellow,
        TileState.gray,
        TileState.gray,
        TileState.green,
      ]);
    });

    test('rejects malformed inputs', () {
      expect(
        () => WordleEngine.score(answer: 'four', guess: 'crane'),
        throwsArgumentError,
      );
      expect(
        () => WordleEngine.score(answer: 'crane', guess: '12345'),
        throwsArgumentError,
      );
    });
  });
}
