import 'package:orbite/features/progress/domain/entities/scope_progress.dart';

class ScopeProgressModel extends ScopeProgress {
  const ScopeProgressModel({
    required super.total,
    required super.correct,
    required super.completed,
    required super.completedQuestionIds,
  });

  factory ScopeProgressModel.fromJson(Map<String, dynamic> json) {
    final rawIds = json['completed_question_ids'];
    return ScopeProgressModel(
      total: (json['total'] as num?)?.toInt() ?? 0,
      correct: (json['correct'] as num?)?.toInt() ?? 0,
      completed: json['completed'] as bool? ?? false,
      completedQuestionIds: rawIds is List
          ? rawIds.whereType<num>().map((value) => value.toInt()).toSet()
          : <int>{},
    );
  }
}
