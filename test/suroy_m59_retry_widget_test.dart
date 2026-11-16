import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/presentation/suroy_replay_screen.dart';

void main() {
  testWidgets('M59 retry same run keeps deterministic seed', (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: SuroyReplayScreen()),
    );
    await tester.tap(find.byKey(const Key('m59_begin_replay')));
    await tester.pumpAndSettle();

    expect(find.text('SEED 1'), findsOneWidget);

    await tester.tap(find.byKey(const Key('m59_retry_same_run')));
    await tester.pumpAndSettle();

    expect(find.text('SEED 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
