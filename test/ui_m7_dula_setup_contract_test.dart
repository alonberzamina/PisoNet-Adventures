import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/app/app_state.dart';
import 'package:pisonet_adventures/features/home/presentation/approved_screens.dart';

Widget _host(Widget screen) => AppStateScope(
      state: AppState(),
      child: MaterialApp(home: screen),
    );

Future<void> _render(WidgetTester tester, Size size, Widget screen) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(_host(screen));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  final source = File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();

  test('Dula setup preserves approved Court policy contracts', () {
    expect(source, contains("mode: 'RANKED', courtSelectable: false"));
    expect(source, contains("mode: 'UNRANKED', courtSelectable: false"));
    expect(source, contains("mode: 'DIRECT MATCH', courtSelectable: true"));
    expect(source, contains('LocalDulaLobbyScreen.host'));
    expect(source, contains('LocalDulaLobbyScreen.join'));
    expect(source, contains('MATCHMAKING ASSIGNED'));
    expect(source, contains('Both players must confirm every change'));
    expect(source, contains('mainAxisExtent: spec.isLandscape ? (cards.length == 2 ? 380 : 285) : 300'));
  });

  testWidgets('Dula connection choice renders on phone portrait', (tester) async {
    await _render(tester, const Size(393, 873), const DulaModeScreen());
    expect(find.text('ONLINE'), findsOneWidget);
    expect(find.text('LOCAL / WI-FI'), findsWidgets);
  });

  testWidgets('Dula connection choice remains safe on small phone portrait', (tester) async {
    await _render(tester, const Size(360, 720), const DulaModeScreen());
    expect(find.text('ONLINE'), findsOneWidget);
    expect(find.text('COURT SELECTABLE'), findsOneWidget);
  });

  testWidgets('Online match types render on tablet landscape', (tester) async {
    await _render(tester, const Size(1280, 800), const OnlineDulaScreen());
    expect(find.text('RANKED'), findsOneWidget);
    expect(find.text('UNRANKED'), findsOneWidget);
    expect(find.text('DIRECT MATCH'), findsOneWidget);
    expect(find.text('COURT ASSIGNED'), findsNWidgets(2));
  });

  testWidgets('Ranked setup disables free Court selection', (tester) async {
    await _render(tester, const Size(393, 873), const MatchPreparationScreen(mode: 'RANKED', courtSelectable: false));
    expect(find.text('MATCHMAKING ASSIGNED'), findsOneWidget);
    expect(find.text('COURT ASSIGNED LATER'), findsOneWidget);
    expect(find.text('START MATCHMAKING'), findsOneWidget);
  });

  testWidgets('Direct setup enables Court selection in landscape', (tester) async {
    await _render(tester, const Size(1280, 800), const MatchPreparationScreen(mode: 'DIRECT MATCH', courtSelectable: true));
    expect(find.text('COURT NOT SELECTED'), findsOneWidget);
    expect(find.text('SELECT COURT'), findsOneWidget);
    expect(find.text('CONFIRM READY'), findsOneWidget);
  });

  testWidgets('Court selector renders all approved Courts on phone', (tester) async {
    await _render(tester, const Size(393, 873), const CourtSelectionPlaceholder());
    expect(find.text('SIQUIJOR'), findsOneWidget);
    expect(find.text('DAVAO'), findsOneWidget);
    expect(find.text('BIRINGAN'), findsOneWidget);
  });
}

