import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_manananggal_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M50 Dagit range is measured from Upper Body, never Lower Body', () {
    const attacker = SuroyPlayerBeing(
      runtimeId: 'mana',
      kind: SuroyPlayerBeingKind.manananggal,
      hex: 20,
      secondaryHex: 10,
      maxHp: 45,
      hp: 45,
      attackDamage: 20,
      attackRange: 1,
    );
    const enemy = SuroyPveEnemy(
      runtimeId: 'gaba',
      waveId: 'w',
      being: SuroyGabaBeingKind.duwende,
      modifiers: <SuroyGabaModifier>{},
      hex: 11,
      maxHp: 30,
      hp: 30,
    );
    const state = SuroyPveRuntimeState(
      enemies: <String, SuroyPveEnemy>{'gaba': enemy},
    );

    final result = const SuroyManananggalSkillRuntime().useDagit(
      attacker: attacker,
      pveState: state,
      targetId: 'gaba',
    );

    expect(result.applied, isFalse);
    expect(result.kind, SuroyManananggalSkillResultKind.outOfRange);
    expect(result.pveState.enemies['gaba']!.hp, 30);
  });
}
