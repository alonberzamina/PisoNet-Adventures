import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_endgame_court_screen.dart';

void main() {
  testWidgets('M9 opens Court15 with the three seeded companions', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SuroyEndgameCourtScreen()),
    );

    expect(find.text('SUROY — SIQUIJOR'), findsOneWidget);
    expect(find.byKey(const Key('m14_story_title')), findsOneWidget);
    expect(find.text('COURT 15 — SIQUIJOR'), findsWidgets);
    expect(find.byKey(const Key('m9_being_aswang')), findsOneWidget);
    expect(find.byKey(const Key('m9_being_tikbalang')), findsOneWidget);
    expect(find.byKey(const Key('m9_being_duwende')), findsOneWidget);
    expect(find.text('BEGIN TRIBUTE'), findsOneWidget);
  });
}
