import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/presentation/suroy_replay_screen.dart';

void main() {
  testWidgets('M59 Replay setup renders without overflow', (tester) async {
    tester.view.physicalSize = const Size(430, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: SuroyReplayScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('m59_replay_setup_panel')), findsOneWidget);
    expect(find.byKey(const Key('m59_begin_replay')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
