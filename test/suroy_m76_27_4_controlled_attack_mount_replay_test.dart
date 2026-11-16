import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/aswang_animation_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/being_battle_art.dart';

Widget _figure({required int pulse}) => MaterialApp(
      home: Scaffold(
        body: BeingBattleFigure(
          beingId: 'aswang',
          ownerId: 'player_a',
          hp: 125,
          maxHp: 125,
          attackPulse: pulse,
          attackId: 'aswang_claw',
          showHpGauge: false,
          size: 160,
        ),
      ),
    );

void main() {
  testWidgets(
    'M77.28 historical controlled attack pulse on mount does not replay',
    (tester) async {
      await tester.pumpWidget(_figure(pulse: 1));
      await tester.pump(const Duration(milliseconds: 410));
      expect(find.byKey(aswangKalmotEffectKey), findsNothing);
    },
  );

  testWidgets(
    'M77.28 a new controlled attack pulse still starts the copied attack controller',
    (tester) async {
      await tester.pumpWidget(_figure(pulse: 0));
      await tester.pumpWidget(_figure(pulse: 1));
      await tester.pump(const Duration(milliseconds: 410));
      expect(find.byKey(aswangKalmotEffectKey), findsOneWidget);
    },
  );
}
