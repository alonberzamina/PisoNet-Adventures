import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/presentation/suroy_pve_enemy_marker.dart';

void main() {
  testWidgets('M33 active GABA enemy has a Court marker', (tester) async {
    const enemy = SuroyPveEnemy(
      runtimeId: 'enemy_1',
      waveId: 'wave_1',
      being: SuroyGabaBeingKind.aswang,
      modifiers: <SuroyGabaModifier>{SuroyGabaModifier.veiled},
      hex: 3,
      maxHp: 50,
      hp: 50,
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SuroyPveEnemyMarker(enemy: enemy),
        ),
      ),
    );

    expect(find.byKey(const Key('m33_enemy_enemy_1')), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
  });
}
