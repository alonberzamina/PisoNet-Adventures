import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_endgame_court_screen.dart';

void main() {
  testWidgets(
    'M10.0.2 disposes an in-flight cinematic without pending timers',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: SuroyEndgameCourtScreen()),
      );

      await tester.tap(find.byKey(const Key('m10_play_cinematic')));
      await tester.pump();

      expect(find.byKey(const Key('m10_cinematic_layer')), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();

      expect(tester.takeException(), isNull);
    },
  );
}
