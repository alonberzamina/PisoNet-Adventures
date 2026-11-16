import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_endgame_court_screen.dart';

void main() {
  testWidgets('M10 cinematic begins with willing Tribute visible on Court15', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SuroyEndgameCourtScreen()));
    expect(find.text('BEGIN TRIBUTE SUMMON'), findsOneWidget);

    await tester.tap(find.byKey(const Key('m10_play_cinematic')));
    await tester.pump();

    expect(find.byKey(const Key('m10_cinematic_layer')), findsOneWidget);
    expect(find.byKey(const Key('m10_tribute_light')), findsOneWidget);
    expect(find.byKey(const Key('m10_story_caption')), findsOneWidget);
    expect(find.text('WE CHOOSE THIS. ALL OF US.'), findsOneWidget);
  });
}
