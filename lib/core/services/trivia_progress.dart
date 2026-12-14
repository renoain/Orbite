import 'package:shared_preferences/shared_preferences.dart';

class TriviaProgress {
  TriviaProgress._();

  static const String _completedKey = 'trivia_correct_question_ids';

  static Future<Set<String>> completedQuestionIds() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_completedKey) ?? const <String>[]).toSet();
  }

  static Future<Set<String>> markCorrect(String questionId) async {
    final prefs = await SharedPreferences.getInstance();
    final completed =
        (prefs.getStringList(_completedKey) ?? const <String>[]).toSet();
    if (completed.add(questionId)) {
      await prefs.setStringList(_completedKey, completed.toList());
    }
    return completed;
  }
}
