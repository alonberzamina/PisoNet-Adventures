import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_status_state.dart';

void main() {
  test('M39 attack-disabled GABA Being cannot ATTACK on its next turn', () {
    const directive = SuroyObjectivePressureDirective(
      waveId: 'm39_enemy',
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
    final status = const SuroyPveStatusState()
        .disableAttackForTurns(enemy.runtimeId, 1);

    final result = const SuroyPveEnemyTurnEngine().resolve(
      state: spawned.state,
      playerHex: 0,
      accessibleHexes: <int>[0, 1, 2, 3, 4, 5],
      statusState: status,
    );

    expect(
      result.actions.single.kind,
      isNot(SuroyPveEnemyTurnKind.attack),
    );
    expect(result.totalPlayerDamage, 0);
    expect(result.statusState.attackDisabled(enemy.runtimeId), isFalse);
  });
}
