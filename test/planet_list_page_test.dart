import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:orbite/features/planet_focus/presentation/pages/planet_focus_page.dart';
import 'package:orbite/features/solar_system/presentation/pages/planet_list_page.dart';

import 'support/fake_planets.dart';

void main() {
  testWidgets('PlanetListPage renders grid', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.pumpWidget(
      MaterialApp(home: PlanetListPage(loadPlanets: () async => fakePlanets())),
    );
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
    expect(find.byType(GridView), findsOneWidget);
  });

  testWidgets('Tap planet card opens PlanetFocusPage', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.pumpWidget(
      MaterialApp(
        home: PlanetListPage(loadPlanets: () async => fakePlanets()),
        routes: {
          '/planet-focus': (_) =>
              const PlanetFocusPage(planetName: 'Bumi'),
        },
      ),
    );
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();

    final card = find.text('Bumi');
    await tester.ensureVisible(card);
    await tester.pump();
    await tester.tap(card);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(PlanetFocusPage), findsOneWidget);
  });
}
