import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/being_battle_art.dart';

void main() {
  Widget figure({
    required String beingId,
    required int movePulse,
    required bool moveActive,
  }) => MaterialApp(
        home: Scaffold(
          body: Center(
            child: BeingBattleFigure(
              beingId: beingId,
              ownerId: 'player_a',
              hp: 100,
              maxHp: 100,
              movePulse: movePulse,
              moveActive: moveActive,
              manananggalBodyPart:
                  beingId == 'manananggal' ? 'upper' : null,
            ),
          ),
        ),
      );

  testWidgets('Sirena stays on normal move artwork while Court travel is active',
      (tester) async {
    await tester.pumpWidget(
      figure(beingId: 'sirena', movePulse: 0, moveActive: false),
    );
    expect(find.byKey(sirenaMovePoseKey), findsNothing);

    await tester.pumpWidget(
      figure(beingId: 'sirena', movePulse: 1, moveActive: true),
    );
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.byKey(sirenaMovePoseKey), findsOneWidget);

    // Court travel outlives the controller in some paths; the move pose must
    // remain selected until the Court clears moveActive.
    await tester.pump(const Duration(milliseconds: 900));
    expect(find.byKey(sirenaMovePoseKey), findsOneWidget);
  });

  testWidgets('Manananggal stays on move frames while Court travel is active',
      (tester) async {
    await tester.pumpWidget(
      figure(beingId: 'manananggal', movePulse: 0, moveActive: false),
    );
    expect(find.byKey(manananggalMovePoseKey), findsNothing);

    await tester.pumpWidget(
      figure(beingId: 'manananggal', movePulse: 1, moveActive: true),
    );
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.byKey(manananggalMovePoseKey), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 900));
    expect(find.byKey(manananggalMovePoseKey), findsOneWidget);
  });

  testWidgets('clearing Court move state returns to idle without replaying move',
      (tester) async {
    await tester.pumpWidget(
      figure(beingId: 'sirena', movePulse: 0, moveActive: false),
    );
    await tester.pumpWidget(
      figure(beingId: 'sirena', movePulse: 1, moveActive: true),
    );
    await tester.pump(const Duration(milliseconds: 100));

    await tester.pumpWidget(
      figure(beingId: 'sirena', movePulse: 0, moveActive: false),
    );
    await tester.pump(const Duration(milliseconds: 850));
    expect(find.byKey(sirenaMovePoseKey), findsNothing);
  });
}
