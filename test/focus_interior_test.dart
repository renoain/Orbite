import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:orbite/features/interior/presentation/pages/interior_page.dart';
import 'package:orbite/features/planet_focus/presentation/pages/planet_focus_page.dart';
import 'package:orbite/features/planet_focus/presentation/widgets/planet_cross_section.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Map<String, dynamic> layerData;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final raw = await rootBundle.loadString('assets/mock/layers.json');
    layerData = json.decode(raw) as Map<String, dynamic>;
  });

  Future<void> pumpFocusPage(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PlanetFocusPage(
          planetName: 'Bumi',
          loadLayerData: () async => layerData,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  testWidgets('PlanetFocusPage renders the cross-section and layer rail', (
    tester,
  ) async {
    await pumpFocusPage(tester);

    expect(find.byType(PlanetCrossSection), findsOneWidget);
    expect(find.byTooltip('Detail lapisan Inti Bumi'), findsOneWidget);
    expect(find.byTooltip('Atmosfer'), findsOneWidget);
  });

  testWidgets('Hotspot opens the layer detail sheet and closes again', (
    tester,
  ) async {
    await pumpFocusPage(tester);

    await tester.tap(find.byTooltip('Detail lapisan Inti Bumi'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Struktur dalam Bumi'), findsOneWidget);
    expect(find.text('Fakta planet'), findsOneWidget);
    expect(find.text('4000-6000 °C'), findsWidgets);

    await tester.tap(find.byTooltip('Tutup'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Struktur dalam Bumi'), findsNothing);
  });

  testWidgets('Mark explored updates the planet passport', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await pumpFocusPage(tester);

    final markButton = find.text('Tandai Sudah Dijelajahi');
    await tester.ensureVisible(markButton);
    await tester.pump();
    await tester.tap(markButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Sudah Dijelajahi'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('visited_planets'), contains('Bumi'));
  });

  testWidgets('PlanetFocusPage holds a 320 px width', (tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpFocusPage(tester);

    expect(find.byType(PlanetCrossSection), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('InteriorPage renders', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: InteriorPage(planetName: 'Bumi')),
    );
    await tester.pump();
    expect(find.byType(Stack), findsWidgets);
  });
}
