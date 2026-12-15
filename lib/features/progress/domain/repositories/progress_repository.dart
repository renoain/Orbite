import 'package:orbite/features/progress/domain/entities/quiz_answer_result.dart';
import 'package:orbite/features/progress/domain/entities/quiz_pack.dart';
import 'package:orbite/features/progress/domain/entities/zodiac.dart';
import 'package:orbite/features/progress/domain/entities/daily_fact.dart';

abstract class ProgressRepository {
  Future<QuizPack> getPlanetQuiz(String planetId);

  Future<QuizPack> getTrivia();

  Future<QuizAnswerResult> submitAnswer({
    required int questionId,
    required int choiceIndex,
    int? totalQuestions,
  });

  Future<Set<String>> visitedPlanets();

  Future<void> markExplored(String planetName);

  Future<Zodiac> getZodiac({String? planetId});

  Future<DailyFact> getDailyFact({String? planetId});
}
