import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/app/app_state.dart';
import 'package:pisonet_adventures/features/home/presentation/approved_screens.dart';
import 'package:pisonet_adventures/features/home/presentation/play_screen.dart';

Widget _host(AppState state, Widget screen) => AppStateScope(
      state: state,
      child: MaterialApp(home: screen),
    );

void main() {
  final approved = File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();
  final tray = File('lib/features/home/presentation/play_screen.dart').readAsStringSync();

  test('Battle Tray preserves the singular cosmetic device protocol', () {
    expect(approved, contains('Equip one Bisig Device or Angkol Bag'));
    expect(approved, contains('COSMETIC ONLY · NO GAMEPLAY EFFECT'));
    expect(approved, contains('Devices never change ALN, Coin legality, tray capacity, rank, or gameplay'));
    expect(approved, contains('state.equipSummoningDevice(name)'));
  });

  test('real Battle Tray and Dev Tray share the approved responsive carousel', () {
    expect(tray, contains('Widget carousel() => testTrayCarousel()'));
    expect(tray, contains('portraitPhone\n                      ? 210.0'));
    expect(tray, contains('tabletPortrait\n                          ? 280.0'));
    expect(tray, contains("label: 'DETAILS'"));
    expect(tray, contains("label: 'REPLACE'"));
    expect(tray, contains("label: 'REMOVE'"));
  });

  testWidgets('Battle Tray overview renders on phone portrait', (tester) async {
    tester.view.physicalSize = const Size(393, 873);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState();

    await tester.pumpWidget(_host(state, const BattleTrayHubScreen()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('SUMMONING DEVICE'), findsOneWidget);
    expect(find.text('OPEN 12-COIN CAROUSEL'), findsOneWidget);
  });

  testWidgets('Battle Tray overview renders two columns in tablet landscape', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState();

    await tester.pumpWidget(_host(state, const BattleTrayHubScreen()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('TRAY CHECK'), findsOneWidget);
    expect(find.text('COLLECTION'), findsOneWidget);
  });

  testWidgets('Summoning selection equips exactly the chosen cosmetic item', (tester) async {
    tester.view.physicalSize = const Size(800, 1280);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState();

    await tester.pumpWidget(_host(state, const SummoningDeviceScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('BISIG BRASS'));
    await tester.pump();

    expect(state.equippedSummoningDevice, 'Bisig Brass');
    expect(tester.takeException(), isNull);
  });

  testWidgets('real Battle Tray carousel paints in phone portrait', (tester) async {
    tester.view.physicalSize = const Size(393, 873);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = AppState();

    await tester.pumpWidget(_host(state, const TrayScreen(testTray: false)));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('YOUR TRAY'), findsOneWidget);
    expect(find.text('12 / 12'), findsOneWidget);
  });
}
