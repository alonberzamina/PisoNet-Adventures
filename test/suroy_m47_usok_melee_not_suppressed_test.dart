import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M47 melee Aswang still attacks while standing inside Usok', () {
    const enemy = SuroyPveEnemy(
      runtimeId: 'aswang',
      waveId: 'w',
      being: SuroyGabaBeingKind.aswang,
      modifiers: <SuroyGabaModifier>{},
      hex: 10,
      maxHp: 50,
      hp: 50,
    );
    const state = SuroyPveRuntimeState(
      enemies: <String, SuroyPveEnemy>{'aswang': enemy},
    );
    final usok = const SuroyKapreSkillState().activateUsok(
      sourceRuntimeId: 'kapre',
      centerHex: 10,
      hexes: const <int>{7, 9, 10, 11, 12, 13, 14},
    );

    final result = const SuroyPveEnemyTurnEngine().resolveAgainstTargets(
      state: state,
      targets: const <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(runtimeId: 'ally', hex: 11, hp: 50),
      ],
      accessibleHexes: <int>[for (var i = 0; i < 30; i++) i],
      usokState: usok,
    );

    expect(result.usokSuppressedEnemyIds, isEmpty);
    expect(result.actions.single.kind, SuroyPveEnemyTurnKind.attack);
    expect(result.totalPlayerDamage, 20);
  });
}
