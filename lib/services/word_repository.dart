import 'package:flutter/services.dart';

abstract interface class WordRepository {
  Future<List<String>> loadCandidates();
}

class AssetWordRepository implements WordRepository {
  AssetWordRepository({
    AssetBundle? bundle,
    this.acceptedAsset = 'assets/words/accepted_guesses.txt',
    this.commonAsset = 'assets/words/common_words.txt',
  }) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final String acceptedAsset;
  final String commonAsset;
  Future<List<String>>? _loadFuture;

  /// Loads and orders the assets once. Familiar words come first, followed by
  /// every remaining accepted candidate in its source order.
  @override
  Future<List<String>> loadCandidates() => _loadFuture ??= _loadAndRank();

  Future<List<String>> _loadAndRank() async {
    final contents = await Future.wait([
      _bundle.loadString(acceptedAsset),
      _bundle.loadString(commonAsset),
    ]);
    final accepted = normalize(contents[0]);
    final common = normalize(contents[1]);

    if (accepted.isEmpty) {
      throw StateError('The accepted-word asset is empty.');
    }

    final acceptedSet = accepted.toSet();
    final ordered = <String>{};
    ordered.addAll(common.where(acceptedSet.contains));
    ordered.addAll(accepted);
    return List<String>.unmodifiable(ordered);
  }

  static List<String> normalize(String source) {
    final words = <String>{};
    for (final line in source.split(RegExp(r'\r?\n'))) {
      final word = line.trim().toLowerCase();
      if (RegExp(r'^[a-z]{5}$').hasMatch(word)) {
        words.add(word);
      }
    }
    return List<String>.unmodifiable(words);
  }
}
