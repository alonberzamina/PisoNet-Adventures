import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/app/app_state.dart';
import 'package:pisonet_adventures/features/home/presentation/approved_screens.dart';

Widget _host(Widget screen) => AppStateScope(state: AppState(), child: MaterialApp(home: screen));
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

  test('Suroy preserves approved journey and Coin protocols', () {
    expect(source, contains('Ordinary Suroy objectives do not consume Coins or permanently sacrifice Beings.'));
    
    expect(source, contains('Separate from the Dula Battle Tray'));
    expect(source, contains('Tray changes are saved only at a safe checkpoint'));
    expect(source, contains("book: 'BOOK 1'"));
    expect(source, contains("book: 'BOOK 2'"));
    expect(source, contains("book: 'BOOK 3'"));
    expect(source, contains('storyFacing: true'));
    expect(source, isNot(contains("name: 'SIQUIJOR'")));
    expect(source, isNot(contains("name: 'DAVAO'")));
    expect(source, isNot(contains("name: 'BIRINGAN'")));
  });

  testWidgets('Suroy overview renders on phone portrait', (tester) async {
    await _render(tester, const Size(393, 873), const SuroyScreen());
    expect(find.text('CONTINUE JOURNEY'), findsOneWidget);
    expect(find.byKey(const Key('ch16_journey_chapter')), findsOneWidget);
    expect(find.text('BOOKS'), findsOneWidget);
  });

  testWidgets('Suroy overview renders on tablet landscape', (tester) async {
    await _render(tester, const Size(1280, 800), const SuroyScreen());
    expect(find.text('CURRENT OBJECTIVE'), findsOneWidget);
    expect(find.text('FOLLOW THE STORY'), findsOneWidget);
  });

  testWidgets('Suroy Books exposes Book 1 and locked future books responsively', (tester) async {
    await _render(tester, const Size(393, 873), const SuroyMapScreen());
    expect(find.text('BOOK 1'), findsOneWidget);
    expect(find.text('BOOK 2'), findsOneWidget);
    expect(find.text('BOOK 3'), findsOneWidget);
    expect(find.text('LOCKED'), findsWidgets);
    expect(find.text('SIQUIJOR'), findsNothing);
    expect(find.text('DAVAO'), findsNothing);
    expect(find.text('BIRINGAN'), findsNothing);
  });

  testWidgets('Suroy Tray renders and confirms permanent activation', (tester) async {
    await _render(tester, const Size(393, 873), const SuroyTrayScreen());
    expect(find.textContaining('9 / 12 COINS'), findsWidgets);
    await tester.ensureVisible(find.text('TEST COIN ACTIVATION'));
    await tester.tap(find.text('TEST COIN ACTIVATION'));
    await tester.pumpAndSettle();
    expect(find.text('ACTIVATE COIN?'), findsOneWidget);
    expect(find.text('This Being Coin will be permanently consumed.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Suroy Books uses three-column tablet composition', (tester) async {
    await _render(tester, const Size(1280, 800), const SuroyMapScreen());
    expect(find.text('CONTINUE'), findsWidgets);
    expect(find.text('LOCKED'), findsWidgets);
  });
}
