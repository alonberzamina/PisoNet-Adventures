import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being_combat_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M45 old persisted Kapre still gets canonical 32-damage Hampas value', () {
    const kapre = SuroyPlayerBeing(
      runtimeId: 'kapre',
      kind: SuroyPlayerBeingKind.kapre,
      hex: 13,
      maxHp: 80,
      hp: 80,
      attackDamage: 20,
      attackRange: 1,
    );
    const enemy = SuroyPveEnemy(
      runtimeId: 'gaba',
      waveId: 'w',
      being: SuroyGabaBeingKind.duwende,
      modifiers: <SuroyGabaModifier>{},
      hex: 14,
      maxHp: 60,
      hp: 60,
    );
    const state = SuroyPveRuntimeState(
      enemies: <String, SuroyPveEnemy>{'gaba': enemy},
    );

    final result = const SuroyPlayerBeingCombatRuntime().attack(
      attacker: kapre,
      pveState: state,
      targetId: 'gaba',
    );

    expect(result.attackName, 'Hampas');
    expect(result.pveState.enemies['gaba']!.hp, 28);
  });
}
