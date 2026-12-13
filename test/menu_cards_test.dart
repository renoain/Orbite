import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:orbite/features/home/presentation/pages/cosmic_explore.dart';
import 'package:orbite/features/learn/presentation/pages/learn_page.dart';

import 'support/fake_planets.dart';

Future<void> _waitForLoad(WidgetTester tester) async {
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
  });
  await tester.pump();
}

void _useScreen(WidgetTester tester, {double height = 1000}) {
  tester.view.physicalSize = Size(360, height);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('Menu cards render icons and navigate', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _useScreen(tester);

    await tester.pumpWidget(
      MaterialApp(
        home: LearnPage(loadPlanets: () async => fakePlanets()),
        routes: {
          '/planets': (_) => const Scaffold(body: Text('Tujuan Daftar Planet')),
        },
      ),
    );
    await tester.pump();
    await _waitForLoad(tester);

    expect(find.text('Menu'), findsOneWidget);
    expect(find.byIcon(Icons.public), findsOneWidget);

    await tester.ensureVisible(find.text('Daftar Planet'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Daftar Planet'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Tujuan Daftar Planet'), findsOneWidget);
  });

  testWidgets('Explore rail renders icons and navigates', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _useScreen(tester);

    await tester.pumpWidget(
      MaterialApp(
        home: CosmicExplore(loadPlanets: () async => fakePlanets()),
        routes: {
          '/solar-system': (_) => const Scaffold(body: Text('Tujuan Tata Surya')),
        },
      ),
    );
    await tester.pump();
    await _waitForLoad(tester);

    await tester.scrollUntilVisible(
      find.text('Solar System'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byIcon(Icons.public), findsOneWidget);

    await tester.tap(find.text('Solar System'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Tujuan Tata Surya'), findsOneWidget);
  });
}
