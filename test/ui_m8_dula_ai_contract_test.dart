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

  test('Dula vs AI preserves approved identities and fairness rules', () {
    expect(source, contains("name: maya ? 'MAYA' : 'DIEGO'"));
    expect(source, contains("['BAGUHAN', 'SANAY', 'BIHASA', 'DALUBHASA']"));
    expect(source, contains('AI receives no hidden ALN, damage, Heart, Coin, or Court advantage'));
    expect(source.toLowerCase(), isNot(contains('robot')));
    expect(source, contains("assets/ui/mockup_graphics/dula_ai/maya_opponent.png"));
    expect(source, contains("assets/ui/mockup_graphics/dula_ai/diego_opponent.png"));
    expect(source, isNot(contains("assets/ui/mockup_graphics/play/dula_ai.jpg")));
    expect(source, contains("LAKAN'S PAROL"));
    expect(source, contains("BANTAY'S SHELL"));
    expect(source, contains('mainAxisExtent: spec.isLandscape ? 400 : 365'));
    expect(source, contains('class _AiLayeredFrame'));
    expect(source, contains('class _CeremonialBeginButton'));
    expect(source, contains("'BAGUHAN' => Icons.wb_sunny_outlined"));
    expect(source, contains('icon: spec.isLandscape ? _difficultyIcon(level) : null'));
    expect(source, contains('Widget build(BuildContext context) => Stack('));
    expect(source, contains('Positioned.fill('));
  });

  testWidgets('AI opponent choice renders on phone portrait', (tester) async {
    await _render(tester, const Size(393, 873), const DulaAiScreen());
    expect(find.text('MAYA'), findsOneWidget);
    expect(find.text('DIEGO'), findsOneWidget);
    expect(find.text('CHOOSE YOUR OPPONENT'), findsOneWidget);
  });

  testWidgets('AI opponent choice renders on tablet landscape', (tester) async {
    await _render(tester, const Size(1280, 800), const DulaAiScreen());
    expect(find.text('CRIMSON SUN'), findsOneWidget);
    expect(find.text('AZURE TIDE'), findsOneWidget);
    expect(find.text("LAKAN'S PAROL"), findsOneWidget);
    expect(find.text("BANTAY'S SHELL"), findsOneWidget);
  });

  testWidgets('AI opponent choice remains safe on small phone portrait', (tester) async {
    await _render(tester, const Size(360, 720), const DulaAiScreen());
    expect(find.text('MAYA'), findsOneWidget);
    expect(find.text('DIEGO'), findsOneWidget);
  });

  testWidgets('AI setup renders responsively and changes difficulty', (tester) async {
    await _render(tester, const Size(393, 873), const AiSetupScreen(duelist: 'MAYA'));
    expect(find.text('BAGUHAN'), findsOneWidget);
    expect(find.text('SANAY'), findsOneWidget);
    expect(find.text('BIHASA'), findsOneWidget);
    expect(find.text('DALUBHASA'), findsOneWidget);
    await tester.tap(find.text('BIHASA'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('BEGIN DULA'), findsOneWidget);
  });

  testWidgets('AI setup uses split composition in tablet landscape', (tester) async {
    await _render(tester, const Size(1280, 800), const AiSetupScreen(duelist: 'DIEGO'));
    expect(find.text('BATTLE TRAY'), findsOneWidget);
    expect(find.text('COURT'), findsOneWidget);
    expect(find.text('CHANGE COURT'), findsOneWidget);
  });
}
