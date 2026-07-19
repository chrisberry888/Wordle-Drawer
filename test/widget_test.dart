import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordle_drawer/main.dart';
import 'package:wordle_drawer/services/word_repository.dart';

class _FakeWordRepository implements WordRepository {
  const _FakeWordRepository(this.words);

  final List<String> words;

  @override
  Future<List<String>> loadCandidates() async => words;
}

void main() {
  const repository = _FakeWordRepository(['angry', 'brick', 'crane']);

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const WordleDrawerApp(wordRepository: repository));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the full initial UI without phone-sized overflow', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.text('Wordle Drawer'), findsOneWidget);
    expect(find.byKey(const Key('feedback-grid')), findsOneWidget);
    expect(find.byKey(const Key('answer-field')), findsOneWidget);
    expect(find.text('Generate words'), findsOneWidget);
    for (var index = 0; index < 30; index++) {
      expect(find.byKey(Key('tile-$index')), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('tile cycles gray to green to yellow to gray', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester);
    final tile = find.byKey(const Key('tile-0'));

    expect(tester.getSemantics(tile).label, contains('gray'));
    await tester.tap(tile);
    await tester.pump();
    expect(tester.getSemantics(tile).label, contains('green'));
    await tester.tap(tile);
    await tester.pump();
    expect(tester.getSemantics(tile).label, contains('yellow'));
    await tester.tap(tile);
    await tester.pump();
    expect(tester.getSemantics(tile).label, contains('gray'));
    semantics.dispose();
  });

  testWidgets('invalid answer is rejected and non-letters are filtered', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.enterText(find.byKey(const Key('answer-field')), 'ab1 c!');
    await tester.tap(find.byKey(const Key('generate-button')));
    await tester.pump();

    final field = tester.widget<TextField>(
      find.byKey(const Key('answer-field')),
    );
    expect(field.controller?.text, 'abc');
    expect(find.text('Enter a valid 5-letter word.'), findsOneWidget);
    expect(find.byKey(const Key('generated-results')), findsNothing);

    await tester.tap(find.byKey(const Key('reset-button')));
    await tester.pump();
    expect(find.text('Enter a valid 5-letter word.'), findsNothing);
  });

  testWidgets('reset clears all tiles, input, results, and messages', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester);

    await tester.tap(find.byKey(const Key('tile-0')));
    await tester.enterText(find.byKey(const Key('answer-field')), 'apple');
    await tester.tap(find.byKey(const Key('generate-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('generated-results')), findsOneWidget);
    expect(find.text('ANGRY'), findsOneWidget);

    await tester.tap(find.byKey(const Key('reset-button')));
    await tester.pump();

    final field = tester.widget<TextField>(
      find.byKey(const Key('answer-field')),
    );
    expect(field.controller?.text, isEmpty);
    expect(find.byKey(const Key('generated-results')), findsNothing);
    expect(find.byKey(const Key('status-message')), findsNothing);
    expect(find.text('Enter a valid 5-letter word.'), findsNothing);
    for (var index = 0; index < 30; index++) {
      expect(
        tester.getSemantics(find.byKey(Key('tile-$index'))).label,
        contains('gray'),
      );
    }
    semantics.dispose();
  });

  testWidgets('early all-green row shows the exact impossible message', (
    tester,
  ) async {
    await pumpApp(tester);
    for (var index = 0; index < 5; index++) {
      await tester.tap(find.byKey(Key('tile-$index')));
    }
    await tester.enterText(find.byKey(const Key('answer-field')), 'apple');
    await tester.tap(find.byKey(const Key('generate-button')));
    await tester.pumpAndSettle();

    expect(
      find.text('This grid is not possible to create with the given word'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('generated-results')), findsNothing);

    await tester.tap(find.byKey(const Key('reset-button')));
    await tester.pump();
    expect(find.byKey(const Key('status-message')), findsNothing);
  });
}
