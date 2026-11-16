import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/presentation/suroy_replay_screen.dart';

void main() {
  testWidgets('M59 Begin Replay creates active run summary HUD', (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: SuroyReplayScreen()),
    );
    await tester.tap(find.byKey(const Key('m59_begin_replay')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('m59_replay_status_hud')), findsOneWidget);
    expect(find.byKey(const Key('m59_replay_objective_hud')), findsOneWidget);
    expect(find.textContaining('SCORE'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
