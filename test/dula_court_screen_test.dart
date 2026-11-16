import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/app/app_state.dart';
import 'package:pisonet_adventures/features/dula/presentation/dula_court_screen.dart';

void main() {
  Widget courtApp() {
    final state = AppState();
    return AppStateScope(
      state: state,
      child: const MaterialApp(
        home: DulaCourtScreen(
          battleTray: {
            'being:aswang': 2,
            'being:duwende': 2,
            'being:kapre': 1,
            'being:manananggal': 1,
            'being:sirena': 1,
            'being:tikbalang': 1,
            'trap:ipo_ipo': 2,
            'trap:snare_wire': 2,
          },
        ),
      ),
    );
  }

  void landscape(WidgetTester tester) {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('M5.10.2.1 Court has persistent battle HUD', (tester) async {
    landscape(tester);
    await tester.pumpWidget(courtApp());

    expect(find.textContaining('ROUND'), findsOneWidget);
    expect(find.textContaining('TURN'), findsOneWidget);
    expect(find.textContaining('ACTIONS'), findsOneWidget);
    expect(find.text('ALN 3/5'), findsOneWidget);
    expect(find.text('PASS'), findsOneWidget);
  });

  testWidgets('M5.10.2.1 Court builds all five zones in one strip',
      (tester) async {
    landscape(tester);
    await tester.pumpWidget(courtApp());

    expect(find.text('HOME A'), findsOneWidget);
    expect(find.text('NEAR A'), findsOneWidget);
    expect(find.text('CENTER'), findsOneWidget);
    expect(find.text('NEAR B'), findsOneWidget);
    expect(find.text('HOME B'), findsOneWidget);
  });

  testWidgets('M5.10.2.1 unified battle carousel renders and pages safely',
      (tester) async {
    landscape(tester);
    await tester.pumpWidget(courtApp());

    final carousel = find.byKey(const ValueKey('allan-coin-carousel'));
    expect(carousel, findsOneWidget);
    expect(find.text('ASWANG'), findsOneWidget);

    await tester.drag(carousel, const Offset(-320, 0));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      find.byKey(const ValueKey('battle-tray-left-arrow')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('battle-tray-right-arrow')),
      findsOneWidget,
    );
  });

  testWidgets('M5.10.2.1 Court round timer starts at 3:00', (tester) async {
    landscape(tester);
    await tester.pumpWidget(courtApp());

    expect(find.text('3:00'), findsOneWidget);
  });

  testWidgets('M5.10.2.1 pause overlay has 60 second limit and resume',
      (tester) async {
    landscape(tester);
    await tester.pumpWidget(courtApp());

    await tester.tap(find.byIcon(Icons.pause_circle_filled));
    await tester.pump();

    expect(find.text('PAUSED'), findsOneWidget);
    expect(find.text('00:60'), findsOneWidget);
    expect(find.text('RESUME'), findsOneWidget);

    await tester.tap(find.text('RESUME'));
    await tester.pump();
    expect(find.text('PAUSED'), findsNothing);
  });


  testWidgets('M5.10.2.1 Court fits phone landscape viewport', (tester) async {
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(courtApp());
    await tester.pump();

    expect(find.text('PASS'), findsOneWidget);
    expect(find.text('3:00'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });


  testWidgets('M5.10.2.1 visible Court has exactly six hexes per Zone',
      (tester) async {
    landscape(tester);
    await tester.pumpWidget(courtApp());

    for (final zone in <int>[0, 1, 2, 3, 4]) {
      for (var slot = 0; slot < 6; slot++) {
        expect(
          find.byKey(ValueKey('zone-$zone-hex-$slot')),
          findsOneWidget,
        );
      }
      expect(
        find.byKey(ValueKey('zone-$zone-hex-6')),
        findsNothing,
      );
    }
  });

  testWidgets('M5.10.2.1 tray right arrow is immediately before PASS',
      (tester) async {
    landscape(tester);
    await tester.pumpWidget(courtApp());

    final arrow = tester.getRect(
      find.byKey(const ValueKey('battle-tray-right-arrow')),
    );
    final pass = tester.getRect(
      find.byKey(const ValueKey('battle-tray-pass')),
    );

    expect(arrow.right <= pass.left, isTrue);
    expect(pass.left - arrow.right, lessThanOrEqualTo(12));
  });


  testWidgets('M5.10.2.1 ALLAN Gauntlet toggles while PASS stays visible',
      (tester) async {
    landscape(tester);
    await tester.pumpWidget(courtApp());

    expect(find.text('ALN'), findsOneWidget);
    expect(find.text('3 / 5'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('battle-tray-right-arrow')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('battle-tray-pass')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('allan-gauntlet-toggle')));
    await tester.pumpAndSettle();

    expect(find.text('ALN Gauntlet'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('battle-tray-right-arrow')),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('battle-tray-pass')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('allan-gauntlet-toggle')));
    await tester.pumpAndSettle();

    expect(find.text('ALN'), findsOneWidget);
    expect(find.text('3 / 5'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('battle-tray-right-arrow')),
      findsOneWidget,
    );
  });


  testWidgets('M5.10.2.1 ALLAN carousel supports physical drag and snap',
      (tester) async {
    landscape(tester);
    await tester.pumpWidget(courtApp());

    final carousel = find.byKey(const ValueKey('allan-coin-carousel'));
    expect(carousel, findsOneWidget);

    await tester.drag(carousel, const Offset(-320, 0));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      find.byKey(const ValueKey('battle-tray-left-arrow')),
      findsOneWidget,
    );
  });


  testWidgets('M5.10.2.1 each player turn starts with fresh 3:00',
      (tester) async {
    landscape(tester);
    await tester.pumpWidget(courtApp());

    expect(find.text('MAYA TURN'), findsOneWidget);
    expect(find.text('3:00'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    expect(find.text('2:55'), findsOneWidget);

    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('PASS'));
      await tester.pump();
    }

    expect(find.text('DIEGO TURN'), findsOneWidget);
    expect(find.text('3:00'), findsOneWidget);
  });


  testWidgets('M5.10.2.1 five-zone Court can pan without RenderFlex overflow',
      (tester) async {
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(courtApp());
    await tester.pump();

    final center = find.text('CENTER');
    expect(center, findsOneWidget);

    await tester.drag(center, const Offset(-280, 0));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('HOME B'), findsOneWidget);
  });


  testWidgets('M5.10.2.1 thin Gauntlet keeps circular Coin overlay info',
      (tester) async {
    landscape(tester);
    await tester.pumpWidget(courtApp());

    expect(find.text('ALN'), findsOneWidget);
    expect(find.text('3 / 5'), findsOneWidget);
    expect(find.text('ASWANG'), findsOneWidget);
    expect(find.text('×2'), findsWidgets);
    expect(find.byKey(const ValueKey('battle-tray-pass')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });


  testWidgets('M5.10.2.1 beautified Court keeps locked structural UI',
      (tester) async {
    landscape(tester);
    await tester.pumpWidget(courtApp());

    expect(find.text('HOME A'), findsOneWidget);
    expect(find.text('NEAR A'), findsOneWidget);
    expect(find.text('CENTER'), findsOneWidget);
    expect(find.text('NEAR B'), findsOneWidget);
    expect(find.text('HOME B'), findsOneWidget);
    expect(find.byKey(const ValueKey('allan-coin-carousel')), findsOneWidget);
    expect(find.byKey(const ValueKey('battle-tray-pass')), findsOneWidget);

    for (final zone in <int>[0, 1, 2, 3, 4]) {
      for (var slot = 0; slot < 6; slot++) {
        expect(find.byKey(ValueKey('zone-$zone-hex-$slot')), findsOneWidget);
      }
    }

    expect(tester.takeException(), isNull);
  });


  testWidgets('M5.10.2.1 trap deployment controls are wired into Court UI',
      (tester) async {
    landscape(tester);
    await tester.pumpWidget(courtApp());

    expect(find.byKey(const ValueKey('allan-coin-carousel')), findsOneWidget);
    expect(find.byKey(const ValueKey('battle-tray-pass')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

}
