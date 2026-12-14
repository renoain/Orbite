import 'package:orbite/core/error/app_failure.dart';
import 'package:orbite/core/services/planet_passport.dart';
import 'package:orbite/core/services/trivia_progress.dart';
import 'package:orbite/core/storage/token_storage.dart';
import 'package:orbite/features/progress/data/datasources/progress_remote_data_source.dart';
import 'package:orbite/features/progress/data/models/quiz_answer_result_model.dart';
import 'package:orbite/features/progress/data/models/quiz_pack_model.dart';
import 'package:orbite/features/progress/data/models/scope_progress_model.dart';
import 'package:orbite/features/progress/domain/entities/quiz_answer_result.dart';
import 'package:orbite/features/progress/domain/entities/quiz_pack.dart';
import 'package:orbite/features/progress/domain/repositories/progress_repository.dart';

class ProgressRepositoryImpl implements ProgressRepository {
  const ProgressRepositoryImpl(this._remote, this._tokenStorage);

  final ProgressRemoteDataSource _remote;
  final TokenStorage _tokenStorage;

  @override
  Future<QuizPack> getPlanetQuiz(String planetId) =>
      _remote.getPlanetQuiz(planetId);

  @override
  Future<QuizPack> getTrivia() async {
    final pack = await _remote.getTrivia();
    if (pack.progress != null) return pack;

    final localIds = await TriviaProgress.completedQuestionIds();
    final questionIds = pack.questions.map((question) => question.id).toSet();
    final completed = localIds
        .map(int.tryParse)
        .whereType<int>()
        .where(questionIds.contains)
        .toSet();

    return QuizPackModel(
      questions: pack.questions,
      progress: ScopeProgressModel(
        total: pack.questions.length,
        correct: completed.length,
        completed:
            pack.questions.isNotEmpty && completed.length == pack.questions.length,
        completedQuestionIds: completed,
      ),
    );
  }

  @override
  Future<QuizAnswerResult> submitAnswer({
    required int questionId,
    required int choiceIndex,
    int? totalQuestions,
  }) async {
    final result = await _remote.submitAnswer(
      questionId: questionId,
      choiceIndex: choiceIndex,
    );
    if (result.progress != null || result.scope != 'trivia') return result;

    final localIds = await TriviaProgress.markCorrect(questionId.toString());
    final completed = localIds.map(int.tryParse).whereType<int>().toSet();
    final total = totalQuestions ?? completed.length;
    final correct = completed.length > total ? total : completed.length;

    return QuizAnswerResultModel(
      questionId: result.questionId,
      correct: result.correct,
      correctIndex: result.correctIndex,
      explanation: result.explanation,
      scope: result.scope,
      planetId: result.planetId,
      progress: ScopeProgressModel(
        total: total,
        correct: correct,
        completed: total > 0 && correct >= total,
        completedQuestionIds: completed,
      ),
    );
  }

  @override
  Future<Set<String>> visitedPlanets() async {
    final local = await PlanetPassport.visitedPlanets();
    if (!await _hasToken()) return local;

    try {
      final server = await _remote.passport();
      await PlanetPassport.saveAll(server);
      return server;
    } on AppFailure {
      return local;
    }
  }

  @override
  Future<void> markExplored(String planetName) async {
    await PlanetPassport.markExplored(planetName);
    if (!await _hasToken()) return;

    try {
      await _remote.markPassport(planetName);
    } on AppFailure {
      // Offline atau token tidak valid: progress lokal tetap tersimpan.
    }
  }

  Future<bool> _hasToken() async {
    try {
      final token = await _tokenStorage.read();
      return token != null && token.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}
