enum QuestionType { multipleChoice, match, trueFalse }

class Question {
  final String text;
  final List<String>? options;
  final int? correctIndex;
  final String? correctAnswer;
  final String? explanation;
  final QuestionType type;
  final String? imagePath;

  Question({
    required this.text,
    this.options,
    this.correctIndex,
    this.correctAnswer,
    this.explanation,
    required this.type,
    this.imagePath,
  });
}