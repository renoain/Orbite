import 'package:shared_preferences/shared_preferences.dart';

class PlanetPassport {
  PlanetPassport._();

  static const String _visitedKey = 'visited_planets';

  static Future<Set<String>> visitedPlanets() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_visitedKey) ?? const <String>[]).toSet();
  }

  static Future<bool> isExplored(String planetName) async {
    final visited = await visitedPlanets();
    return visited.contains(planetName);
  }

  static Future<void> markExplored(String planetName) async {
    final prefs = await SharedPreferences.getInstance();
    final visited = prefs.getStringList(_visitedKey) ?? <String>[];
    if (visited.contains(planetName)) return;
    visited.add(planetName);
    await prefs.setStringList(_visitedKey, visited);
  }

  static Future<void> saveAll(Set<String> planetNames) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_visitedKey, planetNames.toList());
  }
}
