import 'package:equatable/equatable.dart';

import 'package:orbite/features/progress/domain/entities/quiz_question.dart';
import 'package:orbite/features/progress/domain/entities/scope_progress.dart';

class QuizPack extends Equatable {
  const QuizPack({
    required this.questions,
    this.planetId,
    this.progress,
  });

  final List<QuizQuestion> questions;
  final String? planetId;
  final ScopeProgress? progress;

  @override
  List<Object?> get props => [questions, planetId, progress];
}
