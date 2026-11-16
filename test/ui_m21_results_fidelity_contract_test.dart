import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/home/presentation/approved_screens.dart';

Future<void> renderResult(WidgetTester tester, Widget child, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(MaterialApp(home: child));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  testWidgets('Dula Results follows the approved responsive hierarchy', (tester) async {
    await renderResult(tester, const AdventureResultScreen(suroy: false), const Size(393, 873));
    expect(find.text('VICTORY'), findsOneWidget);
    expect(find.text('PLAY AGAIN'), findsOneWidget);
    expect(find.text('CHANGE COURT'), findsOneWidget);
    expect(find.text('EDIT BATTLE TRAY'), findsOneWidget);
    expect(find.text('RETURN TO PLAY'), findsOneWidget);
  });

  testWidgets('Journey Results follows the approved landscape hierarchy', (tester) async {
    await renderResult(tester, const AdventureResultScreen(suroy: true), const Size(1280, 800));
    expect(find.text('SIQUIJOR'), findsOneWidget);
    expect(find.text('CHAPTER COMPLETE'), findsOneWidget);
    expect(find.text('CONTINUE JOURNEY'), findsOneWidget);
    expect(find.text('VIEW CHRONICLE'), findsOneWidget);
    expect(find.text('VIEW CODEX'), findsOneWidget);
    expect(find.text('ADVENTURE MAP'), findsOneWidget);
  });
}
