import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/aswang_animation_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/being_battle_art.dart';

Widget _aswang({
  required int attackPulse,
  required int movePulse,
  required bool moveActive,
}) =>
    MaterialApp(
      home: Scaffold(
        body: BeingBattleFigure(
          beingId: 'aswang',
          ownerId: 'player_a',
          hp: 125,
          maxHp: 125,
          attackPulse: attackPulse,
          attackId: 'aswang_claw',
          movePulse: movePulse,
          moveActive: moveActive,
          showHpGauge: false,
          size: 160,
        ),
      ),
    );

void main() {
  testWidgets(
    'M77.28 historical attack pulse does not replay when Suroy figure mounts',
    (tester) async {
      await tester.pumpWidget(
        _aswang(attackPulse: 3, movePulse: 0, moveActive: false),
      );
      await tester.pump(const Duration(milliseconds: 410));

      // Dula-parity contract: attackPulse is an event counter, not a request
      // to replay old presentation merely because the widget was remounted.
      expect(find.byKey(aswangKalmotEffectKey), findsNothing);
      expect(find.byType(BeingBattleFigure), findsOneWidget);
    },
  );

  testWidgets(
    'M77.28 a new attack pulse still starts attack presentation',
    (tester) async {
      await tester.pumpWidget(
        _aswang(attackPulse: 0, movePulse: 0, moveActive: false),
      );
      await tester.pump();

      await tester.pumpWidget(
        _aswang(attackPulse: 1, movePulse: 0, moveActive: false),
      );
      await tester.pump(const Duration(milliseconds: 410));

      expect(find.byKey(aswangKalmotEffectKey), findsOneWidget);
    },
  );

  testWidgets(
    'M77.28 MOVE then ATTACK remain separate presentations',
    (tester) async {
      await tester.pumpWidget(
        _aswang(attackPulse: 0, movePulse: 0, moveActive: false),
      );
      await tester.pump();

      // MOVE is a new event. No attack presentation may appear during travel.
      await tester.pumpWidget(
        _aswang(attackPulse: 0, movePulse: 1, moveActive: true),
      );
      await tester.pump(const Duration(milliseconds: 180));
      expect(find.byKey(aswangKalmotEffectKey), findsNothing);

      // Arrival completes the move presentation lifecycle.
      await tester.pumpWidget(
        _aswang(attackPulse: 0, movePulse: 1, moveActive: false),
      );
      await tester.pump(const Duration(milliseconds: 80));
      expect(find.byKey(aswangKalmotEffectKey), findsNothing);

      // ATTACK is a separate subsequent event and must play normally.
      await tester.pumpWidget(
        _aswang(attackPulse: 1, movePulse: 1, moveActive: false),
      );
      await tester.pump(const Duration(milliseconds: 410));
      expect(find.byKey(aswangKalmotEffectKey), findsOneWidget);
    },
  );
}
