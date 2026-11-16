import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/app/pisonet_adventures_app.dart';

void main() {
  testWidgets('UI milestone Home contains approved four actions', (tester) async {
    await tester.pumpWidget(const PisoNetAdventuresApp());
    expect(find.text('PLAY'), findsOneWidget);
    expect(find.text('ACCOUNT'), findsOneWidget);
    expect(find.text('BATTLE TRAY'), findsOneWidget);
    expect(find.text('SETTING'), findsOneWidget);
    expect(find.text('COINS'), findsNothing);
  });

  testWidgets('Play exposes approved production modes', (tester) async {
    await tester.pumpWidget(const PisoNetAdventuresApp());
    await tester.tap(find.text('PLAY'));
    await tester.pumpAndSettle();
    expect(find.text('DULA'), findsOneWidget);
    expect(find.text('DULA VS AI'), findsOneWidget);
    expect(find.text('SUROY'), findsOneWidget);
    expect(find.text('HOW TO PLAY'), findsOneWidget);
    if (kDebugMode) expect(find.text("DEV'S TRAY"), findsOneWidget);
  });

  testWidgets('Dula separates Online and Local Wi-Fi', (tester) async {
    await tester.pumpWidget(const PisoNetAdventuresApp());
    await tester.tap(find.text('PLAY'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('DULA'));
    await tester.pumpAndSettle();
    expect(find.text('ONLINE'), findsOneWidget);
    expect(find.text('LOCAL / WI-FI'), findsOneWidget);
  });

  testWidgets('AI duelists are Maya and Diego with no robot identity', (tester) async {
    await tester.pumpWidget(const PisoNetAdventuresApp());
    await tester.tap(find.text('PLAY'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('DULA VS AI'));
    await tester.pumpAndSettle();
    expect(find.text('MAYA'), findsOneWidget);
    expect(find.text('DIEGO'), findsOneWidget);
    expect(find.textContaining('ROBOT'), findsNothing);
  });

  testWidgets('Home fits short landscape viewport', (tester) async {
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const PisoNetAdventuresApp());
    await tester.pump();
    expect(find.text('SETTING'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
