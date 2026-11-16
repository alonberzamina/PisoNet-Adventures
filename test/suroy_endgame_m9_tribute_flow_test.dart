import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_endgame_court_screen.dart';

void main() {
  testWidgets('M9 visibly transitions companions into Tribute', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SuroyEndgameCourtScreen()),
    );

    await tester.tap(find.byKey(const Key('m9_primary_action')));
    await tester.pump();

    expect(find.byKey(const Key('m9_tribute_banner')), findsOneWidget);
    expect(find.text('COMMIT TRIBUTE'), findsOneWidget);

    await tester.tap(find.byKey(const Key('m9_primary_action')));
    await tester.pump();

    expect(find.byKey(const Key('m9_being_aswang')), findsNothing);
    expect(find.byKey(const Key('m9_being_tikbalang')), findsNothing);
    expect(find.byKey(const Key('m9_being_duwende')), findsNothing);
    expect(find.text('AWAKEN GOLD COIN'), findsOneWidget);
  });
}
