import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/tile_state.dart';
import '../services/word_generator.dart';
import '../services/word_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/feedback_grid.dart';
import '../widgets/result_list.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.wordRepository, this.wordGenerator});

  final WordRepository? wordRepository;
  final WordGenerator? wordGenerator;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _impossibleMessage =
      'This grid is not possible to create with the given word';
  static final RegExp _validAnswer = RegExp(r'^[a-zA-Z]{5}$');

  late final WordRepository _repository;
  late final WordGenerator _generator;
  final _answerController = TextEditingController();
  var _tiles = List<TileState>.filled(30, TileState.gray);
  List<String> _candidates = const [];
  List<String> _results = const [];
  String? _validationMessage;
  String? _statusMessage;
  var _isLoading = true;
  var _isGenerating = false;
  var _generationEpoch = 0;

  @override
  void initState() {
    super.initState();
    _repository = widget.wordRepository ?? AssetWordRepository();
    _generator = widget.wordGenerator ?? const WordGenerator();
    _loadWords();
  }

  Future<void> _loadWords() async {
    try {
      final candidates = await _repository.loadCandidates();
      if (!mounted) {
        return;
      }
      setState(() {
        _candidates = candidates;
        _isLoading = false;
      });
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoading = false;
        _statusMessage = 'Unable to load the offline word list.';
      });
    }
  }

  void _cycleTile(int index) {
    setState(() {
      _tiles = List<TileState>.of(_tiles)..[index] = _tiles[index].next;
      _results = const [];
      _statusMessage = null;
    });
  }

  void _answerChanged(String value) {
    if (_results.isEmpty &&
        _validationMessage == null &&
        _statusMessage == null) {
      return;
    }
    setState(() {
      _results = const [];
      _validationMessage = null;
      _statusMessage = null;
    });
  }

  Future<void> _generate() async {
    if (_isLoading || _isGenerating || _candidates.isEmpty) {
      return;
    }

    final answer = _answerController.text.trim();
    if (!_validAnswer.hasMatch(answer)) {
      setState(() {
        _validationMessage = 'Enter a valid 5-letter word.';
        _statusMessage = null;
        _results = const [];
      });
      return;
    }

    setState(() {
      _isGenerating = true;
      _validationMessage = null;
      _statusMessage = null;
      _results = const [];
    });
    final generationEpoch = ++_generationEpoch;

    // Yield once so disabled/loading button state can paint before searching.
    await Future<void>.delayed(Duration.zero);
    if (!mounted || generationEpoch != _generationEpoch) {
      return;
    }

    final rows = List.generate(
      6,
      (row) => List<TileState>.of(_tiles.skip(row * 5).take(5)),
    );
    final result = _generator.generate(
      answer: answer.toLowerCase(),
      requestedRows: rows,
      candidates: _candidates,
    );

    if (!mounted) {
      return;
    }
    setState(() {
      _isGenerating = false;
      if (result.isPossible) {
        _results = result.words;
      } else {
        _statusMessage = _impossibleMessage;
      }
    });
  }

  void _reset() {
    _generationEpoch++;
    _answerController.clear();
    setState(() {
      _tiles = List<TileState>.filled(30, TileState.gray);
      _results = const [];
      _validationMessage = null;
      _statusMessage = null;
      _isGenerating = false;
    });
  }

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 24, 20, 28 + bottomInset),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Wordle Drawer',
                    key: const Key('app-title'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      key: const Key('reset-button'),
                      onPressed: _reset,
                      icon: const Icon(Icons.restart_alt_rounded, size: 19),
                      label: const Text('Reset'),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: FeedbackGrid(
                      tiles: _tiles,
                      onTilePressed: _cycleTile,
                    ),
                  ),
                  const SizedBox(height: 26),
                  TextField(
                    key: const Key('answer-field'),
                    controller: _answerController,
                    enabled: !_isGenerating,
                    textCapitalization: TextCapitalization.characters,
                    textInputAction: TextInputAction.done,
                    autocorrect: false,
                    enableSuggestions: false,
                    maxLength: 5,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp('[a-zA-Z]')),
                      LengthLimitingTextInputFormatter(5),
                    ],
                    decoration: InputDecoration(
                      labelText: "What is the answer to today's wordle?",
                      hintText: 'Five letters',
                      counterText: '',
                      errorText: _validationMessage,
                      prefixIcon: const Icon(Icons.spellcheck_rounded),
                    ),
                    onChanged: _answerChanged,
                    onSubmitted: (_) => _generate(),
                  ),
                  const SizedBox(height: 14),
                  Semantics(
                    button: true,
                    label: _isLoading
                        ? 'Generate words, offline word list loading'
                        : 'Generate words',
                    child: FilledButton(
                      key: const Key('generate-button'),
                      onPressed:
                          _isLoading || _isGenerating || _candidates.isEmpty
                          ? null
                          : _generate,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_isLoading || _isGenerating) ...[
                            const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            const SizedBox(width: 10),
                          ] else ...[
                            const Icon(Icons.auto_awesome_rounded, size: 20),
                            const SizedBox(width: 9),
                          ],
                          const Text('Generate words'),
                        ],
                      ),
                    ),
                  ),
                  if (_isLoading) ...[
                    const SizedBox(height: 10),
                    const Text(
                      'Loading offline word list…',
                      textAlign: TextAlign.center,
                    ),
                  ],
                  if (_statusMessage case final message?) ...[
                    const SizedBox(height: 14),
                    Semantics(
                      liveRegion: true,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppTheme.raisedSurface,
                          border: Border.all(
                            color: Theme.of(context).colorScheme.error,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Text(
                            message,
                            key: const Key('status-message'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (_results.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    ResultList(words: _results),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
