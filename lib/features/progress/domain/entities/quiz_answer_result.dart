import 'package:equatable/equatable.dart';

import 'package:orbite/features/progress/domain/entities/scope_progress.dart';

class QuizAnswerResult extends Equatable {
  const QuizAnswerResult({
    required this.questionId,
    required this.correct,
    required this.correctIndex,
    required this.explanation,
    required this.scope,
    this.planetId,
    this.progress,
  });

  final int questionId;
  final bool correct;
  final int correctIndex;
  final String explanation;
  final String scope;
  final String? planetId;
  final ScopeProgress? progress;

  @override
  List<Object?> get props => [
        questionId,
        correct,
        correctIndex,
        explanation,
        scope,
        planetId,
        progress,
      ];
}
