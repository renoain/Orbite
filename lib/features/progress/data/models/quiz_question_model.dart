import 'package:orbite/features/progress/domain/entities/quiz_question.dart';

class QuizQuestionModel extends QuizQuestion {
  const QuizQuestionModel({
    required super.id,
    required super.question,
    required super.options,
  });

  factory QuizQuestionModel.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'];
    return QuizQuestionModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      question: json['question'] as String? ?? '',
      options: rawOptions is List
          ? rawOptions.whereType<String>().toList(growable: false)
          : const <String>[],
    );
  }
}
