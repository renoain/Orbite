import 'package:equatable/equatable.dart';

class ScopeProgress extends Equatable {
  const ScopeProgress({
    required this.total,
    required this.correct,
    required this.completed,
    required this.completedQuestionIds,
  });

  final int total;
  final int correct;
  final bool completed;
  final Set<int> completedQuestionIds;

  @override
  List<Object?> get props => [total, correct, completed, completedQuestionIds];
}
