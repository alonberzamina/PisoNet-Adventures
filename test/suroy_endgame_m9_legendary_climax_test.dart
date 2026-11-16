import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_endgame_court_screen.dart';

void main() {
  testWidgets('M9 advances legendary cues until KAPTAN climax handoff', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SuroyEndgameCourtScreen()),
    );

    await tester.tap(find.byKey(const Key('m9_primary_action')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('m9_primary_action')));
    await tester.pump();

    expect(find.text('AWAKEN GOLD COIN'), findsOneWidget);
    await tester.tap(find.byKey(const Key('m9_primary_action')));
    await tester.pump();
    expect(find.byKey(const Key('m9_legendary_overlay')), findsOneWidget);

    for (var i = 0; i < 12; i++) {
      if (find.text('BEGIN KAPTAN CLIMAX').evaluate().isNotEmpty) {
        break;
      }
      await tester.tap(find.byKey(const Key('m9_primary_action')));
      await tester.pump();
    }

    expect(find.text('BEGIN KAPTAN CLIMAX'), findsOneWidget);
    expect(find.byKey(const Key('m9_kaptan_placeholder')), findsOneWidget);
    expect(find.byKey(const Key('m9_leviathan_placeholder')), findsOneWidget);
    expect(find.byKey(const Key('m14_story_title')), findsOneWidget);
    expect(find.text('KAPTAN AND THE LEVIATHAN'), findsOneWidget);
  });
}
