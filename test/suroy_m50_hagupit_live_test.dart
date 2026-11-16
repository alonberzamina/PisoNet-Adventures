import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_manananggal_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M50 Hagupit deals 25 damage with no forced movement', () {
    const attacker = SuroyPlayerBeing(
      runtimeId: 'mana',
      kind: SuroyPlayerBeingKind.manananggal,
      hex: 10,
      secondaryHex: 9,
      maxHp: 45,
      hp: 45,
      attackDamage: 20,
      attackRange: 1,
    );
    const enemy = SuroyPveEnemy(
      runtimeId: 'gaba',
      waveId: 'w',
      being: SuroyGabaBeingKind.tikbalang,
      modifiers: <SuroyGabaModifier>{},
      hex: 11,
      maxHp: 60,
      hp: 60,
    );
    const state = SuroyPveRuntimeState(
      enemies: <String, SuroyPveEnemy>{'gaba': enemy},
    );

    final result = const SuroyManananggalSkillRuntime().useHagupit(
      attacker: attacker,
      pveState: state,
      targetId: 'gaba',
    );

    expect(result.applied, isTrue);
    expect(result.damageApplied, 25);
    expect(result.pveState.enemies['gaba']!.hp, 35);
    expect(result.pveState.enemies['gaba']!.hex, 11);
  });
}
