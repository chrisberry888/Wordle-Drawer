import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'services/word_generator.dart';
import 'services/word_repository.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const WordleDrawerApp());
}

class WordleDrawerApp extends StatelessWidget {
  const WordleDrawerApp({super.key, this.wordRepository, this.wordGenerator});

  final WordRepository? wordRepository;
  final WordGenerator? wordGenerator;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wordle Drawer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: HomeScreen(
        wordRepository: wordRepository,
        wordGenerator: wordGenerator,
      ),
    );
  }
}
