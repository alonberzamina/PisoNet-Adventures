import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_duwende_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M52 Pitik-Bato deals 16 normally and 22 with Village or Forest', () {
    const duwende = SuroyPlayerBeing(
      runtimeId: 'duwende',
      kind: SuroyPlayerBeingKind.duwende,
      hex: 10,
      maxHp: 30,
      hp: 30,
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
    const state = SuroyPveRuntimeState(
      enemies: <String, SuroyPveEnemy>{'gaba': enemy},
    );

    final normal = const SuroyDuwendeSkillRuntime().usePitikBato(
      attacker: duwende,
      pveState: state,
      targetId: 'gaba',
    );
    final affinity = const SuroyDuwendeSkillRuntime().usePitikBato(
      attacker: duwende,
      pveState: state,
      targetId: 'gaba',
      villageOrForestAffinityActive: true,
    );

    expect(normal.damageApplied, 16);
    expect(normal.pveState.enemies['gaba']!.hp, 34);
    expect(affinity.damageApplied, 22);
    expect(affinity.pveState.enemies['gaba']!.hp, 28);
  });
}
