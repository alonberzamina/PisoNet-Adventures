import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_skill_runtime.dart';

void main() {
  test('M53 Buntot-Hampas deals 28 melee damage with no forced move', () {
    const sirena = SuroyPlayerBeing(
      runtimeId: 'sirena',
      kind: SuroyPlayerBeingKind.sirena,
      hex: 10,
      maxHp: 45,
      hp: 45,
      attackDamage: 10,
      attackRange: 1,
    );
    const enemy = SuroyPveEnemy(
      runtimeId: 'gaba',
      waveId: 'w',
      being: SuroyGabaBeingKind.aswang,
      modifiers: <SuroyGabaModifier>{},
      hex: 11,
      maxHp: 50,
      hp: 50,
    );

    final result = const SuroySirenaSkillRuntime().useBuntotHampas(
      attacker: sirena,
      pveState: const SuroyPveRuntimeState(
        enemies: <String, SuroyPveEnemy>{'gaba': enemy},
      ),
      targetId: 'gaba',
    );

    expect(result.damageApplied, 28);
    expect(result.pveState.enemies['gaba']!.hp, 22);
    expect(result.pveState.enemies['gaba']!.hex, 11);
  });
}
