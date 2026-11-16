import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M47 live Usok suppresses Range-2 GABA attacks', () {
    const enemy = SuroyPveEnemy(
      runtimeId: 'sirena',
      waveId: 'w',
      being: SuroyGabaBeingKind.sirena,
      modifiers: <SuroyGabaModifier>{},
      hex: 10,
      maxHp: 45,
      hp: 45,
    );
    const state = SuroyPveRuntimeState(
      enemies: <String, SuroyPveEnemy>{'sirena': enemy},
    );
    final usok = const SuroyKapreSkillState().activateUsok(
      sourceRuntimeId: 'kapre',
      centerHex: 10,
      hexes: const <int>{7, 9, 10, 11, 12, 13, 14},
    );

    final result = const SuroyPveEnemyTurnEngine().resolveAgainstTargets(
      state: state,
      targets: const <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(runtimeId: 'ally', hex: 15, hp: 50),
      ],
      accessibleHexes: <int>[for (var i = 0; i < 30; i++) i],
      usokState: usok,
    );

    expect(result.usokSuppressedEnemyIds, contains('sirena'));
    expect(result.totalPlayerDamage, 0);
    expect(result.actions.single.kind, isNot(SuroyPveEnemyTurnKind.attack));
  });
}
