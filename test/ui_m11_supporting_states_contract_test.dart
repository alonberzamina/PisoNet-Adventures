import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/home/presentation/approved_screens.dart';

Future<void> _render(WidgetTester tester, Widget child, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(MaterialApp(home: child));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  testWidgets('account sign in reflows on phone portrait', (tester) async {
    await _render(tester, const AccountFormScreen(mode: 'SIGN IN'), const Size(393, 873));
    expect(find.text('YOUR ADVENTURE, SECURED'), findsOneWidget);
    expect(find.byKey(const Key('account-email')), findsOneWidget);
    expect(find.text('FORGOT PASSWORD?'), findsOneWidget);
  });

  testWidgets('account creation reflows on tablet landscape', (tester) async {
    await _render(tester, const AccountFormScreen(mode: 'CREATE ACCOUNT'), const Size(1280, 800));
    expect(find.text('I agree to the '), findsOneWidget);
    expect(find.text('TERMS'), findsWidgets);
    expect(find.text('PRIVACY POLICY'), findsWidgets);
    expect(find.text('CREATE ACCOUNT'), findsWidgets);
  });

  testWidgets('legal reader is scrollable and exposes approved sections', (tester) async {
    await _render(tester, const LegalReaderScreen(title: 'PRIVACY POLICY'), const Size(393, 873));
    expect(find.text('DATA WE USE'), findsOneWidget);
    expect(find.text('LOCAL PROGRESS'), findsOneWidget);
    expect(find.text('PLAYER CONTROL'), findsOneWidget);
  });

  testWidgets('offline and error states render without overflow', (tester) async {
    await _render(tester, const PisonetSystemStateScreen(state: PisonetSystemState.offline), const Size(393, 873));
    expect(find.text('OFFLINE'), findsOneWidget);
    await _render(tester, const PisonetSystemStateScreen(state: PisonetSystemState.error), const Size(1280, 800));
    expect(find.text('SOMETHING WENT WRONG'), findsOneWidget);
  });

  testWidgets('Dula and Suroy results reflow responsively', (tester) async {
    await _render(tester, const AdventureResultScreen(suroy: false), const Size(393, 873));
    expect(find.text('PLAY AGAIN'), findsOneWidget);
    await _render(tester, const AdventureResultScreen(suroy: true), const Size(1280, 800));
    expect(find.text('CONTINUE JOURNEY'), findsOneWidget);
  });
}
