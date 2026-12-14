import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:orbite/core/services/trivia_progress.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('markCorrect menyimpan id pertanyaan tanpa duplikat', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    expect(await TriviaProgress.completedQuestionIds(), isEmpty);

    await TriviaProgress.markCorrect('largest_planet');
    await TriviaProgress.markCorrect('largest_planet');
    final completed = await TriviaProgress.markCorrect('red_planet');

    expect(completed, <String>{'largest_planet', 'red_planet'});
    expect(
      (await TriviaProgress.completedQuestionIds()).length,
      2,
    );
  });
}
