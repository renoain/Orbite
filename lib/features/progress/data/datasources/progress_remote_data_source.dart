import 'package:orbite/core/api/api_client.dart';
import 'package:orbite/core/error/app_failure.dart';
import 'package:orbite/features/progress/data/models/daily_fact_model.dart';
import 'package:orbite/features/progress/data/models/quiz_answer_result_model.dart';
import 'package:orbite/features/progress/data/models/quiz_pack_model.dart';
import 'package:orbite/features/progress/data/models/zodiac_model.dart';

class ProgressRemoteDataSource {
  const ProgressRemoteDataSource(this._client);

  final ApiClient _client;

  Future<QuizPackModel> getPlanetQuiz(String planetId) async {
    final response = await _client.get('/planets/$planetId/quiz');
    return QuizPackModel.fromJson(_dataMap(response));
  }

  Future<QuizPackModel> getTrivia() async {
    final response = await _client.get('/quizzes/trivia');
    return QuizPackModel.fromJson(_dataMap(response));
  }

  Future<QuizAnswerResultModel> submitAnswer({
    required int questionId,
    required int choiceIndex,
  }) async {
    final response = await _client.post(
      '/quizzes/answers',
      data: {
        'question_id': questionId,
        'choice_index': choiceIndex,
      },
    );
    return QuizAnswerResultModel.fromJson(_dataMap(response));
  }

  Future<ZodiacModel> getZodiac({String? planetId}) async {
    final response = await _client.get(
      '/quizzes/zodiac',
      query: {'planet_id': planetId},
    );
    return ZodiacModel.fromJson(_dataMap(response));
  }

  Future<DailyFactModel> getDailyFact({String? planetId}) async {
    final response = await _client.get(
      '/quizzes/daily-fact',
      query: {'planet_id': planetId},
    );
    return DailyFactModel.fromJson(_dataMap(response));
  }

  Future<Set<String>> passport() async {
    final response = await _client.get('/me/passport');
    final data = _dataMap(response);
    final ids = data['planet_ids'];
    return ids is List
        ? ids.whereType<String>().toSet()
        : <String>{};
  }

  Future<void> markPassport(String planetName) async {
    await _client.post(
      '/me/passport',
      data: {'planet_id': planetName},
    );
  }

  Map<String, dynamic> _dataMap(Map<String, dynamic> response) {
    final data = response['data'];
    if (data is Map<String, dynamic>) return data;
    throw const AppFailure(
      'Format respons server tidak valid.',
      kind: FailureKind.server,
    );
  }
}
