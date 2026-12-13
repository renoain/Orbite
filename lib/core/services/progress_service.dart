import 'package:shared_preferences/shared_preferences.dart';

class ProgressService {
  ProgressService._();

  static final ProgressService _instance = ProgressService._();
  static ProgressService get instance => _instance;

  late final SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Planet yang sudah dikunjungi
  Future<void> markPlanetVisited(String planetId) async {
    await _prefs.setBool('planet_visited_$planetId', true);
  }

  Future<bool> isPlanetVisited(String planetId) async {
    return _prefs.getBool('planet_visited_$planetId') ?? false;
  }

  Future<Map<String, bool>> getAllVisitedPlanets() async {
    final keys = _prefs.getKeys();
    final Map<String, bool> result = {};
    for (final key in keys) {
      if (key.startsWith('planet_visited_')) {
        final planetId = key.replaceFirst('planet_visited_', '');
        result[planetId] = _prefs.getBool(key) ?? false;
      }
    }
    return result;
  }

  /// Skor kuis terakhir
  Future<void> saveQuizScore(int score) async {
    await _prefs.setInt('last_quiz_score', score);
  }

  Future<int?> getLastQuizScore() async {
    return _prefs.getInt('last_quiz_score');
  }

  Future<int> getQuizAttemptCount() async {
    return _prefs.getInt('quiz_attempt_count') ?? 0;
  }

  Future<void> incrementQuizAttemptCount() async {
    final current = await getQuizAttemptCount();
    await _prefs.setInt('quiz_attempt_count', current + 1);
  }
}
