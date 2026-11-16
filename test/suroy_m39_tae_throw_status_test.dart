import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_status_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_special_skill.dart';

void main() {
  test('M39 Tae Throw applies one-turn ATTACK DISABLED with zero damage', () {
    const attacker = SuroyPlayerBeing(
      runtimeId: 'tiyanak',
      kind: SuroyPlayerBeingKind.tiyanak,
      hex: 0,
      maxHp: 35,
      hp: 35,
      attackDamage: 10,
      attackRange: 2,
    );
    const directive = SuroyObjectivePressureDirective(
      waveId: 'm39',
      sequence: 1,
      entries: <SuroyGabaWaveEntry>[
        SuroyGabaWaveEntry(being: SuroyGabaBeingKind.duwende, count: 1),
      ],
    );
    final spawned = const SuroyPveRuntime().applyDirective(
      state: const SuroyPveRuntimeState(),
      directive: directive,
      spawnCandidates: const <int>[1],
      seed: 1,
    );
    final enemy = spawned.spawned.single;

    final result = const SuroyTiyanakSkillRuntime().useTaeThrow(
      attacker: attacker,
      pveState: spawned.state,
      statusState: const SuroyPveStatusState(),
      targetId: enemy.runtimeId,
    );

    expect(result.applied, isTrue);
    expect(result.statusState.attackDisabled(enemy.runtimeId), isTrue);
    expect(spawned.state.enemies[enemy.runtimeId]!.hp, enemy.maxHp);
  });
}
