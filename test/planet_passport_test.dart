import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:orbite/core/services/planet_passport.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('markExplored menambah planet ke paspor sekali saja', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    expect(await PlanetPassport.isExplored('Bumi'), isFalse);

    await PlanetPassport.markExplored('Bumi');
    await PlanetPassport.markExplored('Bumi');

    expect(await PlanetPassport.isExplored('Bumi'), isTrue);
    expect(await PlanetPassport.visitedPlanets(), <String>{'Bumi'});

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('visited_planets'), <String>['Bumi']);
  });
}
