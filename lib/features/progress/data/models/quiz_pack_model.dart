import 'package:orbite/features/progress/data/models/quiz_question_model.dart';
import 'package:orbite/features/progress/data/models/scope_progress_model.dart';
import 'package:orbite/features/progress/domain/entities/quiz_pack.dart';

class QuizPackModel extends QuizPack {
  const QuizPackModel({
    required super.questions,
    super.planetId,
    super.progress,
  });

  factory QuizPackModel.fromJson(Map<String, dynamic> json) {
    final rawQuestions = json['questions'];
    final rawProgress = json['progress'];
    return QuizPackModel(
      planetId: json['planet_id'] as String?,
      questions: rawQuestions is List
          ? rawQuestions
              .whereType<Map<String, dynamic>>()
              .map(QuizQuestionModel.fromJson)
              .toList(growable: false)
          : const <QuizQuestionModel>[],
      progress: rawProgress is Map<String, dynamic>
          ? ScopeProgressModel.fromJson(rawProgress)
          : null,
    );
  }
}
