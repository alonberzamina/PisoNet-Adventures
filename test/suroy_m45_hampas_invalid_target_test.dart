import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M45 Hampas rejects a non-adjacent primary target without damage', () {
    const kapre = SuroyPlayerBeing(
      runtimeId: 'kapre',
      kind: SuroyPlayerBeingKind.kapre,
      hex: 0,
      maxHp: 80,
      hp: 80,
      attackDamage: 32,
      attackRange: 1,
    );
    const enemy = SuroyPveEnemy(
      runtimeId: 'gaba',
      waveId: 'w',
      being: SuroyGabaBeingKind.duwende,
      modifiers: <SuroyGabaModifier>{},
      hex: 10,
      maxHp: 60,
      hp: 60,
    );
    const state = SuroyPveRuntimeState(
      enemies: <String, SuroyPveEnemy>{'gaba': enemy},
    );

    final result = const SuroyKapreSkillRuntime().useHampas(
      attacker: kapre,
      pveState: state,
      targetId: 'gaba',
    );

    expect(result.applied, isFalse);
    expect(result.pveState.enemies['gaba']!.hp, 60);
    expect(result.damageByEnemyId, isEmpty);
  });
}
