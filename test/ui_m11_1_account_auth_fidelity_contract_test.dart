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
  testWidgets('Account Required preserves local progress messaging on phone', (tester) async {
    await _render(tester, const AccountAccessScreen(), const Size(393, 873));
    expect(find.text('SIGN IN TO USE ONLINE DULA'), findsOneWidget);
    expect(find.textContaining('Ranked play'), findsOneWidget);
    expect(find.textContaining('local Collection'), findsOneWidget);
    expect(find.text('NOT NOW'), findsOneWidget);
  });

  testWidgets('Sign In includes recovery, account alternative and sync note', (tester) async {
    await _render(tester, const AccountFormScreen(mode: 'SIGN IN'), const Size(1280, 800));
    expect(find.text('FORGOT PASSWORD?'), findsOneWidget);
    expect(find.text('CREATE ACCOUNT'), findsOneWidget);
    expect(find.text('LOCAL PROGRESS WILL SYNC AFTER SIGN-IN.'), findsOneWidget);
  });

  testWidgets('Create Account includes approved identity and consent fields', (tester) async {
    await _render(tester, const AccountFormScreen(mode: 'CREATE ACCOUNT'), const Size(393, 873));
    expect(find.byKey(const Key('account-confirm-password')), findsOneWidget);
    expect(find.byKey(const Key('account-display-name')), findsOneWidget);
    expect(find.text('AVAILABLE'), findsOneWidget);
    expect(find.text('ALREADY HAVE AN ACCOUNT?'), findsOneWidget);
    expect(find.text('YOUR LOCAL PROGRESS WILL BE LINKED TO THIS ACCOUNT.'), findsOneWidget);
  });
}
