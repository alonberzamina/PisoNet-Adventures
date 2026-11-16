import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

void main() {
  test('M40 moving GABA never enters an active allied Being hex', () {
    const directive = SuroyObjectivePressureDirective(
      waveId: 'm40.occupied',
      sequence: 1,
      entries: <SuroyGabaWaveEntry>[
        SuroyGabaWaveEntry(being: SuroyGabaBeingKind.duwende, count: 1),
      ],
    );
    final spawn = const SuroyPveRuntime().applyDirective(
      state: const SuroyPveRuntimeState(),
      directive: directive,
      spawnCandidates: const <int>[0],
      seed: 1,
    );

    final result = const SuroyPveEnemyTurnEngine().resolveAgainstTargets(
      state: spawn.state,
      targets: const <SuroyPveEnemyTarget>[
        SuroyPveEnemyTarget(runtimeId: 'ally_a', hex: 4, hp: 50),
        SuroyPveEnemyTarget(runtimeId: 'ally_b', hex: 3, hp: 50),
      ],
      accessibleHexes: const <int>[0, 1, 2, 3, 4, 5, 6],
    );

    if (result.actions.single.kind == SuroyPveEnemyTurnKind.move) {
      expect(result.actions.single.toHex, isNot(3));
      expect(result.actions.single.toHex, isNot(4));
    }
  });
}
