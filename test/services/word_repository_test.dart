import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordle_drawer/services/word_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('normalization keeps unique lowercase five-letter ASCII words', () {
    expect(
      AssetWordRepository.normalize(' Apple\r\nCRANE\nabc1d\ncrane\nlonger\n'),
      ['apple', 'crane'],
    );
  });

  test(
    'bundled word assets are valid, unique, ranked, and substantial',
    () async {
      final acceptedText = await rootBundle.loadString(
        'assets/words/accepted_guesses.txt',
      );
      final commonText = await rootBundle.loadString(
        'assets/words/common_words.txt',
      );
      final accepted = acceptedText.trim().split('\n');
      final common = commonText.trim().split('\n');

      expect(accepted.length, greaterThanOrEqualTo(8000));
      expect(common.length, greaterThan(100));
      expect(accepted.toSet(), hasLength(accepted.length));
      expect(common.toSet(), hasLength(common.length));
      expect(accepted, everyElement(matches(RegExp(r'^[a-z]{5}$'))));
      expect(common, everyElement(matches(RegExp(r'^[a-z]{5}$'))));
      expect(common, everyElement(isIn(accepted)));

      final ranked = await AssetWordRepository().loadCandidates();
      expect(ranked, hasLength(accepted.length));
      expect(ranked.take(common.length), common);
    },
  );
}
