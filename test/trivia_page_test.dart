import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:orbite/features/progress/domain/entities/quiz_answer_result.dart';
import 'package:orbite/features/progress/domain/entities/quiz_pack.dart';
import 'package:orbite/features/progress/domain/entities/quiz_question.dart';
import 'package:orbite/features/progress/domain/entities/scope_progress.dart';
import 'package:orbite/features/progress/domain/entities/zodiac.dart';
import 'package:orbite/features/progress/domain/entities/daily_fact.dart';
import 'package:orbite/features/progress/domain/repositories/progress_repository.dart';
import 'package:orbite/features/trivia/presentation/pages/trivia_page.dart';

class _FakeProgressRepository implements ProgressRepository {
  _FakeProgressRepository({
    required this.questions,
    required this.correctIndices,
  });

  final List<QuizQuestion> questions;
  final Map<int, int> correctIndices;
  final Set<int> _correct = <int>{};

  ScopeProgress get _progress => ScopeProgress(
        total: questions.length,
        correct: _correct.length,
        completed:
            questions.isNotEmpty && _correct.length == questions.length,
        completedQuestionIds: Set<int>.of(_correct),
      );

  @override
  Future<QuizPack> getTrivia() async => QuizPack(
        questions: questions,
        progress: _progress,
      );

  @override
  Future<QuizPack> getPlanetQuiz(String planetId) async => QuizPack(
        questions: questions,
        planetId: planetId,
        progress: _progress,
      );

  @override
  Future<Zodiac> getZodiac({String? planetId}) => throw UnimplementedError();

  @override
  Future<DailyFact> getDailyFact({String? planetId}) => throw UnimplementedError();

  @override
  Future<QuizAnswerResult> submitAnswer({
    required int questionId,
    required int choiceIndex,
    int? totalQuestions,
  }) async {
    final correctIndex = correctIndices[questionId] ?? 0;
    final correct = choiceIndex == correctIndex;
    if (correct) _correct.add(questionId);

    return QuizAnswerResult(
      questionId: questionId,
      correct: correct,
      correctIndex: correctIndex,
      explanation: 'Penjelasan untuk $questionId.',
      scope: 'trivia',
      progress: _progress,
    );
  }

  @override
  Future<Set<String>> visitedPlanets() async => <String>{};

  @override
  Future<void> markExplored(String planetName) async {}
}

void main() {
  testWidgets('TriviaPage marks correct answers and restarts', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final questions = [
      const QuizQuestion(
        id: 1,
        question: 'Planet terbesar di tata surya adalah?',
        options: ['Mars', 'Jupiter', 'Saturnus', 'Neptunus'],
      ),
      const QuizQuestion(
        id: 2,
        question: 'Planet merah dikenal sebagai?',
        options: ['Mars', 'Venus', 'Bumi'],
      ),
    ];
    final repository = _FakeProgressRepository(
      questions: questions,
      correctIndices: {1: 1, 2: 0},
    );

    await tester.pumpWidget(
      MaterialApp(home: TriviaPage(repository: repository)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pertanyaan 1 dari 2'), findsOneWidget);
    expect(find.text('Dikuasai 0/2'), findsOneWidget);

    await tester.tap(find.text('Jupiter'));
    await tester.pumpAndSettle();
    expect(find.text('Benar!'), findsOneWidget);
    expect(find.text('Dikuasai 1/2'), findsOneWidget);

    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Pertanyaan 2 dari 2'), findsOneWidget);

    await tester.tap(find.text('Mars'));
    await tester.pumpAndSettle();
    expect(find.text('Benar!'), findsOneWidget);
    expect(find.text('Dikuasai 2/2'), findsOneWidget);

    await tester.tap(find.text('Lihat Skor'));
    await tester.pumpAndSettle();
    expect(find.text('Trivia selesai'), findsOneWidget);
    expect(find.text('100% benar'), findsOneWidget);

    await tester.tap(find.text('Main Lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Pertanyaan 1 dari 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
