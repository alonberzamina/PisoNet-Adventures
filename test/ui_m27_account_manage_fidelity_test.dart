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
  test('UI-M27 preserves Account and Manage Account contracts', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(source, contains('crossAxisAlignment: CrossAxisAlignment.stretch, children: [identity'));
    expect(source, contains("'PROGRESS & CLOUD'"));
    expect(source, contains("'LINK LOCAL PROGRESS'"));
    expect(source, contains("'CLOUD SYNC'"));
    expect(source, contains("'PRIVACY POLICY'"));
    expect(source, contains("'TERMS OF SERVICE'"));
    expect(source, contains("'REQUEST YOUR DATA'"));
    expect(source, contains("'SIGN OUT'"));
    expect(source, contains("'DELETE ACCOUNT'"));
    expect(source, contains('destructive: true'));
  });

  testWidgets('Account remains responsive at approved viewports', (tester) async {
    await _render(tester, const Size(393, 873), const AccountScreen());
    expect(find.text('LOCAL PLAYER'), findsOneWidget);
    expect(find.text('MANAGE ACCOUNT'), findsOneWidget);

    await _render(tester, const Size(1280, 800), const AccountScreen());
    expect(find.text('CURRENT RANK'), findsOneWidget);
    expect(find.text('DULA RECORD'), findsOneWidget);
  });

  testWidgets('Manage Account remains responsive at approved viewports', (
    tester,
  ) async {
    await _render(tester, const Size(393, 873), const ManageAccountScreen());
    expect(find.text('PROGRESS & CLOUD'), findsOneWidget);
    expect(find.text('PRIVACY POLICY'), findsOneWidget);

    await _render(tester, const Size(1280, 800), const ManageAccountScreen());
    expect(find.text('REQUEST YOUR DATA'), findsOneWidget);
    expect(find.text('DELETE ACCOUNT'), findsOneWidget);
  });
}
