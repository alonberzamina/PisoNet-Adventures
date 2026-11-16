import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_endgame_court_screen.dart';

void main() {
  testWidgets('M10 reset cancels cinematic and restores pre-Tribute Court15 state', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SuroyEndgameCourtScreen()));
    await tester.tap(find.byKey(const Key('m10_play_cinematic')));
    await tester.pump();
    expect(find.byKey(const Key('m10_cinematic_layer')), findsOneWidget);

    await tester.tap(find.byKey(const Key('m14_debug_toggle')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('m9_reset_action')));
    await tester.pump();

    expect(find.text('BEGIN TRIBUTE'), findsOneWidget);
    expect(find.byKey(const Key('m9_being_aswang')), findsOneWidget);
    expect(find.byKey(const Key('m9_being_tikbalang')), findsOneWidget);
    expect(find.byKey(const Key('m9_being_duwende')), findsOneWidget);
  });
}
