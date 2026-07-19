import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ResultList extends StatelessWidget {
  const ResultList({super.key, required this.words})
    : assert(words.length == 6);

  final List<String> words;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('generated-results'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 10),
          child: Text('Your six guesses', style: TextStyle(fontSize: 17)),
        ),
        for (var index = 0; index < words.length; index++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppTheme.surface,
                border: Border.all(color: AppTheme.border),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 28,
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: AppTheme.muted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Semantics(
                        label: 'Guess ${index + 1}: ${words[index]}',
                        child: ExcludeSemantics(
                          child: Text(
                            words[index].toUpperCase(),
                            key: Key('result-$index'),
                            style: const TextStyle(
                              color: AppTheme.offWhite,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
