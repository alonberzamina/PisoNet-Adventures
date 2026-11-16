import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_endgame_court_screen.dart';

void main() {
  testWidgets('M10 cinematic reaches KAPTAN reveal and climax handoff', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SuroyEndgameCourtScreen()));
    await tester.tap(find.byKey(const Key('m10_play_cinematic')));
    await tester.pump();

    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 700));
      if (find.byKey(const Key('m9_kaptan_placeholder')).evaluate().isNotEmpty) {
        break;
      }
    }

    expect(find.byKey(const Key('m9_kaptan_placeholder')), findsOneWidget);
    expect(find.byKey(const Key('m9_leviathan_placeholder')), findsOneWidget);
    expect(find.byKey(const Key('m14_story_title')), findsOneWidget);
    expect(find.text('KAPTAN AND THE LEVIATHAN'), findsOneWidget);
  });
}
