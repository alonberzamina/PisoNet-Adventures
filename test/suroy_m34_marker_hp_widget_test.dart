import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/presentation/suroy_pve_enemy_marker.dart';

void main() {
  testWidgets('M34 GABA marker displays current HP', (tester) async {
    const enemy = SuroyPveEnemy(
      runtimeId: 'enemy_hp',
      waveId: 'wave',
      being: SuroyGabaBeingKind.aswang,
      modifiers: <SuroyGabaModifier>{},
      hex: 1,
      maxHp: 50,
      hp: 30,
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SuroyPveEnemyMarker(enemy: enemy),
        ),
      ),
    );

    expect(find.byKey(const Key('m34_enemy_hp_enemy_hp')), findsOneWidget);
    expect(find.text('30'), findsOneWidget);
  });
}
