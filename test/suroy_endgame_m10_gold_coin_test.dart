import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_endgame_court_screen.dart';

void main() {
  testWidgets('M10 gathers Tribute into the Gold Coin before legendary manifestation', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SuroyEndgameCourtScreen()));
    await tester.tap(find.byKey(const Key('m10_play_cinematic')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));

    expect(find.byKey(const Key('m10_gold_coin')), findsOneWidget);
  });
}
