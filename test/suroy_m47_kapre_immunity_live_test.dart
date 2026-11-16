import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M47 GABA Kapre remains immune to Usok suppression', () {
    const enemy = SuroyPveEnemy(
      runtimeId: 'kapre',
      waveId: 'w',
      being: SuroyGabaBeingKind.kapre,
      modifiers: <SuroyGabaModifier>{},
      hex: 10,
      maxHp: 80,
      hp: 80,
    );
    const state = SuroyPveRuntimeState(
      enemies: <String, SuroyPveEnemy>{'kapre': enemy},
    );
    final usok = const SuroyKapreSkillState().activateUsok(
      sourceRuntimeId: 'player-kapre',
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
