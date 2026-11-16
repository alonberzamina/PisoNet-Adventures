import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_status_state.dart';

void main() {
  test('M47 Tae Throw-disabled enemy is not double-counted as Usok-suppressed', () {
    const enemy = SuroyPveEnemy(
      runtimeId: 'duwende',
      waveId: 'w',
      being: SuroyGabaBeingKind.duwende,
      modifiers: <SuroyGabaModifier>{},
      hex: 10,
      maxHp: 30,
      hp: 30,
    );
    const state = SuroyPveRuntimeState(
      enemies: <String, SuroyPveEnemy>{'duwende': enemy},
    );
    final usok = const SuroyKapreSkillState().activateUsok(
      sourceRuntimeId: 'kapre',
      centerHex: 10,
      hexes: const <int>{7, 9, 10, 11, 12, 13, 14},
    );
    final statuses = const SuroyPveStatusState().disableAttackForTurns(
      'duwende',
      1,
    );

    final result = const SuroyPveEnemyTurnEngine().resolveAgainstTargets(
      state: state,
      targets: const <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(runtimeId: 'ally', hex: 11, hp: 50),
      ],
      accessibleHexes: <int>[for (var i = 0; i < 30; i++) i],
      statusState: statuses,
      usokState: usok,
    );

    expect(result.totalPlayerDamage, 0);
    expect(result.usokSuppressedEnemyIds, isEmpty);
  });
}
