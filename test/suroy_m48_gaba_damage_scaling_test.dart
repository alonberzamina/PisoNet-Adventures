import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M48 GABA damage percent is enforced by the real enemy turn', () {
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

    SuroyPveEnemyTurnResult run(int damagePercent) =>
        const SuroyPveEnemyTurnEngine().resolveAgainstTargets(
          state: state,
          targets: const <SuroyPveEnemyTarget>[
            SuroyPveEnemyTarget(runtimeId: 'ally', hex: 11, hp: 100),
          ],
          accessibleHexes: const <int>[10, 11, 12, 13, 14],
          damagePercent: damagePercent,
        );

    expect(run(90).totalPlayerDamage, 18);
    expect(run(100).totalPlayerDamage, 20);
    expect(run(110).totalPlayerDamage, 22);
  });
}
