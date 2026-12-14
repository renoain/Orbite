import 'package:orbite/features/progress/data/models/scope_progress_model.dart';
import 'package:orbite/features/progress/domain/entities/quiz_answer_result.dart';

class QuizAnswerResultModel extends QuizAnswerResult {
  const QuizAnswerResultModel({
    required super.questionId,
    required super.correct,
    required super.correctIndex,
    required super.explanation,
    required super.scope,
    super.planetId,
    super.progress,
  });

  factory QuizAnswerResultModel.fromJson(Map<String, dynamic> json) {
    final rawProgress = json['progress'];
    return QuizAnswerResultModel(
      questionId: (json['question_id'] as num?)?.toInt() ?? 0,
      correct: json['correct'] as bool? ?? false,
      correctIndex: (json['correct_index'] as num?)?.toInt() ?? 0,
      explanation: json['explanation'] as String? ?? '',
      scope: json['scope'] as String? ?? '',
      planetId: json['planet_id'] as String?,
      progress: rawProgress is Map<String, dynamic>
          ? ScopeProgressModel.fromJson(rawProgress)
          : null,
    );
  }
}
