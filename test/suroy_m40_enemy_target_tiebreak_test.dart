import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M40 equal-distance GABA target choice is deterministic by runtime id', () {
    const directive = SuroyObjectivePressureDirective(
      waveId: 'm40.tie',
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

    final result = const SuroyPveEnemyTurnEngine().resolveAgainstTargets(
      state: spawn.state,
      targets: const <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(runtimeId: 'being_b', hex: 3, hp: 50),
        SuroyPveEnemyTarget(runtimeId: 'being_a', hex: 5, hp: 50),
      ],
      accessibleHexes: const <int>[0, 1, 2, 3, 4, 5, 6, 7, 8],
    );

    expect(result.actions.single.targetBeingId, 'being_a');
  });
}
