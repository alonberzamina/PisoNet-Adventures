import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M57 Frenzied increases live GABA attack damage by 25 percent', () {
    const e = SuroyPveEnemy(
      runtimeId: 'e',
      waveId: 'w',
      being: SuroyGabaBeingKind.aswang,
      modifiers: <SuroyGabaModifier>{SuroyGabaModifier.frenzied},
      hex: 10,
      maxHp: 50,
      hp: 50,
    );
    final result = const SuroyPveEnemyTurnEngine().resolveAgainstTargets(
      state: const SuroyPveRuntimeState(
        enemies: <String, SuroyPveEnemy>{'e': e},
      ),
      targets: const <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(runtimeId: 'ally', hex: 11, hp: 100),
      ],
      accessibleHexes: const <int>[10, 11, 12],
    );

    expect(result.actions.single.damage, 25);
  });
}
