import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:orbite/features/trivia/presentation/pages/trivia_page.dart';

Future<void> _tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
}

final _questions = [
  Question(
    id: 'q1',
    question: 'Ibu kota Indonesia adalah?',
    options: ['Bandung', 'Jakarta', 'Surabaya'],
    correctIndex: 1,
    explanation: 'Jakarta adalah ibu kota Indonesia.',
  ),
  Question(
    id: 'q2',
    question: 'Planet yang dikenal sebagai planet merah?',
    options: ['Mars', 'Venus', 'Bumi'],
    correctIndex: 0,
    explanation: 'Mars tampak merah karena oksida besi.',
  ),
];

void main() {
  testWidgets('TriviaPage marks correct answers and restarts', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(home: TriviaPage(questions: _questions)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pertanyaan 1 dari 2'), findsOneWidget);
    expect(
      find.text('Progres trivia: 0/2 pertanyaan sudah dijawab benar'),
      findsOneWidget,
    );

    await _tapText(tester, 'Jakarta');
    expect(find.text('Benar!'), findsOneWidget);
    expect(
      find.text('Progres trivia: 1/2 pertanyaan sudah dijawab benar'),
      findsOneWidget,
    );

    await _tapText(tester, 'Lanjut');
    await _tapText(tester, 'Mars');
    expect(find.text('Benar!'), findsOneWidget);

    await _tapText(tester, 'Lihat Skor');
    expect(find.text('Trivia selesai'), findsOneWidget);
    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.text('100% benar'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(
      prefs.getStringList('trivia_correct_question_ids'),
      containsAll(<String>['q1', 'q2']),
    );

    await _tapText(tester, 'Main Lagi');
    expect(find.text('Pertanyaan 1 dari 2'), findsOneWidget);
    expect(
      find.text('Progres trivia: 2/2 pertanyaan sudah dijawab benar'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
