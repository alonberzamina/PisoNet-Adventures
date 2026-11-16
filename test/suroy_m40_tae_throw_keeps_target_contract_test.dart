import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_status_state.dart';

void main() {
  test('M40 attack-disabled GABA still pursues the selected nearest allied target', () {
    const directive = SuroyObjectivePressureDirective(
      waveId: 'm40.status',
      sequence: 1,
      entries: <SuroyGabaWaveEntry>[
        SuroyGabaWaveEntry(being: SuroyGabaBeingKind.duwende, count: 1),
      ],
    );
    final spawn = const SuroyPveRuntime().applyDirective(
      state: const SuroyPveRuntimeState(),
      directive: directive,
      spawnCandidates: const <int>[4],
      seed: 1,
    );
    final enemy = spawn.spawned.single;
    final status = const SuroyPveStatusState()
        .disableAttackForTurns(enemy.runtimeId, 1);

    final result = const SuroyPveEnemyTurnEngine().resolveAgainstTargets(
      state: spawn.state,
      targets: const <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(runtimeId: 'ally', hex: 5, hp: 50),
      ],
      accessibleHexes: const <int>[0, 1, 2, 3, 4, 5, 6, 7, 8],
      statusState: status,
    );

    expect(
      result.actions.single.kind,
      isNot(SuroyPveEnemyTurnKind.attack),
    );
    expect(result.actions.single.targetBeingId, 'ally');
    expect(result.totalPlayerDamage, 0);
    expect(result.statusState.attackDisabled(enemy.runtimeId), isFalse);
  });
}
