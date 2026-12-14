import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:orbite/core/widgets/home_tutorial.dart';
import 'package:orbite/features/home/presentation/pages/cosmic_explore.dart';

import 'support/fake_planets.dart';

void main() {
  testWidgets('tutorial walks through steps and remembers completion', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final keys = HomeTutorialKeys();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Stack(
            children: [
              SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(
                      key: keys.hero,
                      height: 100,
                      width: double.infinity,
                    ),
                    SizedBox(
                      key: keys.menu,
                      height: 100,
                      width: double.infinity,
                    ),
                    SizedBox(
                      key: keys.passport,
                      height: 100,
                      width: double.infinity,
                    ),
                  ],
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: SizedBox(
                  key: keys.navbar,
                  height: 60,
                  width: double.infinity,
                ),
              ),
              Center(
                child: Builder(
                  builder: (context) => FilledButton(
                    onPressed: () => HomeTutorial.show(context, keys),
                    child: const Text('Mulai tutorial'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.text('Mulai tutorial'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(find.text('Planet hari ini'), findsOneWidget);
    expect(find.text('Lanjut'), findsOneWidget);
    expect(find.text('Lewati'), findsOneWidget);
    expect(find.text('1/4'), findsOneWidget);

    await tester.tap(find.text('Lanjut'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();

    expect(find.text('Menu jelajah'), findsOneWidget);
    expect(find.text('2/4'), findsOneWidget);

    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();

    expect(find.text('Menu jelajah'), findsNothing);
    expect(await HomeTutorial.hasBeenSeen(), isTrue);
  });

  testWidgets('CosmicExplore reports ready once planets are loaded', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    var ready = false;

    await tester.pumpWidget(
      MaterialApp(
        home: CosmicExplore(
          loadPlanets: () async => fakePlanets(),
          onReady: () => ready = true,
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();

    expect(ready, isTrue);
  });
}
