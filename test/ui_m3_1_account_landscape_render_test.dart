import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/home/presentation/approved_screens.dart';

void main() {
  testWidgets('Account paints its content in tablet landscape', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: AccountScreen()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('LOCAL PLAYER'), findsOneWidget);
    expect(find.text('CURRENT RANK'), findsOneWidget);
    expect(find.text('PLAYER PROFILE'), findsOneWidget);
  });

  testWidgets('Account remains visible in phone portrait', (tester) async {
    tester.view.physicalSize = const Size(393, 873);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: AccountScreen()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('LOCAL PLAYER'), findsOneWidget);
    expect(find.text('MANAGE ACCOUNT'), findsOneWidget);
  });
}
